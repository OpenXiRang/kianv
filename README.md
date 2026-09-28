# kianriscv

Hirosh Dabui's [KianV](https://github.com/splinedrive/kianRiscV), a multi-cycle RV32IMA core with Sv32 that boots Linux, taken as a black box.

![maturity](https://img.shields.io/badge/maturity-planned-lightgrey) ![license](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0%20OR%20MulanPSL--2.0-blue) ![upstream](https://img.shields.io/badge/upstream-ISC-lightgrey)

Part of the [Tape-Out](https://github.com/Tape-Out) IP library, wired up by [`xirang`](https://github.com/Tape-Out/xirang). Two submodules, not modified: `third_party/kianriscv`, and `third_party/riscv-tests` at the same commit `rvcore` uses.

## What this repository adds

The top is `kianv_harris_mc_edition` from `linux_socs/kianv_mc_rv32ima_sv32`: machine, supervisor and user modes, Sv32 with separate instruction and data TLBs, and a picorv32-style memory port with a 34-bit physical address. The TLB sizes are the knobs. Upstream passes them as macros from each board's command line (the top declares parameters of the same names but does not hand them down), so the manifest projects each knob onto both.

```console
$ ran test kianriscv
```

## Testing

Upstream ships no ISA-level tests for this core, so the repository brings its own: a flat 256 KiB memory at `0x8000_0000` in `htest/tb.v`, and `htest/isa.sh`, which builds every test of `rv32ui`, `rv32um`, `rv32ua`, `rv32mi` and `rv32si` with the standard `p` environment and runs it until it writes `tohost`. The simulator is Verilator: the core has a combinational loop that Icarus Verilog never settles, so simulated time does not advance at all.

Not run, because the core does not implement them: `amocas_w` and `amocas_d` (Zacas, not part of A), `ma_data` (misaligned accesses in hardware are optional) and `pmpaddr` (no PMP).

The unprivileged suites run in S mode rather than U mode (`htest/env_s`), because of the first defect below. A copy of `rv32ui-p-simple` still runs in U mode and must fail.

The following fail, and the run turns red if any of them ever passes:

| Tests | Why |
| :--: | :--: |
| `scall` and `csr` of `rv32mi` and `rv32si` | In Bare mode the table walker makes up a PTE with V, R, W and X but no U (`sv32_table_walk.v`), and instruction translation still checks U, so every fetch in U mode takes an instruction page fault. The privileged specification allows no protection in Bare mode beyond PMP (`norm:satp_mode_bare_op`). Linux never runs U mode under Bare, so upstream's own use does not hit it |
| `ma_fetch` of `rv32mi` and `rv32si` | A jump to a misaligned target reports the exception with `mepc`/`sepc` on the target; the unprivileged specification reports it on the jump (`norm:taken_cti_misaligned_exc`) |
| `rv32si-p-dirty` | With MPRV set, MPP at S and SUM clear, a store to a U page is not refused |
| `rv32mi-p-shamt` | The test expects an illegal-instruction exception for a shift with `shamt[5]` set; the current specification does not require one for these encodings |
| `illegal`, `breakpoint`, `instret_overflow` and `ma_addr` of `rv32mi` | Not yet diagnosed |

## Limits

Only the Sv32 edition of the core is wired up; upstream's no-MMU editions and its whole SoCs are not.

## License

This repository: 任选其一 [MIT](LICENSE-MIT) · [Apache 2.0](LICENSE-APACHE) · [木兰宽松许可证 第2版](LICENSE-MULAN).

`third_party/kianriscv` stays under **ISC** and `third_party/riscv-tests` under its BSD licence; see their licence files.
