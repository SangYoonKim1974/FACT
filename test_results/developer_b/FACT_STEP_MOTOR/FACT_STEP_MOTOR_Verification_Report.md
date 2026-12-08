
# F.A.C.T. Project
# FACT_STEP_MOTOR Verification Report

---

## SECTION 01. Document Information

| Item | Description |
|---|---|
| Project | F.A.C.T. |
| Module | FACT_STEP_MOTOR |
| Document Name | FACT_STEP_MOTOR_Verification_Report.md |
| Document Version | V1.0 |
| Date | 2026.12.08 |
| Developer | Developer B |
| Language | Verilog HDL (Verilog-2001) |
| Simulation Tool | ModelSim ALTERA STARTER EDITION 10.1d |
| FPGA Design Tool | Quartus II 13.0 SP1 |
| FPGA Board | HBE-Combo III |
| FPGA Device | Cyclone II EP2C70F672C8 |
| Verification Type | RTL Simulation / FPGA Board Verification |
| Verification Status | COMPLETE - Planned Standalone Tests |
| Final Verification Result | PASS |

### 1.1. Verification Summary

| Verification Type | Total | PASS | FAIL | PENDING |
|---|---:|---:|---:|---:|
| ModelSim RTL Simulation | 16 | 16 | 0 | 0 |
| FPGA Board Verification | 13 | 13 | 0 | 0 |
| TOTAL | 29 | 29 | 0 | 0 |

- ModelSim Verification Pass Rate: 100%
- FPGA Board Verification Pass Rate: 100%
- Total Planned Verification Pass Rate: 100%
- Final Result: PASS

The planned standalone functional verification of
FACT_STEP_MOTOR has been completed.

System integration verification and physical direction
mapping confirmation are managed separately.

---

## SECTION 02. Verification Objective

### 2.1. Verification Purpose

본 문서는 F.A.C.T. Project의 Peripheral Module인
FACT_STEP_MOTOR에 대한 RTL Simulation 및 실제 FPGA Board
기능 검증 결과를 기록하기 위해 작성되었다.

FACT_STEP_MOTOR는 Step Motor의 구동, 정지, 회전 방향 제어 및
Half-Step Sequence 출력을 담당하는 RTL Module이다.

ModelSim을 이용하여 RTL 기능을 검증하고,
HBE-Combo III FPGA Board를 이용하여 실제 Motor 동작 및
LED 상태를 검증하였다.

### 2.2. Verification Objectives

다음 기능을 주요 검증 대상으로 설정하였다.

1. Hardware RESET 기능
2. RESET 해제 후 초기 상태 유지
3. Motor Enable / Disable 기능
4. Motor START / STOP 기능
5. DIR=0 회전 제어 기능
6. DIR=1 회전 제어 기능
7. Half-Step Sequence 출력 기능
8. Step Index 증가 및 감소 기능
9. Step Index Wrap-around 기능
10. Step Enable 입력에 따른 출력 갱신
11. Motor 정지 상태 유지
12. 반복 START / STOP 기능
13. 회전 방향 전환 기능
14. 연속 Motor 구동 안정성
15. 동작 중 RESET 기능
16. Restart Interlock 기능
17. 반복 RESET 동작 일관성
18. 미사용 BUS Switch 입력 독립성

### 2.3. Verification Scope

본 검증은 FACT_STEP_MOTOR의 단독 기능 검증과
FACT_STEP_MOTOR_TEST_TOP을 이용한 FPGA Board
기능 검증을 대상으로 한다.

FACT_FSM 및 다른 Peripheral Module과의 전체 시스템
통합 검증은 본 문서의 검증 범위에 포함하지 않는다.

---

## SECTION 03. Verification Environment

### 3.1. Software Environment

| Item | Configuration |
|---|---|
| HDL | Verilog-2001 |
| Simulation Tool | ModelSim ALTERA STARTER EDITION 10.1d |
| FPGA Design Tool | Quartus II 13.0 SP1 |
| Operating System | Microsoft Windows |
| Version Control | Git |
| Remote Repository | GitHub |
| Local Git Environment | Git Bash |

### 3.2. Hardware Environment

| Item | Configuration |
|---|---|
| FPGA Board | HBE-Combo III |
| FPGA Family | Cyclone II |
| FPGA Device | EP2C70F672C8 |
| FPGA Package | FBGA 672 |
| FPGA Speed Grade | 8 |
| Clock Select SW | 4D |
| Board Clock Frequency Setting | 50 MHz |
| RTL CLK_FREQ_HZ | 50000000 |
| Nominal System Clock Period | 20 ns |
| RESET Input | Main Board RESET |
| RESET Polarity | Active Low |
| Motor Control Input | BUS SW1, BUS SW2 |
| Status Display | LED1 ~ LED8 |
| Motor Output | STEP_A, STEP_B, STEP_AN, STEP_BN |
| I/O Standard | 3.3-V LVTTL |

### 3.3. Clock Configuration

HBE-Combo III FPGA Board의 Clock Select SW를
4D로 설정하여 검증을 수행하였다.

| Clock Select SW | Clock Frequency |
|---|---:|
| 4A | 35 MHz |
| 4B | 40 MHz |
| 4C | 45 MHz |
| 4D | 50 MHz |
| 4E | 55 MHz |
| 4F | 60 MHz |
| 50 | 65 MHz |

본 검증에서 적용한 Clock 설정은 다음과 같다.

- Clock Select SW: 4D
- Board Clock Frequency Setting: 50 MHz
- RTL CLK_FREQ_HZ: 50000000
- Nominal Clock Period: 20 ns
- Configuration Match: PASS

Clock Frequency는 Board 설정표 및 RTL Parameter를
기준으로 확인하였다.

실제 Clock Frequency의 정밀 계측은 수행하지 않았다.

### 3.4. Verification Source Files

| File Type | File Path |
|---|---|
| Timer RTL | rtl/peripheral/FACT_TIMER.v |
| Motor RTL | rtl/peripheral/FACT_STEP_MOTOR.v |
| TestBench | simulation/peripheral/TB_FACT_STEP_MOTOR.v |
| Simulation Script | simulation/peripheral/run_FACT_STEP_MOTOR.do |
| FPGA Test Top | quartus/peripheral_test/FACT_STEP_MOTOR_TEST_TOP.v |
| Quartus Pin Assignment | FACT_ProjectA.qsf |

위 경로는 개발 및 검증 과정에서 사용한 파일 정보를
기준으로 기록하였다.

최종 Repository의 파일 경로 및 Revision은
검증 증적 등록 시 확인한다.

### 3.5. Verification Result Directory

```text
test_results/
└── developer_b/
    └── FACT_STEP_MOTOR/
        ├── FACT_STEP_MOTOR_Verification_Report.md
        ├── hardware/
        └── simulation/
```

---

## SECTION 04. FACT_STEP_MOTOR Interface

### 4.1. Functional Block Diagram

```text
                  +-------------------+
CLK ------------->|                   |
RESETN ---------->|    FACT_TIMER     |
                  |                   |
                  +---------+---------+
                            |
                            | Motor Step Enable
                            v
                  +-------------------+
Motor Enable ---->|                   |
Motor Direction ->| FACT_STEP_MOTOR   |
RESETN ---------->|                   |
CLK ------------->|                   |
                  +---------+---------+
                            |
                            | MOTOR_DATA[3:0]
                            v
                  +-------------------+
                  | Step Motor Driver |
                  +---------+---------+
                            |
                            v
                       Step Motor
```

### 4.2. RTL Functional Interface

| Signal Function | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 bit | System Clock |
| RESETN | Input | 1 bit | Active Low RESET |
| Motor Enable | Input | 1 bit | Motor 구동 허용 |
| Motor Direction | Input | 1 bit | 회전 방향 선택 |
| Motor Step Enable | Input | 1 bit | Step Sequence 갱신 허용 |
| MOTOR_DATA | Output | 4 bits | Step Motor 제어 출력 |

본 표는 RTL의 기능적 Interface를 설명한다.

Motor Enable, Motor Direction 및 Motor Step Enable의
정확한 RTL Port Identifier는 최종 RTL 원문을 기준으로 한다.

### 4.3. FPGA Test Top Interface

