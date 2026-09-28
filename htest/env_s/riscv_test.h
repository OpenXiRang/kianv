// 无特权的套件本来在 U 态、satp 为 Bare 下跑，而 KianV 在 Bare 模式下给 U 态的取指判缺页
// （见 README）。这里让它们改在 S 态跑，指令语义不变；U 态那条缺陷由 isa.sh 另外对照
#ifndef KIANV_ENV_S
#define KIANV_ENV_S
#include "../../third_party/riscv-tests/env/p/riscv_test.h"
#undef RVTEST_RV32U
#define RVTEST_RV32U RVTEST_RV32S
#endif
