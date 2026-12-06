package Dma;

import Vector::*;
import ConfigReg::*;
import RegIf::*;
import DmaRegs::*;

typedef struct {
  Bool sg;
  Bool fixedAddr;
  Bool periphReq;
} DmaCfg;

typedef enum { Idle, Read, Write, DescSrc, DescDst, DescLen, DescNext } Step deriving (Bits, Eq, FShow);

interface DmaDreqPins#(numeric type n);
  (* always_ready, always_enabled, prefix = "" *)
  method Action dreq_in((* port = "dreq" *) Bit#(n) req);
endinterface

interface DmaIfc#(numeric type aw, numeric type dw, numeric type channels);
  interface RegIf#(aw, dw)      regs;
  interface RegManager#(32, 32) mem;
  interface DmaDreqPins#(channels) dreq;
  (* always_ready *) method Bool irq;
endinterface

module mkDma#(DmaCfg cfg)(DmaIfc#(aw, dw, channels))
    provisos (Mul#(TDiv#(dw, 8), 8, dw), Add#(_a, 12, aw), Add#(_b, 1, dw),
              Add#(_c, 32, dw), Add#(_d, 24, dw), Add#(_e, 8, dw),
              Add#(_f, channels, 8), Log#(TAdd#(channels, 1), _g));

  DmaRegsIfc#(aw, dw, channels) r <- mkDmaRegs(DmaRegsCfg {
    sg: cfg.sg, fixedAddr: cfg.fixedAddr, periphReq: cfg.periphReq });

  Reg#(Step)                            step    <- mkConfigReg(Idle);
  Reg#(Bit#(TLog#(TAdd#(channels, 1)))) ch      <- mkReg(0);
  Reg#(Bit#(32))                        cur     <- mkReg(0);
  Reg#(Bit#(32))                        data    <- mkReg(0);
  Reg#(Bit#(32))                        descPtr <- mkReg(0);

  Reg#(Bit#(8)) irqSetPend[2] <- mkCReg(2, 0);

  Wire#(Bool)            rdy   <- mkBypassWire;
  Wire#(Bool)            rspV  <- mkBypassWire;
  Wire#(RegRsp#(32))     rspX  <- mkBypassWire;
  Wire#(Bit#(channels))  dreqW <- mkDWire(0);

  rule mark;
    if (r.irq_set_wr) irqSetPend[1] <= irqSetPend[1] | r.irq_set_wr_val;
  endrule

  Bit#(8) ch8 = fromInteger(valueOf(channels));
  rule drive_ids;
    r.arch_id_in(32'h0600_0017);
    r.cap_in({ 13'h0, pack(cfg.periphReq), pack(cfg.fixedAddr), pack(cfg.sg), 8'h0, ch8 });
    r.version_in(32'h0001_0000);
  endrule

  rule apply_irq_set (step == Idle);
    if (irqSetPend[0] != 0) begin
      r.ista_set(irqSetPend[0]);
      irqSetPend[0] <= 0;
    end
  endrule

  rule pick (step == Idle && r.ctrl_en == 1 && r.ctrl_rst == 0);
    Bit#(TLog#(TAdd#(channels, 1))) sel = 0;
    Bool any = False;
    for (Integer i = 0; i < valueOf(channels); i = i + 1) begin
      Bool dreqOk = !cfg.periphReq || (r.ch_cfg_dreq_en[i] == 0) || (dreqW[i] == 1);
      if (!any && r.len[i] != 0 && dreqOk) begin
        sel = fromInteger(i);
        any = True;
      end
    end
    if (any) begin
      if (r.src[sel][1:0] != 0 || r.dst[sel][1:0] != 0) begin
        Bit#(8) skew = 0;
        skew[sel] = 1;
        r.esta_set(skew);
        r.len_in(sel, 0);
      end else begin
        ch   <= sel;
        cur  <= 0;
        step <= Read;
      end
    end
  endrule

  rule reset_all (r.ctrl_rst == 1);
    step <= Idle;
    cur  <= 0;
  endrule

  rule advance (step != Idle && rspV);
    if (rspX.err) begin
      Bit#(8) fault = 0;
      fault[ch] = 1;
      r.esta_set(fault);
      r.len_in(ch, 0);
      step <= Idle;
    end else if (step == Read) begin
      data <= rspX.rdata;
      step <= Write;
    end else if (step == Write) begin
      Bit#(32) next = cur + 4;
      if (next >= zeroExtend(r.len[ch])) begin
        if (cfg.sg && r.ch_cfg_sg_en[ch] == 1 && r.next_desc[ch] != 0) begin
          if (r.next_desc[ch][1:0] != 0) begin
            Bit#(8) fault = 0;
            fault[ch] = 1;
            r.esta_set(fault);
            r.len_in(ch, 0);
            step <= Idle;
          end else begin
            descPtr <= r.next_desc[ch];
            step <= DescSrc;
          end
        end else begin
          Bit#(8) hit = 0;
          hit[ch] = 1;
          r.ista_set(hit);
          r.len_in(ch, 0);
          step <= Idle;
        end
      end else begin
        cur  <= next;
        step <= Read;
      end
    end else if (cfg.sg) begin
      case (step)
        DescSrc:  begin r.src_in(ch, rspX.rdata); step <= DescDst; end
        DescDst:  begin r.dst_in(ch, rspX.rdata); step <= DescLen; end
        DescLen:  begin r.len_in(ch, truncate(rspX.rdata)); step <= DescNext; end
        DescNext: begin
          r.next_desc_in(ch, rspX.rdata);
          cur <= 0;
          if (r.len[ch] == 0) begin
            Bit#(8) hit = 0;
            hit[ch] = 1;
            r.ista_set(hit);
            step <= Idle;
          end else if (r.src[ch][1:0] != 0 || r.dst[ch][1:0] != 0) begin
            Bit#(8) fault = 0;
            fault[ch] = 1;
            r.esta_set(fault);
            r.len_in(ch, 0);
            step <= Idle;
          end else begin
            step <= Read;
          end
        end
      endcase
    end
  endrule

  interface regs = r.regs;
  interface RegManager mem;
    method Bool valid = step != Idle;
    method RegReq#(32, 32) req;
      Bit#(32) rem  = zeroExtend(r.len[ch]) - cur;
      Bit#(4)  tail = (4'b0001 << rem[1:0]) - 1;
      Bit#(32) sAddr = (cfg.fixedAddr && r.ch_cfg_src_fixed[ch] == 1) ? r.src[ch] : (r.src[ch] + cur);
      Bit#(32) dAddr = (cfg.fixedAddr && r.ch_cfg_dst_fixed[ch] == 1) ? r.dst[ch] : (r.dst[ch] + cur);
      Bit#(32) mAddr = case (step)
        Read:     sAddr;
        Write:    dAddr;
        DescSrc:  descPtr;
        DescDst:  descPtr + 4;
        DescLen:  descPtr + 8;
        DescNext: descPtr + 12;
        default:  sAddr;
      endcase;
      return RegReq {
        addr:  mAddr,
        write: step == Write,
        wdata: data,
        wstrb: (step == Write && rem < 4) ? tail : 4'hF };
    endmethod
    method Action ready(Bool v); rdy._write(v); endmethod
    method Action resp(Bool v, RegRsp#(32) x);
      rspV._write(v);
      rspX._write(x);
    endmethod
  endinterface
  interface DmaDreqPins dreq;
    method Action dreq_in(Bit#(channels) req);
      dreqW <= req;
    endmethod
  endinterface
  method Bool irq = ((r.ista | r.esta) & r.irq_en) != 0;
endmodule

endpackage