| Port Name | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 bit | 50 MHz System Clock |
| RESETN | Input | 1 bit | Main Board RESET |
| BUS_SW[7:0] | Input | 8 bits | BUS Switch Input |
| LED[7:0] | Output | 8 bits | Motor Status Display |
| MOTOR_DATA[3:0] | Output | 4 bits | Step Motor Driver Output |

### 4.4. BUS Switch Assignment

| Board Switch | RTL Signal | Function |
|---|---|---|
| BUS SW1 | BUS_SW[0] | Motor START / STOP |
| BUS SW2 | BUS_SW[1] | Motor Direction |
| BUS SW3 | BUS_SW[2] | Unused |
| BUS SW4 | BUS_SW[3] | Unused |
| BUS SW5 | BUS_SW[4] | Unused |
| BUS SW6 | BUS_SW[5] | Unused |
| BUS SW7 | BUS_SW[6] | Unused |
| BUS SW8 | BUS_SW[7] | Unused |

### 4.5. BUS SW1 Operation

| BUS SW1 | Function |
|---|---|
| OFF | Motor STOP |
| ON | Motor START, if Interlock permits |

RESET 이후 Restart Interlock이 활성화된 경우,
BUS SW1이 ON 상태로 유지되어 있더라도 Motor는
자동으로 재시작하지 않는다.

BUS SW1을 OFF로 변경한 후 다시 ON으로 변경해야
Motor가 정상적으로 재구동된다.

### 4.6. BUS SW2 Operation

| BUS SW2 | Logical Direction | Actual Board Direction |
|---|---|---|
| OFF | DIR=0 | CCW |
| ON | DIR=1 | CW |

기존 RTL 논리 명칭은 DIR=0을 CW,
DIR=1을 CCW로 정의한다.

실제 FPGA Board에서는 다음 방향으로 회전하였다.

- DIR=0: Counterclockwise (CCW)
- DIR=1: Clockwise (CW)

양방향 회전 기능은 정상적으로 검증되었다.

논리적 방향 명칭과 실제 물리적 회전 방향의 차이는
전체 시스템 통합 전에 확인해야 한다.

### 4.7. LED Assignment

| Board LED | RTL Signal | Display Function |
|---|---|---|
| LED1 | LED[0] | Motor RUN |
| LED2 | LED[1] | Motor STOP |
| LED3 | LED[2] | DIR=0 |
| LED4 | LED[3] | DIR=1 |
| LED5 | LED[4] | MOTOR_DATA[0] |
| LED6 | LED[5] | MOTOR_DATA[1] |
| LED7 | LED[6] | MOTOR_DATA[2] |
| LED8 | LED[7] | MOTOR_DATA[3] |

LED3 및 LED4는 실제 물리적 회전 방향 자체가 아닌
논리적 Direction 선택 상태를 표시한다.

Motor가 정지한 상태에서도 Direction 선택 LED는
ON 상태로 유지될 수 있다.

---

## SECTION 05. Motor Parameter Configuration

### 5.1. Motor Timing Parameters

| Parameter | Configuration |
|---|---:|
| CLK_FREQ_HZ | 50000000 |
| MOTOR_STEP_HZ | 100 |
| Nominal System Clock Period | 20 ns |
| Motor Step Frequency | 100 Hz |
| Motor Step Divider | 500000 |
| Motor Step Period | 10 ms |
| Half-Step Sequence Length | 8 |
| Sequence Cycle Period | 80 ms |
| Sequence Cycle Frequency | 12.5 Hz |

### 5.2. Motor Step Divider Calculation

```text
Motor Step Divider
= CLK_FREQ_HZ / MOTOR_STEP_HZ
= 50000000 / 100
= 500000
```

### 5.3. Motor Step Period Calculation

```text
Motor Step Period
= 1 / MOTOR_STEP_HZ
= 1 / 100
= 0.01 sec
= 10 ms
```

### 5.4. Half-Step Sequence Cycle

```text
Sequence Cycle Period
= Motor Step Period x Sequence Length
= 10 ms x 8
= 80 ms
```

```text
Sequence Cycle Frequency
= 1 / 0.08 sec
= 12.5 Hz
```

위 Timing 값은 Clock 설정 및 RTL Parameter를 기준으로
계산한 이론값이다.

실제 Step Enable Pulse 및 Motor Output Timing의
정밀 계측 결과를 의미하지 않는다.

### 5.5. Half-Step Sequence Table

| Step Index | MOTOR_DATA[3:0] | Hex |
|---:|---|---|
| 0 | 1100 | C |
| 1 | 0100 | 4 |
| 2 | 0110 | 6 |
| 3 | 0010 | 2 |
| 4 | 0011 | 3 |
| 5 | 0001 | 1 |
| 6 | 1001 | 9 |
| 7 | 1000 | 8 |

### 5.6. DIR=0 Sequence

```text
Step Index:

0 -> 1 -> 2 -> 3 -> 4 -> 5 -> 6 -> 7 -> 0

MOTOR_DATA:

1100 -> 0100 -> 0110 -> 0010
  ^                       |
  |                       v
1000 <- 1001 <- 0001 <- 0011
```

- Logical Direction: DIR=0
- Existing RTL Direction Name: CW
- Actual FPGA Board Direction: CCW

### 5.7. DIR=1 Sequence

```text
Step Index:

0 -> 7 -> 6 -> 5 -> 4 -> 3 -> 2 -> 1 -> 0

MOTOR_DATA:

1100 -> 1000 -> 1001 -> 0001
  ^                       |
  |                       v
0100 <- 0110 <- 0010 <- 0011
```

- Logical Direction: DIR=1
- Existing RTL Direction Name: CCW
- Actual FPGA Board Direction: CW

### 5.8. Motor Disable Output

Motor Disable 상태에서 예상되는 출력은 다음과 같다.

```text
MOTOR_DATA[3:0] = 4'b0000
```

- Motor Output: Disabled
- LED5 ~ LED8: OFF
- Motor State: STOP

### 5.9. Motor Output LED Sequence

| Step Index | LED5 | LED6 | LED7 | LED8 |
|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 1 | 1 |
| 1 | 0 | 0 | 1 | 0 |
| 2 | 0 | 1 | 1 | 0 |
| 3 | 0 | 1 | 0 | 0 |
| 4 | 1 | 1 | 0 | 0 |
| 5 | 1 | 0 | 0 | 0 |
| 6 | 1 | 0 | 0 | 1 |
| 7 | 0 | 0 | 0 | 1 |

각 Motor Output LED의 이론적 Timing은 다음과 같다.

| Item | Calculated Value |
|---|---:|
| LED ON Time per Sequence | 30 ms |
| LED OFF Time per Sequence | 50 ms |
| LED Cycle Period | 80 ms |
| LED Cycle Frequency | 12.5 Hz |
| LED Duty Cycle | 37.5% |

Motor가 연속 구동되는 동안 LED5~8은
Half-Step Sequence에 따라 반복적으로 점멸한다.

위 값은 이론적 계산값이며 실제 계측값은 아니다.

---

## SECTION 06. ModelSim Verification Result

### 6.1. Simulation Environment

| Item | Configuration |
|---|---|
| Simulation Tool | ModelSim ALTERA STARTER EDITION 10.1d |
| RTL Module | FACT_STEP_MOTOR |
| TestBench | TB_FACT_STEP_MOTOR |
| Simulation Script | run_FACT_STEP_MOTOR.do |
| System Clock Period | 20 ns |
| Simulation Clock Frequency | 50 MHz |
| Simulation End Time | 6711 ns |

### 6.2. Simulation Execution

ModelSim Transcript에서 FACT Project Root로 이동한 후
Simulation Script를 실행한다.

```tcl
cd C:/Users/user/STM32F411_Projects/FACT

do simulation/peripheral/run_FACT_STEP_MOTOR.do
```

### 6.3. RTL Simulation Test Case Summary

다음 표는 기존 ModelSim 검증 과정에서 확인된
16개 Test Case의 기능별 요약이다.

정확한 Test Case 출력 명칭은 원본 Simulation Log를
기준으로 관리한다.

