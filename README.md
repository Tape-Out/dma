<div align="center">

<h1>dma</h1>

<a href="https://github.com/Tape-Out/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v0.3-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-BSV-4C6A92?style=flat-square">
<img alt="bus" src="https://img.shields.io/badge/bus-flat-5E81AC?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Multi-channel DMA controller with scatter-gather linked lists, fixed-address burst, and peripheral DREQ handshaking.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>channels</code></small></td><td align="center" valign="middle"><small><code>2</code></small></td><td align="center" valign="middle"><small><code>[1, 8]</code></small></td><td align="center" valign="middle"><small>Parameter channels</small></td></tr>
<tr><td align="center" valign="middle"><small><code>sg</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle sg</small></td></tr>
<tr><td align="center" valign="middle"><small><code>fixedAddr</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle fixedAddr</small></td></tr>
<tr><td align="center" valign="middle"><small><code>periphReq</code></small></td><td align="center" valign="middle"><small><code>False</code></small></td><td align="center" valign="middle"><small><code>bool</code></small></td><td align="center" valign="middle"><small>Feature toggle periphReq</small></td></tr>
</table>
</div>

<details>
<summary><sub>Register Map</sub></summary>

<br />

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Offset</small></th><th align="center" valign="middle"><small>Register</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>0x000</code></small></td><td align="center" valign="middle"><small><code>ctrl</code></small></td><td align="center" valign="middle"><small>global control</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x0F4</code></small></td><td align="center" valign="middle"><small><code>arch_id</code></small></td><td align="center" valign="middle"><small>architecture identifier</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x0F8</code></small></td><td align="center" valign="middle"><small><code>cap</code></small></td><td align="center" valign="middle"><small>hardware capability mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x0FC</code></small></td><td align="center" valign="middle"><small><code>version</code></small></td><td align="center" valign="middle"><small>IP version</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x100</code></small></td><td align="center" valign="middle"><small><code>src</code></small></td><td align="center" valign="middle"><small>source address per channel</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x104</code></small></td><td align="center" valign="middle"><small><code>dst</code></small></td><td align="center" valign="middle"><small>destination address per channel</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x108</code></small></td><td align="center" valign="middle"><small><code>len</code></small></td><td align="center" valign="middle"><small>byte count per channel</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x10C</code></small></td><td align="center" valign="middle"><small><code>ch_cfg</code></small></td><td align="center" valign="middle"><small>per-channel transfer configuration</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x200</code></small></td><td align="center" valign="middle"><small><code>next_desc</code></small></td><td align="center" valign="middle"><small>next scatter-gather descriptor address per channel</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x400</code></small></td><td align="center" valign="middle"><small><code>ista</code></small></td><td align="center" valign="middle"><small>done status, write one to clear</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x404</code></small></td><td align="center" valign="middle"><small><code>esta</code></small></td><td align="center" valign="middle"><small>error status, write one to clear</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x408</code></small></td><td align="center" valign="middle"><small><code>irq_en</code></small></td><td align="center" valign="middle"><small>channel interrupt enable mask</small></td></tr>
<tr><td align="center" valign="middle"><small><code>0x40C</code></small></td><td align="center" valign="middle"><small><code>irq_set</code></small></td><td align="center" valign="middle"><small>write one to inject channel done interrupt</small></td></tr>
</table>
</div>

</details>

<hr>

<h3>Usage</h3>

```console
$ ran lint dma
$ ran test dma
$ ran export dma -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
