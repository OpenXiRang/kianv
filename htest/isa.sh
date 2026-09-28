#!/usr/bin/env bash
# 标准 riscv-tests 的 p 环境：逐个交叉编译，Verilator 跑，盯 tohost。
# 用法：isa.sh <解出的取值 JSON> [输出目录]
set -euo pipefail
cd "$(dirname "$0")/.."
K=$(realpath "$1")
O=$(realpath -m "${2:-build/isa}")
X=${CROSS:-riscv64-unknown-elf-}
R=$PWD/third_party/riscv-tests
C=$PWD/third_party/kianriscv/linux_socs/kianv_mc_rv32ima_sv32/engineering/kianv_harris_edition
mkdir -p "$O"
knob() { python3 -c "import json, sys; print(json.load(open(sys.argv[1]))[sys.argv[2]])" "$K" "$1"; }

# TLB 条目数上游是宏，各板子在命令行里 -D 进去。
# 不用 iverilog：核里有组合环，iverilog 在同一个时刻里打转，仿真时间一拍都不走；上游用的也是 Verilator
rm -rf "$O/obj"
verilator --binary -Wno-fatal --top-module tb -I"$C" --Mdir "$O/obj" -o tbsim \
  -DNUM_ENTRIES_ITLB="$(knob itlbEntries)" -DNUM_ENTRIES_DTLB="$(knob dtlbEntries)" \
  htest/tb.v "$C"/*.v > "$O/verilator.log" 2>&1 || { tail -20 "$O/verilator.log"; exit 1; }

# 编一个、跑一个，结果写进 $e.log；第二个参数是环境的头文件目录
one() {
  local t=$1 env=$2 e=$3
  # -fno-pic：Linux 工具链默认位置无关，env 里的 la 会出 GOT 重定位
  "${X}gcc" -march=rv32ima_zicsr_zifencei -mabi=ilp32 -static -mcmodel=medany -fvisibility=hidden \
    -nostdlib -nostartfiles -fno-pic -no-pie -I "$env" -I "$R/env/p" -I "$R/isa/macros/scalar" \
    -T "$R/env/p/link.ld" "$t" -o "$e.elf"
  "${X}objcopy" -O binary "$e.elf" "$e.bin"
  od -An -v -tx4 "$e.bin" > "$e.hex"
  rm -f "$e.bin"
  "$O/obj/tbsim" +hex="$e.hex" +tohost="$("${X}nm" "$e.elf" | awk '$3 == "tohost" {print $1}')" > "$e.log" 2>&1 || true
}

# 不适用的不跑：Zacas 不是 A 本身；非对齐访存与 PMP 是可选的，KianV 都没做
SKIP=" rv32ua-p-amocas_w rv32ua-p-amocas_d rv32ui-p-ma_data rv32mi-p-pmpaddr "
# 已知失败，必须恰好失败，哪天过了也算红，好知道该改这里（原因见 README）
KNOWN=" rv32mi-p-scall rv32si-p-scall rv32mi-p-csr rv32si-p-csr
        rv32mi-p-ma_fetch rv32si-p-ma_fetch rv32si-p-dirty rv32mi-p-shamt
        rv32mi-p-illegal rv32mi-p-breakpoint rv32mi-p-instret_overflow rv32mi-p-ma_addr "

n=0; bad=0; kept=0
for s in rv32ui rv32um rv32ua rv32mi rv32si; do
  case $s in rv32u*) env=$PWD/htest/env_s ;; *) env=$R/env/p ;; esac
  for t in "$R"/isa/$s/*.S; do
    b=$s-p-$(basename "$t" .S)
    [[ $SKIP == *" $b "* ]] && continue
    e="$O/$b"
    one "$t" "$env" "$e"
    n=$((n + 1))
    if grep -q '^PASS' "$e.log"; then
      [[ $KNOWN == *" $b"[[:space:]]* ]] && { echo "FAIL $b 是已知失败却过了"; bad=$((bad + 1)); }
    elif [[ $KNOWN == *" $b"[[:space:]]* ]]; then
      kept=$((kept + 1))
    else
      echo "FAIL $b：$(grep -m1 FAIL "$e.log" || tail -1 "$e.log")"; bad=$((bad + 1))
    fi
  done
done

# 已知缺陷：Bare 模式下 U 态一取指就缺页（sv32_table_walk.v 造的页表项没有 U 位，取指翻译照查 U）。
# 原样在 U 态跑一个最简单的，必须失败；哪天过了就是上游修好了，该把 env_s 撤掉
e="$O/rv32ui-p-simple-in-u"
one "$R/isa/rv32ui/simple.S" "$R/env/p" "$e"
if grep -q '^PASS' "$e.log"; then
  echo "FAIL U 态在 Bare 下取指的缺陷不见了，env_s 该撤了"; bad=$((bad + 1))
fi

echo "跑 $n 个，$bad 个不过，已知失败 $kept 个，不适用 $(wc -w <<< "$SKIP") 个"
rm -rf "$O/obj"
[ "$n" -gt 0 ] && [ "$bad" = 0 ]