| Test Case | Verification Description | Result |
|---|---|---|
| TC-01 | Hardware RESET | PASS |
| TC-02 | Motor Disabled State | PASS |
| TC-03 | Motor Enable | PASS |
| TC-04 | DIR=0 Sequence | PASS |
| TC-05 | DIR=1 Sequence | PASS |
| TC-06 | Step Index Wrap-around | PASS |
| TC-07 | Reverse Step Operation | PASS |
| TC-08 | Output Hold without Step Enable | PASS |
| TC-09 | Motor Disable during Operation | PASS |
| TC-10 | Motor Re-enable | PASS |
| TC-11 | Step Index Hold during Disable | PASS |
| TC-12 | Motor Restart Operation | PASS |
| TC-13 | Direction Change | PASS |
| TC-14 | Runtime RESET | PASS |
| TC-15 | Repeated Forward / Reverse Step | PASS |
| TC-16 | Step Input Ignore during Disable | PASS |

### 6.4. Simulation Result Summary

| Item | Result |
|---|---:|
| Total Test Cases | 16 |
| PASS | 16 |
| FAIL | 0 |
| Expected / Actual Comparisons | 110 |
| Matched Comparisons | 110 |
| Mismatched Comparisons | 0 |
| Simulation End Time | 6711 ns |
| Pass Rate | 100% |

### 6.5. Simulation Result Summary Format

```text
==================================================
 FACT_STEP_MOTOR RTL VERIFICATION RESULT
==================================================

 TOTAL TEST CASES       : 16
 PASS                   : 16
 FAIL                   : 0

 EXPECTED COMPARISONS   : 110
 MATCHED COMPARISONS    : 110
 MISMATCHED COMPARISONS : 0

 SIMULATION END TIME    : 6711 ns

 FINAL RESULT           : PASS

==================================================
```

위 내용은 검증 결과를 문서화하기 위해 재구성한
Summary이며 원본 Transcript의 직접 인용은 아니다.

### 6.6. Simulation Waveform Verification

Simulation Waveform을 통해 다음 기능을 검증하였다.

- RESET 동작
- Motor Enable / Disable 동작
- Step Index 변경
- DIR=0 Sequence
- DIR=1 Sequence
- MOTOR_DATA 출력 변경
- Step Enable 미인가 시 출력 유지
- Motor Disable 시 출력 비활성화
- Test Case PASS / FAIL Counter

### 6.7. ModelSim Final Result

```text
ModelSim RTL Simulation

TOTAL : 16
PASS  : 16
FAIL  : 0

FINAL RESULT : PASS
```

---

## SECTION 07. FPGA Pin Assignment

### 7.1. FPGA Device Configuration

| Item | Configuration |
|---|---|
| FPGA Family | Cyclone II |
| FPGA Device | EP2C70F672C8 |
| Package | FBGA 672 |
| Speed Grade | 8 |
| Top Level Entity | FACT_STEP_MOTOR_TEST_TOP |
| Default I/O Standard | 3.3-V LVTTL |

### 7.2. Clock and RESET Pin Assignment

| Signal | FPGA Pin | Function |
|---|---|---|
| CLK | PIN_N2 | System Clock |
| RESETN | PIN_C5 | Main Board RESET |

### 7.3. BUS Switch Pin Assignment

| Board Switch | RTL Signal | FPGA Pin |
|---|---|---|
| BUS SW1 | BUS_SW[0] | PIN_T6 |
| BUS SW2 | BUS_SW[1] | PIN_V1 |
| BUS SW3 | BUS_SW[2] | PIN_U7 |
| BUS SW4 | BUS_SW[3] | PIN_U6 |
| BUS SW5 | BUS_SW[4] | PIN_U5 |
| BUS SW6 | BUS_SW[5] | PIN_U4 |
| BUS SW7 | BUS_SW[6] | PIN_V6 |
| BUS SW8 | BUS_SW[7] | PIN_V5 |

### 7.4. LED Pin Assignment

| Board LED | RTL Signal | FPGA Pin |
|---|---|---|
| LED1 | LED[0] | PIN_AE11 |
| LED2 | LED[1] | PIN_AE10 |
| LED3 | LED[2] | PIN_AF9 |
| LED4 | LED[3] | PIN_AF8 |
| LED5 | LED[4] | PIN_AF7 |
| LED6 | LED[5] | PIN_AF6 |
| LED7 | LED[6] | PIN_AF5 |
| LED8 | LED[7] | PIN_B3 |

### 7.5. Step Motor Pin Assignment

| Board Signal | RTL Signal | FPGA Pin |
|---|---|---|
| STEP_A | MOTOR_DATA[3] | PIN_AA23 |
| STEP_B | MOTOR_DATA[2] | PIN_AB24 |
| STEP_AN | MOTOR_DATA[1] | PIN_Y26 |
| STEP_BN | MOTOR_DATA[0] | PIN_AB23 |

### 7.6. Step Motor Sensor

| Board Signal | FPGA Pin | Usage |
|---|---|---|
| STEP_SENSOR | PIN_AA26 | Not Used |

STEP_SENSOR는 현재 FACT_STEP_MOTOR_TEST_TOP의
기능 검증 범위에 포함하지 않았다.

### 7.7. QSF Pin Assignment Reference

```tcl
# =========================================================
# FACT_STEP_MOTOR FPGA Pin Assignment Reference
# =========================================================

# Clock and RESET

set_location_assignment PIN_N2 -to CLK
set_location_assignment PIN_C5 -to RESETN

# BUS Switch

set_location_assignment PIN_T6 -to BUS_SW[0]
set_location_assignment PIN_V1 -to BUS_SW[1]
set_location_assignment PIN_U7 -to BUS_SW[2]
set_location_assignment PIN_U6 -to BUS_SW[3]
set_location_assignment PIN_U5 -to BUS_SW[4]
set_location_assignment PIN_U4 -to BUS_SW[5]
set_location_assignment PIN_V6 -to BUS_SW[6]
set_location_assignment PIN_V5 -to BUS_SW[7]

# LED

set_location_assignment PIN_AE11 -to LED[0]
set_location_assignment PIN_AE10 -to LED[1]
set_location_assignment PIN_AF9 -to LED[2]
set_location_assignment PIN_AF8 -to LED[3]
set_location_assignment PIN_AF7 -to LED[4]
set_location_assignment PIN_AF6 -to LED[5]
set_location_assignment PIN_AF5 -to LED[6]
set_location_assignment PIN_B3 -to LED[7]

# Step Motor

set_location_assignment PIN_AA23 -to MOTOR_DATA[3]
set_location_assignment PIN_AB24 -to MOTOR_DATA[2]
set_location_assignment PIN_Y26 -to MOTOR_DATA[1]
set_location_assignment PIN_AB23 -to MOTOR_DATA[0]
```

위 Pin Assignment는 기존 검증 과정에서 사용한
설정 정보를 기준으로 작성한 Reference이다.

최종 QSF 원문 및 Quartus Pin Planner와의 일치 여부는
검증 증적 등록 시 확인한다.

---

## SECTION 08. FPGA Board Verification Plan

### 8.1. Verification Items

| Test ID | Verification Item | Verification Objective |
|---|---|---|
| HW-000 | Verification Environment | Board 및 Clock 설정 확인 |
| HW-001 | Hardware RESET | RESET 인가 시 초기 상태 확인 |
| HW-002 | RESET Release | RESET 해제 후 정지 상태 확인 |
| HW-003 | DIR=0 Motor RUN | 정방향 Sequence 구동 확인 |
| HW-004 | Motor STOP | START 해제 후 정상 정지 확인 |
| HW-005 | DIR=1 Motor RUN | 역방향 Sequence 구동 확인 |
| HW-006 | Repeated START / STOP | 반복 구동 및 정지 확인 |
| HW-007 | Direction Change | 양방향 회전 전환 확인 |
| HW-008 | Continuous Operation | 60초 연속 구동 확인 |
| HW-009 | Runtime RESET | Motor 동작 중 RESET 확인 |
| HW-010 | Restart Interlock | RESET 후 자동 재시작 방지 |
| HW-011 | Repeated RESET | 반복 RESET 동작 일관성 확인 |
| HW-012 | Unused Switch | 미사용 Switch 입력 독립성 확인 |

### 8.2. Verification Criteria

각 검증 항목은 다음 조건을 기준으로 판정한다.

- Expected Motor State와 Actual Motor State 일치
- Expected LED State와 Actual LED State 일치
- 정상적인 Motor START / STOP
- 정상적인 양방향 회전
- RESET 인가 시 정상 정지
- RESET 해제 후 의도하지 않은 자동 재시작 없음
- 비정상 진동 없음
- 비정상 소음 없음
- 검증 조건 내 의도하지 않은 동작 없음

