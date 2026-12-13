<div align="center">

<h1>kianriscv</h1>

<a href="https://github.com/OpenXiRang/xrspec"><img alt="spec" src="https://img.shields.io/badge/spec-v2.0.0-2E3440?style=flat-square"></a>
<img alt="lang" src="https://img.shields.io/badge/lang-verilog-4C6A92?style=flat-square">
<a href="LICENSE-MIT"><img alt="MIT" src="https://img.shields.io/badge/MIT-5E81AC?style=flat-square"></a>
<a href="LICENSE-APACHE"><img alt="Apache-2.0" src="https://img.shields.io/badge/Apache--2.0-6D8CB5?style=flat-square"></a>
<a href="LICENSE-MULAN"><img alt="MulanPSL-2.0" src="https://img.shields.io/badge/MulanPSL--2.0-8FC6D6?style=flat-square"></a>

<sub>Hirosh Dabui's KianV, a multi-cycle RV32IMA core with Sv32 that boots Linux, taken as a black box.</sub>

</div>

<hr>

<h3>Configuration</h3>

<div align="center">
<table>
<tr><th align="center" valign="middle"><small>Knob</small></th><th align="center" valign="middle"><small>Default</small></th><th align="center" valign="middle"><small>Type / Domain</small></th><th align="center" valign="middle"><small>Description</small></th></tr>
<tr><td align="center" valign="middle"><small><code>itlbEntries</code></small></td><td align="center" valign="middle"><small><code>64</code></small></td><td align="center" valign="middle"><small><code>[8, 16, 32, 64]</code></small></td><td align="center" valign="middle"><small>Parameter itlbEntries</small></td></tr>
<tr><td align="center" valign="middle"><small><code>dtlbEntries</code></small></td><td align="center" valign="middle"><small><code>64</code></small></td><td align="center" valign="middle"><small><code>[8, 16, 32, 64]</code></small></td><td align="center" valign="middle"><small>Parameter dtlbEntries</small></td></tr>
<tr><td align="center" valign="middle"><small><code>resetAddr</code></small></td><td align="center" valign="middle"><small><code>0</code></small></td><td align="center" valign="middle"><small><code>[0, 4294967295]</code></small></td><td align="center" valign="middle"><small>Parameter resetAddr</small></td></tr>
<tr><td align="center" valign="middle"><small><code>systemClk</code></small></td><td align="center" valign="middle"><small><code>50000000</code></small></td><td align="center" valign="middle"><small><code>[1000000, 200000000]</code></small></td><td align="center" valign="middle"><small>Parameter systemClk</small></td></tr>
</table>
</div>

<hr>

<h3>Usage</h3>

```console
$ ran lint kianriscv
$ ran test kianriscv
$ ran export kianriscv -f rdl
```

<hr>

<h3>License</h3>

Licensed under [MIT](LICENSE-MIT), [Apache-2.0](LICENSE-APACHE), or [MulanPSL-2.0](LICENSE-MULAN).