### 8.3. Result Classification

| Result | Description |
|---|---|
| PASS | 검증 조건 및 예상 동작 만족 |
| FAIL | 예상 동작 불일치 또는 비정상 동작 발생 |
| PENDING | 검증 미수행 또는 판정 보류 |

HW-003 및 HW-005는 논리적 DIR 선택에 따른
양방향 구동 기능을 기준으로 판정한다.

물리적 CW / CCW 명령 매핑에 대한 공식 요구사항
충족 여부는 별도 확인 항목으로 관리한다.

---

## SECTION 09. FPGA Board Detailed Verification Result

### 9.1. HW-000 - Verification Environment

#### Objective

FPGA Board 검증을 수행하기 위한 기본 환경 및
Clock 설정을 확인한다.

#### Verification Configuration

| Item | Configuration |
|---|---|
| FPGA Board | HBE-Combo III |
| FPGA Device | EP2C70F672C8 |
| Top Level Entity | FACT_STEP_MOTOR_TEST_TOP |
| Clock Select SW | 4D |
| Board Clock Frequency Setting | 50 MHz |
| RTL CLK_FREQ_HZ | 50000000 |

#### Verification Result

| Verification Item | Result |
|---|---|
| FPGA Board Environment | PASS |
| Clock Select SW Configuration | PASS |
| RTL Clock Parameter Match | PASS |
| Motor Verification Environment | PASS |

Final Result: **PASS**

---

### 9.2. HW-001 - Hardware RESET

#### Objective

Main Board RESET 인가 시 Motor 및 LED가
정상적인 초기 상태를 유지하는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW1 ~ SW8: OFF
- RESET Button: Main Board RESET
- RESET Hold Time: 3 sec

#### Verification Result

| Item | Expected | Actual | Result |
|---|---|---|---|
| LED1 | OFF | OFF | PASS |
| LED2 | ON | ON | PASS |
| LED3 | ON | ON | PASS |
| LED4 | OFF | OFF | PASS |
| LED5 | OFF | OFF | PASS |
| LED6 | OFF | OFF | PASS |
| LED7 | OFF | OFF | PASS |
| LED8 | OFF | OFF | PASS |
| Motor | STOP | STOP | PASS |

#### Analysis

RESET 인가 중 Motor가 정상적인 정지 상태를 유지하였다.

LED2는 Motor STOP 상태를 표시하고,
LED3은 DIR=0 상태를 표시한다.

Final Result: **PASS**

---

### 9.3. HW-002 - RESET Release

#### Objective

RESET 해제 후 Motor가 자동으로 구동되지 않고
초기 정지 상태를 유지하는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW1 ~ SW8: OFF
- RESET: Release
- Observation Time: 5 sec

#### Verification Result

| Item | Expected | Actual | Result |
|---|---|---|---|
| LED1 | OFF | OFF | PASS |
| LED2 | ON | ON | PASS |
| LED3 | ON | ON | PASS |
| LED4 | OFF | OFF | PASS |
| LED5 | OFF | OFF | PASS |
| LED6 | OFF | OFF | PASS |
| LED7 | OFF | OFF | PASS |
| LED8 | OFF | OFF | PASS |
| Motor | STOP | STOP | PASS |

#### Analysis

RESET 해제 후 Motor는 정상적인 정지 상태를 유지하였다.

비정상적인 자동 구동 및 LED 상태 변경은
관찰되지 않았다.

Final Result: **PASS**

---

### 9.4. HW-003 - DIR=0 Motor RUN

#### Objective

BUS SW1 ON 및 BUS SW2 OFF 조건에서
Motor가 DIR=0 Sequence에 따라 정상적으로
연속 구동되는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW1: ON
- BUS SW2 ~ SW8: OFF
- Observation Time: 10 sec

#### Verification Result

| Item | Expected | Actual | Result |
|---|---|---|---|
| LED1 | ON | ON | PASS |
| LED2 | OFF | OFF | PASS |
| LED3 | ON | ON | PASS |
| LED4 | OFF | OFF | PASS |
| LED5 | Blinking | Blinking | PASS |
| LED6 | Blinking | Blinking | PASS |
| LED7 | Blinking | Blinking | PASS |
| LED8 | Blinking | Blinking | PASS |
| Motor | Continuous RUN | Continuous RUN | PASS |

#### Actual Motor Direction

- Logical Direction: DIR=0
- Actual Direction: CCW
- Abnormal Vibration: None
- Abnormal Noise: None
- Remark: None

#### Analysis

Motor가 DIR=0 조건에서 정상적으로 연속 회전하였다.

실제 회전 방향은 반시계 방향(CCW)으로 확인되었다.

본 항목은 DIR=0 구동 기능을 기준으로 PASS 판정하였다.

물리적 방향 명칭 차이는 SECTION 11 및 SECTION 13에서
별도 관리한다.

Final Result: **PASS**

---

### 9.5. HW-004 - Motor STOP

#### Objective

Motor 구동 중 BUS SW1을 OFF로 변경하였을 때
Motor가 정상적으로 정지하는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW1: ON -> OFF
- BUS SW2 ~ SW8: OFF
- Observation Time after STOP: 5 sec

#### Verification Result

| Item | Expected | Actual | Result |
|---|---|---|---|
| LED1 | OFF | OFF | PASS |
| LED2 | ON | ON | PASS |
| LED3 | ON | ON | PASS |
| LED4 | OFF | OFF | PASS |
| LED5 | OFF | OFF | PASS |
| LED6 | OFF | OFF | PASS |
| LED7 | OFF | OFF | PASS |
| LED8 | OFF | OFF | PASS |
| Motor | STOP | STOP | PASS |

#### Additional Result

- Motor State before STOP: Normal RUN
- Motor State after STOP: Normal STOP
- Automatic Restart: None
- Abnormal Operation: None
- Remark: None

#### Analysis

BUS SW1을 OFF로 변경한 후 Motor가 정상적으로
정지하였다.

LED5~8은 모두 OFF 상태로 변경되었으며,
정지 상태가 정상적으로 유지되었다.

Final Result: **PASS**

---

### 9.6. HW-005 - DIR=1 Motor RUN

#### Objective

BUS SW1 ON 및 BUS SW2 ON 조건에서
Motor가 DIR=1 Sequence에 따라 정상적으로
연속 구동되는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW1: ON
- BUS SW2: ON
- BUS SW3 ~ SW8: OFF
- Observation Time: 10 sec

#### Verification Result

| Item | Expected | Actual | Result |
|---|---|---|---|
| LED1 | ON | ON | PASS |
| LED2 | OFF | OFF | PASS |
| LED3 | OFF | OFF | PASS |
| LED4 | ON | ON | PASS |
| LED5 | Blinking | Blinking | PASS |
| LED6 | Blinking | Blinking | PASS |
| LED7 | Blinking | Blinking | PASS |
| LED8 | Blinking | Blinking | PASS |
| Motor | Continuous RUN | Continuous RUN | PASS |

#### Actual Motor Direction

- Logical Direction: DIR=1
- Actual Direction: CW
- Abnormal Vibration: None
- Abnormal Noise: None
- Remark: None

#### Analysis

Motor가 DIR=1 조건에서 정상적으로 연속 회전하였다.

실제 회전 방향은 시계 방향(CW)으로 확인되었다.

HW-003과 HW-005를 통해 서로 반대되는 방향의
Motor 구동 기능이 정상적으로 동작함을 확인하였다.

Final Result: **PASS**

---

### 9.7. HW-006 - Repeated START / STOP

#### Objective

Motor START 및 STOP 동작을 반복적으로 수행하였을 때
정상적인 구동 및 정지 상태가 유지되는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW2 ~ SW8: OFF
- START Hold Time: 5 sec
- STOP Hold Time: 3 sec
- Repeat Count: 5

#### Verification Result

| Cycle | START | STOP | Actual Direction | Result |
|---|---|---|---|---|
| 1 | PASS | PASS | CCW | PASS |
| 2 | PASS | PASS | CCW | PASS |
| 3 | PASS | PASS | CCW | PASS |
| 4 | PASS | PASS | CCW | PASS |
| 5 | PASS | PASS | CCW | PASS |

#### Result Summary

| Item | Result |
|---|---|
| START Verification | 5/5 PASS |
| STOP Verification | 5/5 PASS |
| Total Sub-operations | 10/10 PASS |
| Nominal Total RUN Time | 25 sec |
| Nominal Total STOP Time | 15 sec |
| Nominal Total Test Time | 40 sec |
| Abnormal Vibration | None |
| Abnormal Noise | None |
| Automatic Restart during STOP | None |
| Remark | None |

#### Analysis

5회의 반복 START / STOP 동작에서 Motor가
정상적으로 구동 및 정지하였다.

반복 동작 중 비정상적인 회전 방향 변경,
진동 및 소음은 관찰되지 않았다.

Final Result: **PASS**

---

### 9.8. HW-007 - Direction Change

#### Objective

Motor 정지 후 Direction을 변경하고 재구동하였을 때
양방향 회전 제어가 정상적으로 동작하는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW3 ~ SW8: OFF
- RUN Time: 5 sec
- STOP Time: 3 sec
- Direction Change Count: 2

#### Verification Result

| Step | BUS SW1 | BUS SW2 | Actual Motor State | Result |
|---|---|---|---|---|
| STEP 1 | ON | OFF | CCW RUN | PASS |
| STEP 2 | OFF | OFF | STOP | PASS |
| STEP 3 | ON | ON | CW RUN | PASS |
| STEP 4 | OFF | ON | STOP | PASS |
| STEP 5 | ON | OFF | CCW RUN | PASS |
| STEP 6 | OFF | OFF | STOP | PASS |

#### Direction Change Sequence

```text
CCW RUN
   |
   v
 STOP
   |
   v
 CW RUN
   |
   v
 STOP
   |
   v
CCW RUN
   |
   v
 STOP
```

#### Result Summary

- Verification Steps: 6/6 PASS
- Direction Changes: 2/2 PASS
- Actual Direction Sequence: CCW -> CW -> CCW
- Nominal Total Test Time: 24 sec
- Abnormal Vibration: None
- Abnormal Noise: None
- Automatic Restart during STOP: None
- Remark: None

#### Analysis

Motor를 완전히 정지시킨 후 Direction을 변경하고
재구동하는 과정에서 정상적인 회전 방향 전환이
확인되었다.

BUS SW1 및 BUS SW2의 4개 조합에 대한
기본 Motor 동작을 확인하였다.

Motor 구동 중 즉시 Direction을 변경하는
Live Direction Reversal은 본 검증 범위에 포함하지 않았다.

Final Result: **PASS**

---

### 9.9. HW-008 - Continuous Operation

#### Objective

Motor가 60초 동안 연속 구동되는 조건에서
정상적인 회전 상태를 유지하는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW1: ON
- BUS SW2 ~ SW8: OFF
- Target Continuous RUN Time: 60 sec

#### Verification Result

| Observation Time | Expected Motor State | Result |
|---|---|---|
| 10 sec | Normal Continuous RUN | PASS |
| 30 sec | Normal Continuous RUN | PASS |
| 60 sec | Normal Continuous RUN | PASS |
| After STOP | Normal STOP | PASS |

#### Additional Result

| Item | Actual Result |
|---|---|
| Actual Motor Direction | CCW maintained |
| Abnormal Vibration | None |
| Abnormal Noise | None |
| Abnormal Heating | None observed |
| Unintended Motor STOP | None |
| STOP after Verification | PASS |
| Remark | None |

#### Theoretical Step Count

| RUN Time | Calculated Half-Steps |
|---|---:|
| 10 sec | 1000 |
| 30 sec | 3000 |
| 60 sec | 6000 |

```text
Calculated Half-Steps
= MOTOR_STEP_HZ x RUN Time
= 100 x 60
= 6000 Half-Steps
```

위 Step Count는 설정된 Motor Step Frequency를 기준으로
계산한 이론값이며 실제 계측값은 아니다.

#### Analysis

60초 연속 구동 중 Motor는 반시계 방향(CCW)을
정상적으로 유지하였다.

비정상 진동, 소음 및 의도하지 않은 정지는
관찰되지 않았다.

발열은 관찰 기준으로 비정상 상태가 없었으며,
정량적인 온도 측정은 수행하지 않았다.

본 결과는 60초 단기 연속 구동 기능에 대한 검증이며,
장시간 내구성 검증을 의미하지 않는다.

Final Result: **PASS**

---

### 9.10. HW-009 - Runtime RESET

#### Objective

Motor 구동 중 Main Board RESET을 인가하였을 때
Motor가 정상적으로 정지하는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- RESET Button: Main Board RESET
- BUS SW2 ~ SW8: OFF
- RUN Time before RESET: 5 sec
- RESET Hold Time: 3 sec
- Observation Time after RESET: 5 sec

#### Verification Result

| Step | Verification Condition | Result |
|---|---|---|
| STEP 1 | Normal RUN before RESET | PASS |
| STEP 2 | Motor STOP during RESET | PASS |
| STEP 3 | STOP after RESET Release | PASS |

#### Additional Result

| Item | Actual Result |
|---|---|
| Motor State during RESET | Normal STOP |
| BUS SW1 OFF during RESET | Completed |
| Automatic Restart after RESET | None |
| Abnormal Vibration | None |
| Abnormal Noise | None |
| Remark | None |

#### Operation Sequence

```text
Motor RUN / BUS SW1 ON
          |
          v
Main Board RESET
          |
          v
Motor STOP
          |
          v
BUS SW1 OFF during RESET
          |
          v
RESET Release
          |
          v
Motor STOP maintained
```

#### Analysis

Motor 구동 중 RESET을 인가하였을 때 Motor가
정상적으로 정지하였다.

RESET 인가 중 BUS SW1을 OFF로 변경한 후
RESET을 해제하였으며 Motor 정지 상태가 유지되었다.

RESET 우선순위 및 구동 중 정지 기능이
정상적으로 동작함을 확인하였다.

Final Result: **PASS**

---

### 9.11. HW-010 - Restart Interlock

#### Objective

BUS SW1이 ON으로 유지된 상태에서 RESET을
인가 및 해제하였을 때 Motor가 의도하지 않게
자동으로 재시작하지 않는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- RESET Button: Main Board RESET
- BUS SW2 ~ SW8: OFF
- RUN Time before RESET: 5 sec
- RESET Hold Time: 3 sec
- Observation Time after RESET: 5 sec
- BUS SW1 OFF Hold Time: 3 sec
- RUN Time after Restart: 5 sec

#### Verification Result

| Step | BUS SW1 | RESET State | Motor State | Result |
|---|---|---|---|---|
| STEP 1 | ON | Released | Normal RUN | PASS |
| STEP 2 | ON | Asserted | STOP | PASS |
| STEP 3 | ON | Released | STOP maintained | PASS |
| STEP 4 | OFF | Released | STOP maintained | PASS |
| STEP 5 | ON | Released | Normal Restart | PASS |

#### Additional Result

| Item | Actual Result |
|---|---|
| BUS SW1 ON during RESET | Maintained |
| BUS SW1 ON during RESET Release | Maintained |
| Automatic Restart after RESET | None |
| Restart after SW1 OFF -> ON | Normal |
| Actual Direction after Restart | CCW |
| Abnormal Vibration | None |
| Abnormal Noise | None |
| Remark | None |

#### Restart Interlock Operation

```text
Motor RUN
BUS SW1 = ON
      |
      v
RESET Asserted
      |
      v
Motor STOP
      |
      v
RESET Released
BUS SW1 = ON
      |
      v
Restart Interlock
Motor STOP maintained
      |
      v
BUS SW1 = OFF
      |
      v
Restart permitted
      |
      v
BUS SW1 = ON
      |
      v
Motor Normal Restart
```

#### Expected Internal Signal Reference

| Signal | STEP 1 | STEP 2 | STEP 3 | STEP 4 | STEP 5 |
|---|---|---|---|---|---|
| RESETN | 1 | 0 | 1 | 1 | 1 |
| BUS_SW[0] | 1 | 1 | 1 | 0 | 1 |
| start_armed | 1 | 0 | 0 | 1 | 1 |
| motor_enable | 1 | 0 | 0 | 0 | 1 |
| MOTOR_DATA | Sequence | 0000 | 0000 | 0000 | Sequence |

위 내부 신호값은 기존 RTL 설계 설명과 외부 동작을
기준으로 작성한 예상값이다.

실제 FPGA 내부 신호를 직접 계측한 결과는 아니다.

#### Analysis

BUS SW1이 ON 상태로 유지되어 있음에도
RESET 해제 후 Motor가 자동으로 재시작하지 않았다.

이후 BUS SW1을 OFF로 변경하고 다시 ON으로
변경하였을 때 Motor가 정상적으로 재구동되었다.

FACT_STEP_MOTOR_TEST_TOP의 Restart Interlock
기능이 검증 조건 내에서 정상적으로 동작하였다.

Final Result: **PASS**

---

### 9.12. HW-011 - Repeated RESET

#### Objective

Main Board RESET 버튼을 반복적으로 인가 및
해제하였을 때 Motor 정지 상태 및 LED 상태가
일관되게 유지되는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- RESET Button: Main Board RESET
- BUS SW1 ~ SW8: OFF
- RESET Hold Time: 3 sec
- Observation Time after RESET: 5 sec
- Repeat Count: 5

#### Verification Result

| Cycle | RESET Assert | RESET Release | Motor State | Result |
|---|---|---|---|---|
| 1 | PASS | PASS | STOP | PASS |
| 2 | PASS | PASS | STOP | PASS |
| 3 | PASS | PASS | STOP | PASS |
| 4 | PASS | PASS | STOP | PASS |
| 5 | PASS | PASS | STOP | PASS |

#### LED State Reference

| LED | RESET Assert | RESET Release |
|---|---|---|
| LED1 | OFF | OFF |
| LED2 | ON | ON |
| LED3 | ON | ON |
| LED4 | OFF | OFF |
| LED5 | OFF | OFF |
| LED6 | OFF | OFF |
| LED7 | OFF | OFF |
| LED8 | OFF | OFF |

#### Additional Result

| Item | Actual Result |
|---|---|
| RESET Assert Verification | 5/5 PASS |
| RESET Release Verification | 5/5 PASS |
| Total Sub-operations | 10/10 PASS |
| Motor State | STOP maintained |
| LED State Consistency | All matched |
| Automatic Restart | None |
| Abnormal Vibration | None |
| Abnormal Noise | None |
| Remark | None |

#### Verification Time

```text
RESET Assert Time
= 3 sec x 5
= 15 sec

RESET Release Observation Time
= 5 sec x 5
= 25 sec

Nominal Total Verification Time
= 15 sec + 25 sec
= 40 sec
```

#### Analysis

5회의 반복 RESET 과정에서 Motor 정지 상태와
LED 초기 상태가 일관되게 유지되었다.

RESET 해제 후 자동 재시작 및 비정상 동작은
관찰되지 않았다.

Final Result: **PASS**

---

### 9.13. HW-012 - Unused Switch Verification

#### Objective

Motor 정지 상태 및 구동 상태에서 미사용 입력인
BUS SW3 ~ SW8을 변경하였을 때 Motor 및 LED
동작에 영향을 주지 않는지 확인한다.

#### Verification Condition

- Clock Select SW: 4D
- BUS SW2: OFF
- RESET: Released
- BUS SW3 ~ SW8: Individual ON / OFF
- Switch ON Hold Time: 2 sec
- Switch OFF Hold Time: 2 sec

#### TEST A - Motor STOP

- BUS SW1: OFF
- BUS SW2: OFF
- Motor Expected State: STOP
- BUS SW3 ~ SW8: Individual ON -> OFF

#### TEST B - Motor RUN

- BUS SW1: ON
- BUS SW2: OFF
- Motor Expected State: CCW RUN
- BUS SW3 ~ SW8: Individual ON -> OFF

#### Verification Result

| Switch | TEST A (STOP) | TEST B (RUN) | Result |
|---|---|---|---|
| BUS SW3 | PASS | PASS | PASS |
| BUS SW4 | PASS | PASS | PASS |
| BUS SW5 | PASS | PASS | PASS |
| BUS SW6 | PASS | PASS | PASS |
| BUS SW7 | PASS | PASS | PASS |
| BUS SW8 | PASS | PASS | PASS |

#### Additional Result

| Item | Actual Result |
|---|---|
| TEST A Result | 6/6 PASS |
| TEST B Result | 6/6 PASS |
| Total Switch Conditions | 12/12 PASS |
| Unintended START during STOP | None |
| Unintended STOP during RUN | None |
| Actual Motor Direction | CCW maintained |
| LED State | All expected states maintained |
| Abnormal Vibration | None |
| Abnormal Noise | None |
| Final Motor STOP | PASS |
| Remark | None |

#### Expected LED State Reference

| LED | TEST A (STOP) | TEST B (RUN) |
|---|---|---|
| LED1 | OFF | ON |
| LED2 | ON | OFF |
| LED3 | ON | ON |
| LED4 | OFF | OFF |
| LED5 | OFF | Blinking |
| LED6 | OFF | Blinking |
| LED7 | OFF | Blinking |
| LED8 | OFF | Blinking |

#### Analysis

Motor 정지 상태에서 BUS SW3 ~ SW8을 변경하였을 때
의도하지 않은 Motor START가 발생하지 않았다.

Motor 구동 상태에서 BUS SW3 ~ SW8을 변경하였을 때
의도하지 않은 Motor STOP 및 회전 방향 변경이
발생하지 않았다.

모든 LED는 예상 상태를 정상적으로 유지하였다.

검증 완료 후 BUS SW1을 OFF로 변경하였으며
Motor가 정상적으로 정지하였다.

미사용 BUS Switch의 개별 변경에 대한
입력 독립성이 확인되었다.

Final Result: **PASS**

---

## SECTION 10. FPGA Board Normal Operation Reference

### 10.1. Normal Motor Operation Table

다음 표는 RESET 해제 및 Restart Interlock의
구동 허용 조건이 충족된 상태를 기준으로 한다.

| BUS SW1 | BUS SW2 | Motor State | Actual Direction |
|---|---|---|---|
| OFF | OFF | STOP | N/A |
| OFF | ON | STOP | N/A |
| ON | OFF | RUN | CCW |
| ON | ON | RUN | CW |

### 10.2. Normal LED Operation Table

| Operation | LED1 | LED2 | LED3 | LED4 | LED5 | LED6 | LED7 | LED8 |
|---|---|---|---|---|---|---|---|---|
| RESET, All SW OFF | OFF | ON | ON | OFF | OFF | OFF | OFF | OFF |
| STOP, DIR=0 | OFF | ON | ON | OFF | OFF | OFF | OFF | OFF |
| STOP, DIR=1 | OFF | ON | OFF | ON | OFF | OFF | OFF | OFF |
| RUN, DIR=0 | ON | OFF | ON | OFF | BLINK | BLINK | BLINK | BLINK |
| RUN, DIR=1 | ON | OFF | OFF | ON | BLINK | BLINK | BLINK | BLINK |
| Interlock, DIR=0 | OFF | ON | ON | OFF | OFF | OFF | OFF | OFF |

### 10.3. Motor STOP Reference

```text
BUS SW1 : OFF
BUS SW2 : OFF

LED1 : OFF
LED2 : ON
LED3 : ON
LED4 : OFF
LED5 : OFF
LED6 : OFF
LED7 : OFF
LED8 : OFF

MOTOR_DATA Expected : 0000

Motor State : STOP
```

### 10.4. DIR=0 RUN Reference

```text
BUS SW1 : ON
BUS SW2 : OFF

LED1 : ON
LED2 : OFF
LED3 : ON
LED4 : OFF
LED5 : BLINKING
LED6 : BLINKING
LED7 : BLINKING
LED8 : BLINKING

Motor State      : RUN
Actual Direction : CCW
```

### 10.5. DIR=1 RUN Reference

```text
BUS SW1 : ON
BUS SW2 : ON

LED1 : ON
LED2 : OFF
LED3 : OFF
LED4 : ON
LED5 : BLINKING
LED6 : BLINKING
LED7 : BLINKING
LED8 : BLINKING

Motor State      : RUN
Actual Direction : CW
```

### 10.6. Restart Interlock Reference

```text
1. BUS SW1 ON
2. Motor RUN
3. Main Board RESET Assert
4. Motor STOP
5. RESET Release with BUS SW1 ON
6. Motor STOP maintained
7. BUS SW1 OFF
8. BUS SW1 ON
9. Motor Normal Restart
```

### 10.7. RESET Related Verification Summary

| Test ID | Verification Item | Result |
|---|---|---|
| HW-001 | Hardware RESET | PASS |
| HW-002 | RESET Release | PASS |
| HW-009 | Runtime RESET | PASS |
| HW-010 | Restart Interlock | PASS |
| HW-011 | Repeated RESET | PASS |

RESET Related Verification: **5/5 PASS**

---

## SECTION 11. Previous Issues and Corrective Actions

### 11.1. ISSUE-001 - ModelSim Project Root Detection

#### Issue Description

ModelSim Simulation Script 실행 과정에서
현재 작업 경로와 FACT Project Root 경로가
일치하지 않는 문제가 발생하였다.

이로 인해 RTL 및 TestBench 파일 경로를
정상적으로 확인하지 못하였다.

#### Cause

ModelSim이 Quartus Simulation 작업 경로에서
실행되었으며 FACT Project Root를 정상적으로
탐색하지 못하였다.

#### Corrective Action

ModelSim Transcript에서 FACT Project Root로
직접 이동한 후 Simulation Script를 실행하였다.

```tcl
cd C:/Users/user/STM32F411_Projects/FACT

do simulation/peripheral/run_FACT_STEP_MOTOR.do
```

Project Root 탐색 방식 및 오류 처리 개선은
Simulation Script 유지보수 항목으로 관리한다.

#### Verification Result

- RTL Compilation: Successful
- TestBench Execution: Successful
- ModelSim Verification: 16/16 PASS

#### Status

RESOLVED FOR VERIFICATION EXECUTION

최종 Simulation Script Revision 및 Root 자동 탐색
개선 적용 여부는 별도 확인한다.

---

### 11.2. ISSUE-002 - Motor Direction Mapping Difference

#### Issue Description

기존 RTL의 논리적 CW / CCW 명칭과
실제 FPGA Board Motor 회전 방향이
반대로 관찰되었다.

#### Observed Result

| Direction | RTL Logical Name | Actual Board Direction |
|---|---|---|
| DIR=0 | CW | CCW |
| DIR=1 | CCW | CW |

#### Analysis

Motor는 DIR=0 및 DIR=1 조건에서 각각
서로 반대 방향으로 정상 회전하였다.

따라서 양방향 Motor 제어 기능은 정상이다.

물리적 방향 차이는 Motor Coil 연결 순서,
Board Driver 연결 구조 및 회전 방향 관찰 기준과
관련될 가능성이 있다.

정확한 원인은 Board 회로 및 Motor 연결 구조를
추가 확인해야 한다.

#### Corrective Action

현재 단독 기능 검증 단계에서는 RTL 및 QSF를
임의로 수정하지 않는다.

실제 Board 회전 방향을 Verification Report에
기록하고 전체 시스템 통합 전에 공식 Direction
요구사항과 비교한다.

#### Status

FUNCTIONAL VERIFICATION: PASS

PHYSICAL DIRECTION MAPPING: OPEN

---

### 11.3. ISSUE-003 - Motor Output LED Blinking

#### Observation

Motor가 실제 FPGA Board에서 연속 구동되는 동안
LED5 ~ LED8이 모두 반복적으로 점멸하였다.

#### Analysis

MOTOR_DATA[3:0]는 8개의 Half-Step Sequence를
반복적으로 출력한다.

각 MOTOR_DATA Bit가 Sequence에 따라 ON / OFF
상태를 반복하므로 LED5 ~ LED8이 점멸하는 것은
정상적인 동작이다.

#### Calculated Timing Reference

| Item | Calculated Value |
|---|---:|
| Motor Step Period | 10 ms |
| Sequence Cycle Period | 80 ms |
| LED Cycle Frequency | 12.5 Hz |
| LED Duty Cycle | 37.5% |

#### Corrective Action

RTL 수정 불필요.

LED 점멸 동작을 정상 Board 동작 기준으로 관리한다.

#### Status

CLOSED - NORMAL OPERATION

---

### 11.4. Issue Summary

| Issue ID | Description | Status |
|---|---|---|
| ISSUE-001 | ModelSim Project Root Detection | Execution Resolved |
| ISSUE-002 | Physical Direction Mapping Difference | Open |
| ISSUE-003 | Motor Output LED Blinking | Closed - Normal |

---

## SECTION 12. Verification Evidence

### 12.1. Evidence Directory Structure

```text
FACT_STEP_MOTOR/
├── FACT_STEP_MOTOR_Verification_Report.md
├── simulation/
│   ├── run_FACT_STEP_MOTOR_result_log_01.txt
│   └── TB_FACT_STEP_MOTOR_results.png
└── hardware/
    ├── FACT_STEP_MOTOR_Pin_Assignment.png
    ├── FACT_STEP_MOTOR_RESET.jpg
    ├── FACT_STEP_MOTOR_RUN_CCW.jpg
    ├── FACT_STEP_MOTOR_RUN_CW.jpg
    └── FACT_STEP_MOTOR_STOP.jpg
```

위 구조 및 파일명은 검증 증적 등록을 위한
권장 관리 기준이다.

실제 파일 존재 및 GitHub 등록 여부를 확인한 후
Evidence Status를 업데이트한다.

### 12.2. ModelSim Verification Evidence

| Evidence ID | File Name | Description | Status |
|---|---|---|---|
| SIM-001 | run_FACT_STEP_MOTOR_result_log_01.txt | Simulation Result Log | Registration Pending |
| SIM-002 | TB_FACT_STEP_MOTOR_results.png | Simulation Waveform | Registration Pending |

### 12.3. FPGA Board Verification Evidence

| Evidence ID | File Name | Description | Status |
|---|---|---|---|
| HW-E001 | FACT_STEP_MOTOR_Pin_Assignment.png | Quartus Pin Planner | Registration Pending |
| HW-E002 | FACT_STEP_MOTOR_RESET.jpg | RESET State | Registration Pending |
| HW-E003 | FACT_STEP_MOTOR_RUN_CCW.jpg | DIR=0 RUN State | Registration Pending |
| HW-E004 | FACT_STEP_MOTOR_RUN_CW.jpg | DIR=1 RUN State | Registration Pending |
| HW-E005 | FACT_STEP_MOTOR_STOP.jpg | Motor STOP State | Registration Pending |

### 12.4. Additional Hardware Evidence

다음 검증 항목에 대해서는 필요에 따라
사진 또는 동영상 증적을 추가 등록한다.

| Test ID | Evidence Description |
|---|---|
| HW-006 | Repeated START / STOP |
| HW-007 | Direction Change |
| HW-008 | Continuous Operation |
| HW-009 | Runtime RESET |
| HW-010 | Restart Interlock |
| HW-011 | Repeated RESET |
| HW-012 | Unused Switch Verification |

정지 사진만으로 확인하기 어려운 회전 방향,
연속 구동 및 Restart Interlock 동작은
동영상 또는 상세 검증 기록을 이용하여 관리할 수 있다.

### 12.5. Evidence Registration Policy

- Simulation Log는 원본 Transcript를 등록한다.
- Simulation Waveform은 실제 ModelSim 화면을 등록한다.
- Pin Assignment는 실제 Quartus Pin Planner 화면을 등록한다.
- Hardware Evidence는 실제 FPGA Board 검증 자료를 등록한다.
- Evidence 파일명과 검증 항목을 일관되게 관리한다.
- 미등록 증적은 Registration Pending으로 관리한다.
- 실제 증적 등록 후 Report에 상대 경로 Link를 추가한다.

---

## SECTION 13. Verification Limitations and Pending Items

### 13.1. Verification Limitations

본 검증은 계획된 FACT_STEP_MOTOR 단독 기능 검증 및
FPGA Board 관찰 기반 검증을 대상으로 수행하였다.

다음 항목은 본 검증의 제한 사항이다.

1. 실제 System Clock Frequency 정밀 계측 미수행
2. Motor Step Enable Pulse Width 정밀 계측 미수행
3. Motor Step Frequency 정밀 계측 미수행
4. RESET 응답 시간 정밀 계측 미수행
5. 실제 FPGA 내부 Register Signal 직접 계측 미수행
6. Motor Coil Current 정밀 계측 미수행
7. Motor RPM 및 실제 회전각 정밀 계측 미수행
8. Motor Temperature 정량 측정 미수행
9. 60초를 초과하는 장시간 내구성 검증 미수행
10. Motor 부하 조건별 구동 검증 미수행
11. Motor 구동 중 즉시 Direction 전환 검증 미수행
12. 미사용 Switch 동시 변경 및 고속 변경 검증 미수행
13. DIR=1 구동 중 미사용 Switch 변경 검증 미수행
14. STEP_SENSOR 기능 검증 미수행
15. 전체 F.A.C.T. System Integration Verification 미수행

### 13.2. Pending Items

| Item ID | Description | Status |
|---|---|---|
| P-001 | Physical CW / CCW Direction Mapping Confirmation | OPEN |
| P-002 | ModelSim Log Registration | PENDING |
| P-003 | ModelSim Waveform Registration | PENDING |
| P-004 | Quartus Pin Assignment Evidence Registration | PENDING |
| P-005 | FPGA Board Evidence Registration | PENDING |
| P-006 | Final RTL / QSF Revision Confirmation | PENDING |
| P-007 | Simulation Script Revision Confirmation | PENDING |
| P-008 | FACT_FSM Integration Verification | PENDING |
| P-009 | Full System Integration Verification | PENDING |
| P-010 | GitHub README Verification Status Update | PENDING |

### 13.3. Verification Status Definition

계획된 단독 기능 검증 항목의 PENDING 수량은 0이다.

그러나 증적 등록, 물리적 Direction Mapping 확인,
Source Revision 확인 및 전체 시스템 통합 검증은
별도 후속 작업으로 남아 있다.

따라서 본 문서의 COMPLETE 및 PASS는
계획된 단독 기능 검증 범위에 한정한다.

---

## SECTION 14. Final Verification Result

### 14.1. ModelSim RTL Simulation Result

| Item | Result |
|---|---:|
| Total Test Cases | 16 |
| PASS | 16 |
| FAIL | 0 |
| PENDING | 0 |
| Expected / Actual Comparisons | 110/110 |
| Pass Rate | 100% |

Final Result: **PASS**

### 14.2. FPGA Board Verification Result

| Test ID | Verification Item | Result |
|---|---|---|
| HW-000 | Verification Environment | PASS |
| HW-001 | Hardware RESET | PASS |
| HW-002 | RESET Release | PASS |
| HW-003 | DIR=0 Motor RUN | PASS |
| HW-004 | Motor STOP | PASS |
| HW-005 | DIR=1 Motor RUN | PASS |
| HW-006 | Repeated START / STOP | PASS |
| HW-007 | Direction Change | PASS |
| HW-008 | Continuous Operation | PASS |
| HW-009 | Runtime RESET | PASS |
| HW-010 | Restart Interlock | PASS |
| HW-011 | Repeated RESET | PASS |
| HW-012 | Unused Switch Verification | PASS |

| Item | Result |
|---|---:|
| Total Hardware Test Items | 13 |
| PASS | 13 |
| FAIL | 0 |
| PENDING | 0 |
| Pass Rate | 100% |

Final Result: **PASS**

### 14.3. Total Verification Result

| Verification Type | TOTAL | PASS | FAIL | PENDING |
|---|---:|---:|---:|---:|
| ModelSim RTL Simulation | 16 | 16 | 0 | 0 |
| FPGA Board Verification | 13 | 13 | 0 | 0 |
| TOTAL | 29 | 29 | 0 | 0 |

### 14.4. Functional Verification Summary

| Verification Function | Result |
|---|---|
| RTL Simulation | PASS |
| Hardware RESET | PASS |
| RESET Release | PASS |
| Motor START | PASS |
| Motor STOP | PASS |
| DIR=0 Motor RUN | PASS |
| DIR=1 Motor RUN | PASS |
| Bidirectional Motor Control | PASS |
| Repeated START / STOP | PASS |
| Direction Change after STOP | PASS |
| 60 sec Continuous Operation | PASS |
| Runtime RESET | PASS |
| Restart Interlock | PASS |
| Repeated RESET | PASS |
| Unused Switch Verification | PASS |

### 14.5. Final Assessment

FACT_STEP_MOTOR의 ModelSim RTL Simulation에서
총 16개의 Test Case가 모두 PASS하였다.

Expected / Actual 비교 결과는 110/110 일치하였다.

HBE-Combo III FPGA Board를 이용한 HW-000 ~ HW-012
총 13개의 계획된 Hardware Verification 항목도
모두 PASS하였다.

Motor START / STOP, 양방향 회전, 반복 구동,
회전 방향 전환, 60초 연속 구동, 동작 중 RESET,
Restart Interlock, 반복 RESET 및 미사용 Switch
입력 독립성이 정상적으로 검증되었다.

검증 조건 내에서 비정상적인 Motor 진동, 소음 및
의도하지 않은 START / STOP은 관찰되지 않았다.

현재 검증 결과를 기준으로 추가적인 RTL 및 QSF
수정은 필요하지 않은 것으로 판단한다.

다만 기존 RTL의 논리적 Direction 명칭과
실제 물리적 회전 방향의 차이는 전체 시스템
통합 전에 확인해야 한다.

### 14.6. Final Verification Status

```text
=========================================================
 F.A.C.T. PROJECT
 FACT_STEP_MOTOR VERIFICATION REPORT
=========================================================

 Developer              : Developer B
 Report Version         : V1.0
 Verification Date      : 2026.12.08

 FPGA Board             : HBE-Combo III
 FPGA Device            : EP2C70F672C8
 Clock Select SW        : 4D
 Clock Setting          : 50 MHz

---------------------------------------------------------
 MODELSIM RTL SIMULATION
---------------------------------------------------------

 TOTAL                  : 16
 PASS                   : 16
 FAIL                   : 0
 PENDING                : 0

 RESULT                 : PASS

---------------------------------------------------------
 FPGA BOARD VERIFICATION
---------------------------------------------------------

 TOTAL                  : 13
 PASS                   : 13
 FAIL                   : 0
 PENDING                : 0

 RESULT                 : PASS

---------------------------------------------------------
 TOTAL PLANNED VERIFICATION
---------------------------------------------------------

 TOTAL                  : 29
 PASS                   : 29
 FAIL                   : 0
 PENDING                : 0

 PASS RATE              : 100%

 FINAL RESULT           : PASS
 STANDALONE STATUS      : COMPLETE

---------------------------------------------------------
 FOLLOW-UP ITEMS
---------------------------------------------------------

 Evidence Registration  : PENDING
 Direction Mapping      : OPEN
 Source Revision Check  : PENDING
 System Integration     : PENDING

=========================================================
 END OF VERIFICATION RESULT
=========================================================
```

---

## SECTION 15. Revision History

| Version | Date | Developer | Description |
|---|---|---|---|
| V1.0 | 2026.12.08 | Developer B | Initial FACT_STEP_MOTOR Verification Report |

### V1.0 Revision Details

- Added Document Information.
- Added Verification Objective.
- Added Verification Environment.
- Added FACT_STEP_MOTOR Interface.
- Added Motor Parameter Configuration.
- Added Half-Step Sequence Reference.
- Added ModelSim RTL Simulation Result.
- Added FPGA Pin Assignment Reference.
- Added FPGA Board Verification Plan.
- Added HW-000 ~ HW-012 Detailed Verification Results.
- Added Restart Interlock Verification Result.
- Added Repeated RESET Verification Result.
- Added Unused Switch Verification Result.
- Added FPGA Board Normal Operation Reference.
- Added Physical Direction Mapping Difference.
- Added Previous Issues and Corrective Actions.
- Added Verification Evidence Registration Plan.
- Added Verification Limitations and Pending Items.
- Added Final Verification Result.

---

## END OF DOCUMENT

```text
Project   : F.A.C.T.
Module    : FACT_STEP_MOTOR
Document  : Verification Report
Version   : V1.0
Developer : Developer B

ModelSim RTL Simulation : 16/16 PASS
FPGA Board Verification : 13/13 PASS
Total Verification      : 29/29 PASS

Final Result            : PASS
Standalone Verification : COMPLETE
```

---
