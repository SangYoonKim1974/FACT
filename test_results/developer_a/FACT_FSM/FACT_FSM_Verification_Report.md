
# F.A.C.T. Project
# FACT_FSM Verification Report

---

## 01. Document Information

| Item | Description |
|---|---|
| Project Name | F.A.C.T. |
| Document Name | FACT_FSM Verification Report |
| File Name | FACT_FSM_Verification_Report.md |
| Document ID | FACT-A03-VR |
| Document Version | V1.0 |
| Date | 2026.12.09 |
| Developer | Developer A |
| Module ID | A-03 |
| RTL File | FACT_FSM.v |
| RTL Version | V1.0 |
| Test TOP File | FACT_FSM_TEST_TOP.v |
| Test TOP Version | V1.1 (Recommended) |
| HDL Language | Verilog HDL |
| FPGA Board | HBE-Combo III |
| System Clock | 50 MHz |
| Virtual Verification | REPORTED PASS |
| FPGA Basic Verification | REPORTED PASS |
| ModelSim Verification | NOT CONFIRMED |
| Overall Status | PARTIALLY VERIFIED |

---

## 02. Verification Objective

본 문서는 F.A.C.T. 프로젝트의 핵심 시스템 제어 모듈인
FACT_FSM의 설계 기능 및 검증 결과를 종합적으로 관리하기
위하여 작성되었다.

FACT_FSM은 시스템의 현재 상태와 입력 명령을 기반으로
생산 장비의 동작 상태를 제어하는 Finite State Machine이다.

주요 검증 목적은 다음과 같다.

1. 시스템 초기화 기능 검증
2. 정상 생산 시작 기능 검증
3. 생산 수량 증가 제어 검증
4. 목표 생산 수량 도달 검증
5. 생산 일시 정지 기능 검증
6. 생산 재시작 기능 검증
7. 생산 중 목표 수량 변경 제한 검증
8. 시스템 오류 처리 검증
9. 오류 발생 이후 시스템 복구 검증
10. 최소 및 최대 생산 수량 경계 검증
11. 생산 완료 이후 추가 생산 제한 검증
12. Main RESET 및 Logical RESET 검증
13. Button Debounce 및 One-shot Pulse 검증
14. 동시 명령 우선순위 검증
15. Motor Enable 제어 검증
16. 생산 완료 및 오류 이벤트 관리 검증
17. FPGA LED 상태 표시 검증
18. 향후 시스템 통합 검증을 위한 기능 안정성 확보

---

## 03. Verification Scope

### 03.1. Verification Target

| No. | File Name | Description |
|---|---|---|
| 01 | FACT_FSM.v | Core FSM RTL |
| 02 | TB_FACT_FSM.v | RTL Simulation TestBench |
| 03 | run_FACT_FSM.do | ModelSim Simulation Script |
| 04 | FACT_FSM_TEST_TOP.v | FPGA Hardware Test Wrapper |
| 05 | FACT_FSM_TEST.qsf | FPGA Pin Assignment |
| 06 | FACT_FSM_TEST.sdc | Timing Constraint |

### 03.2. Verification Classification

| Verification Type | Description |
|---|---|
| Design Review | FSM 설계 및 기능 요구사항 검토 |
| Virtual Checklist | 가상 검증 체크리스트 제출 결과 |
| Virtual Functional Model | 기능 모델 실행 및 결과 비교 |
| RTL Simulation | ModelSim 기반 실제 RTL 검증 |
| FPGA Hardware | 실제 FPGA 보드 동작 검증 |
| System Integration | FACT_TOP 및 관련 모듈 통합 검증 |

### 03.3. Verification Status Definition

| Status | Description |
|---|---|
| PASS | 해당 검증의 정상 결과가 확인됨 |
| FAIL | 예상 결과와 실제 결과가 불일치함 |
| REPORTED PASS | 사용자가 PASS 결과를 제출함 |
| PARTIALLY VERIFIED | 일부 검증 범위 또는 근거만 확보됨 |
| NOT CONFIRMED | 검증 실행 여부 또는 결과가 확인되지 않음 |
| NOT EXECUTED | 해당 검증이 수행되지 않음 |
| PENDING | 향후 검증 예정 |
| N/A | 해당 검증 범위에 적용되지 않음 |

### 03.4. Verification Evidence Policy

본 문서의 가상 검증 결과는 사용자 제출 체크리스트를
기준으로 기록한다.

가상 기능 모델의 결과와 실제 RTL Simulation 결과는
동일한 검증 결과로 취급하지 않는다.

실제 FPGA 보드 검증 결과는 사용자가 보고한 관측 결과를
기준으로 기록하며, 내부 신호의 직접 측정 결과와 구분한다.

Transcript, Waveform 및 FPGA 사진은 실제 자료가 확보된
경우에만 검증 증거로 등록한다.

---

## 04. Development Environment

| Item | Specification |
|---|---|
| FPGA Board | HBE-Combo III |
| HDL | Verilog HDL |
| FPGA Design Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim ALTERA 10.1d |
| System Clock | 50 MHz |
| Clock Period | 20 ns |
| Target Count Width | 4 bit |
| Current Count Width | 4 bit |
| Maximum Count | 15 |
| Minimum Valid Target | 1 |
| FSM State Width | 3 bit |
| Number of FSM States | 5 |
| Button Debounce Time | 20 ms |
| Button Input Polarity | Active High |
| Main RESET Polarity | Active Low |
| LED Output Polarity | Active High |
| Version Control | Git / GitHub |

### 04.1. Clock Calculation

    System Clock Frequency = 50,000,000 Hz

    Clock Period = 1 / 50,000,000

                 = 20 ns

### 04.2. Button Debounce Calculation

    CLK_FREQ_HZ = 50,000,000

    DEBOUNCE_MS = 20

    DEBOUNCE_CYCLES
        = (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS
        = 50,000 * 20
        = 1,000,000 Clock Cycles

Button 입력은 설정된 Debounce 조건을 만족한 이후
안정된 입력으로 처리하도록 설계한다.

One-shot 명령 펄스의 설계상 길이는 1 Clock Cycle이며,
50 MHz 환경에서는 20 ns에 해당한다.

위 시간은 설계 설정값에 따른 계산 결과이며,
실제 파형 측정값은 아니다.

---

## 05. FACT_FSM System Architecture

### 05.1. System Block Diagram

```mermaid
flowchart TD
    A[Button Switch] --> B[Input Synchronizer]
    B --> C[Debounce Logic]
    C --> D[One-shot Pulse Generator]
    D --> E[FACT_FSM]

    F[BUS Switch] --> G[Switch Synchronizer]
    G --> H[Target Count Register]

    H --> I[Target Condition Logic]
    J[Current Count Register] --> I
    I --> E

    E -->|config_en| H
    E -->|count_update_en| J
    E -->|motor_enable| K[Motor Enable Monitor]
    E -->|system_state| L[State LED Decoder]
    E -->|done_pulse| M[Done Event Latch]
    E -->|error_pulse| N[Error Event Latch]

    L --> O[LED Output]
    K --> O
    M --> O
    N --> O
```

### 05.2. Module Function

FACT_FSM은 입력 명령과 현재 시스템 상태,
목표 수량 관련 조건을 기반으로 다음 상태를 결정한다.

FACT_FSM_TEST_TOP은 독립적인 FPGA 검증을 위하여
다음 기능을 제공한다.

- Button 입력 동기화
- Button Debounce
- One-shot Pulse 생성
- BUS Switch 입력 동기화
- 목표 생산 수량 저장
- 현재 생산 수량 관리
- 목표 수량 도달 조건 생성
- FSM 상태 LED 표시
- Motor Enable LED 표시
- Done Event Latch
- Error Event Latch

FACT_FSM 자체는 생산 수량을 저장하는 모듈이 아니다.

현재 생산 수량 및 목표 생산 수량의 저장 기능은
독립 검증용 TEST_TOP 또는 시스템 통합 시 관련
Register 모듈에서 담당한다.

---

## 06. FACT_FSM Input / Output Interface

### 06.1. Input Signals

| Signal Name | Width | Description |
|---|---:|---|
| CLK | 1 bit | System Clock |
| RESETN | 1 bit | Active Low Hardware Reset |
| cmd_start | 1 bit | 생산 시작 및 재시작 명령 |
| cmd_stop | 1 bit | 생산 일시 정지 명령 |
| cmd_reset | 1 bit | Logical Reset 명령 |
| cmd_product | 1 bit | 생산 완료 개별 이벤트 |
| cmd_error | 1 bit | 시스템 오류 발생 명령 |
| target_valid | 1 bit | 목표 수량 유효 여부 |
| target_reached | 1 bit | 현재 수량의 목표 도달 여부 |
| next_reached | 1 bit | 다음 수량의 목표 도달 여부 |

### 06.2. Output Signals

| Signal Name | Width | Description |
|---|---:|---|
| system_state | 3 bit | 현재 FSM 상태 |
| motor_enable | 1 bit | 생산 장치 동작 허용 |
| count_update_en | 1 bit | 생산 수량 갱신 허용 |
| config_en | 1 bit | 설정값 갱신 허용 |
| done_pulse | 1 bit | DONE 상태 진입 이벤트 |
| error_pulse | 1 bit | ERROR 상태 진입 이벤트 |

### 06.3. TEST_TOP Internal Signals

| Signal Name | Width | Description |
|---|---:|---|
| target_count | 4 bit | 목표 생산 수량 |
| current_count | 4 bit | 현재 생산 수량 |
| next_count | 5 bit | 다음 생산 수량 계산값 |
| done_event_latch | 1 bit | 생산 완료 이벤트 이력 |
| error_event_latch | 1 bit | 오류 발생 이벤트 이력 |

내부 신호 명칭 및 기능은 기존 설계 논의를 기준으로
정리하였으며, 최종 등록 전 최신 RTL과 대조가 필요하다.

---

## 07. FSM State Definition

### 07.1. State Encoding

| State | Binary Code | Decimal | Description |
|---|---|---:|---|
| IDLE | 000 | 0 | 초기 대기 및 설정 상태 |
| RUN | 001 | 1 | 정상 생산 상태 |
| STOP | 010 | 2 | 생산 일시 정지 상태 |
| DONE | 011 | 3 | 목표 생산 수량 도달 상태 |
| ERROR | 100 | 4 | 시스템 오류 상태 |

### 07.2. IDLE State

IDLE 상태는 시스템의 초기 대기 상태이다.

주요 동작은 다음과 같다.

- Motor Enable 비활성화
- 생산 수량 증가 차단
- 목표 생산 수량 설정 허용
- 유효한 START 명령 대기
- 목표 수량 0인 경우 생산 시작 차단
- ERROR 명령 발생 시 ERROR 상태 전환

### 07.3. RUN State

RUN 상태는 정상 생산이 진행되는 상태이다.

주요 동작은 다음과 같다.

- Motor Enable 활성화
- PRODUCT 명령 처리
- 생산 수량 증가 허용
- 목표 생산 수량 변경 제한
- 목표 수량 도달 시 DONE 상태 전환
- STOP 명령 발생 시 STOP 상태 전환
- ERROR 명령 발생 시 ERROR 상태 전환

### 07.4. STOP State

STOP 상태는 생산이 일시 정지된 상태이다.

주요 동작은 다음과 같다.

- Motor Enable 비활성화
- 현재 생산 수량 유지
- 목표 생산 수량 유지
- PRODUCT 명령 처리 차단
- 유효한 START 명령 발생 시 RUN 상태 복귀
- ERROR 명령 발생 시 ERROR 상태 전환

### 07.5. DONE State

DONE 상태는 목표 생산 수량에 도달한 상태이다.

주요 동작은 다음과 같다.

- Motor Enable 비활성화
- 추가 생산 수량 증가 차단
- 현재 생산 수량 유지
- 목표 생산 수량 유지
- DONE 상태 진입 시 done_pulse 발생
- Logical RESET 또는 Main RESET으로 초기화
- ERROR 명령 발생 시 ERROR 상태 전환

### 07.6. ERROR State

ERROR 상태는 시스템 오류가 발생한 상태이다.

주요 동작은 다음과 같다.

- Motor Enable 비활성화
- 생산 수량 증가 차단
- 목표 생산 수량 변경 제한
- START 명령 처리 차단
- STOP 명령 처리 제한
- ERROR 상태 진입 시 error_pulse 발생
- 반복 ERROR 입력에 따른 중복 진입 이벤트 방지
- Logical RESET 또는 Main RESET으로 IDLE 복귀

---

## 08. FSM State Transition Diagram

```mermaid
stateDiagram-v2
    [*] --> IDLE : Main RESET

    IDLE --> RUN : START and Valid Target
    IDLE --> ERROR : ERROR

    RUN --> RUN : PRODUCT and Not Reached
    RUN --> STOP : STOP
    RUN --> DONE : Target Reached
    RUN --> ERROR : ERROR

    STOP --> RUN : START and Valid Target
    STOP --> STOP : PRODUCT Ignored
    STOP --> ERROR : ERROR

    DONE --> DONE : START or PRODUCT Ignored
    DONE --> ERROR : ERROR

    ERROR --> ERROR : START or PRODUCT Ignored

    RUN --> IDLE : RESET
    STOP --> IDLE : RESET
    DONE --> IDLE : RESET
    ERROR --> IDLE : RESET
    IDLE --> IDLE : RESET
```

### 08.1. State Transition Condition

| Current State | Input Condition | Next State |
|---|---|---|
| IDLE | START and Valid Target and Not Reached | RUN |
| IDLE | ERROR | ERROR |
| IDLE | STOP | IDLE |
| RUN | STOP | STOP |
| RUN | Target Reached | DONE |
| RUN | PRODUCT and Next Reached | DONE |
| RUN | ERROR | ERROR |
| STOP | START and Valid Target and Not Reached | RUN |
| STOP | PRODUCT | STOP |
| STOP | ERROR | ERROR |
| DONE | PRODUCT | DONE |
| DONE | START | DONE |
| DONE | ERROR | ERROR |
| ERROR | START | ERROR |
| ERROR | PRODUCT | ERROR |
| ALL | Logical RESET | IDLE |
| ALL | Main RESET | IDLE |

동시 명령이 발생하는 경우에는 명령 우선순위 조건을
함께 적용한다.

---

## 09. Command Priority

### 09.1. Global Priority

FACT_FSM의 전역 명령 우선순위는 다음과 같다.

    Priority 1 : Logical RESET
    Priority 2 : ERROR

RESET 명령은 ERROR 명령보다 우선한다.

### 09.2. State Dependent Priority

RESET 및 ERROR 조건이 활성화되지 않은 경우
현재 FSM 상태에 따라 다음 명령을 처리한다.

- STOP
- START
- PRODUCT
- Target Reached
- Next Reached

START와 PRODUCT는 모든 상태에서 공통으로 적용되는
단순 우선순위 관계가 아니다.

예를 들어 RUN 상태에서 START와 PRODUCT가 동시에
발생하면 정상 PRODUCT 처리가 가능하다.

IDLE 또는 STOP 상태에서 START와 PRODUCT가 동시에
발생하면 RUN 상태로 전환할 수 있으나 기존 상태가
RUN이 아니므로 해당 클럭의 생산 수량 증가는 차단된다.

### 09.3. Command Priority Diagram

```mermaid
flowchart TD
    A[Command Input] --> B{cmd_reset}
    B -->|Yes| C[IDLE and Reset]
    B -->|No| D{cmd_error}
    D -->|Yes| E[ERROR]
    D -->|No| F{cmd_stop}
    F -->|Yes| G[STOP or Hold State]
    F -->|No| H[Current State Evaluation]
    H --> I[START / PRODUCT / Target Condition]
    I --> J[Next State Decision]
    J --> K[Clock Update]
```

### 09.4. Count Update Condition

생산 수량 갱신 허용 조건은 다음과 같다.

```verilog
assign count_update_en =
       RESETN
    && (system_state == STATE_RUN)
    && cmd_product
    && target_valid
    && !target_reached
    && !cmd_reset
    && !cmd_error
    && !cmd_stop;
```

위 코드는 기존 설계에서 논의된 핵심 조건을 정리한
참조 코드이며 최신 RTL 파일의 재검사 결과는 아니다.

---

## 10. FPGA Pin Assignment

### 10.1. Clock and Reset

| Signal | FPGA Pin | Direction | Description |
|---|---|---|---|
| CLK | PIN_N2 | Input | 50 MHz Clock |
| RESETN | PIN_C5 | Input | Main RESET |

### 10.2. BUS Switch Assignment

| Physical Switch | Signal | FPGA Pin | Weight |
|---|---|---|---:|
| BUS SW1 | BUS_SW[0] | PIN_T6 | 1 |
| BUS SW2 | BUS_SW[1] | PIN_V1 | 2 |
| BUS SW3 | BUS_SW[2] | PIN_U7 | 4 |
| BUS SW4 | BUS_SW[3] | PIN_U6 | 8 |

### 10.3. Button Switch Assignment

| Physical Button | Signal | FPGA Pin | Function |
|---|---|---|---|
| BUTTON SW1 | BTN_START | PIN_V4 | START |
| BUTTON SW2 | BTN_STOP | PIN_V3 | STOP |
| BUTTON SW3 | BTN_PRODUCT | PIN_V2 | PRODUCT |
| BUTTON SW4 | BTN_ERROR | PIN_W4 | ERROR |
| BUTTON SW5 | BTN_RESET | PIN_W3 | Logical RESET |

### 10.4. LED Assignment

| Physical LED | Signal | FPGA Pin | Function |
|---|---|---|---|
| LED1 | LED[0] | PIN_AE11 | IDLE |
| LED2 | LED[1] | PIN_AE10 | RUN |
| LED3 | LED[2] | PIN_AF9 | STOP |
| LED4 | LED[3] | PIN_AF8 | DONE |
| LED5 | LED[4] | PIN_AF7 | ERROR |
| LED6 | LED[5] | PIN_AF6 | Motor Enable |
| LED7 | LED[6] | PIN_AF5 | Done Event Latch |
| LED8 | LED[7] | PIN_B3 | Error Event Latch |

### 10.5. Pin Assignment Summary

| Item | Count |
|---|---:|
| Clock Input | 1 |
| Reset Input | 1 |
| BUS Switch Input | 4 |
| Button Switch Input | 5 |
| LED Output | 8 |
| Total Input | 11 |
| Total Output | 8 |
| Total Pin Assignment | 19 |

### 10.6. QSF Reference

```tcl
set_global_assignment -name TOP_LEVEL_ENTITY FACT_FSM_TEST_TOP

# Clock and Reset
set_location_assignment PIN_N2 -to CLK
set_location_assignment PIN_C5 -to RESETN

# BUS Switch
set_location_assignment PIN_T6 -to BUS_SW[0]
set_location_assignment PIN_V1 -to BUS_SW[1]
set_location_assignment PIN_U7 -to BUS_SW[2]
set_location_assignment PIN_U6 -to BUS_SW[3]

# Button Switch
set_location_assignment PIN_V4 -to BTN_START
set_location_assignment PIN_V3 -to BTN_STOP
set_location_assignment PIN_V2 -to BTN_PRODUCT
set_location_assignment PIN_W4 -to BTN_ERROR
set_location_assignment PIN_W3 -to BTN_RESET

# LED
set_location_assignment PIN_AE11 -to LED[0]
set_location_assignment PIN_AE10 -to LED[1]
set_location_assignment PIN_AF9  -to LED[2]
set_location_assignment PIN_AF8  -to LED[3]
set_location_assignment PIN_AF7  -to LED[4]
set_location_assignment PIN_AF6  -to LED[5]
set_location_assignment PIN_AF5  -to LED[6]
set_location_assignment PIN_B3   -to LED[7]
```

본 Pin Assignment는 이전 FPGA 검증 과정에서 사용한
설정을 기준으로 작성하였다.

FPGA Device, I/O Standard 및 최신 QSF 파일의 실제
등록 상태는 별도로 확인한다.

---

## 11. BUS Switch Operation

BUS Switch는 4 bit 목표 생산 수량을 설정한다.

| SW4 | SW3 | SW2 | SW1 | Binary | Target Count |
|---:|---:|---:|---:|---|---:|
| 0 | 0 | 0 | 0 | 0000 | 0 |
| 0 | 0 | 0 | 1 | 0001 | 1 |
| 0 | 0 | 1 | 0 | 0010 | 2 |
| 0 | 0 | 1 | 1 | 0011 | 3 |
| 0 | 1 | 0 | 0 | 0100 | 4 |
| 0 | 1 | 0 | 1 | 0101 | 5 |
| 0 | 1 | 1 | 0 | 0110 | 6 |
| 0 | 1 | 1 | 1 | 0111 | 7 |
| 1 | 0 | 0 | 0 | 1000 | 8 |
| 1 | 0 | 0 | 1 | 1001 | 9 |
| 1 | 0 | 1 | 0 | 1010 | 10 |
| 1 | 0 | 1 | 1 | 1011 | 11 |
| 1 | 1 | 0 | 0 | 1100 | 12 |
| 1 | 1 | 0 | 1 | 1101 | 13 |
| 1 | 1 | 1 | 0 | 1110 | 14 |
| 1 | 1 | 1 | 1 | 1111 | 15 |

### 11.1. Target Configuration Policy

| FSM State | config_en | Target Update |
|---|---:|---|
| IDLE | 1 | Enable |
| RUN | 0 | Disable |
| STOP | 0 | Disable |
| DONE | 0 | Disable |
| ERROR | 0 | Disable |
| Main RESET | 0 | Disable |

IDLE 상태에서만 목표 생산 수량 변경을 허용한다.

RUN, STOP, DONE 및 ERROR 상태에서는 외부 BUS Switch
설정값이 변경되더라도 내부 목표 생산 수량을 유지한다.

---

## 12. LED Display Specification

### 12.1. LED Function

| LED | Function | ON Condition |
|---|---|---|
| LED1 | IDLE | FSM State = IDLE |
| LED2 | RUN | FSM State = RUN |
| LED3 | STOP | FSM State = STOP |
| LED4 | DONE | FSM State = DONE |
| LED5 | ERROR | FSM State = ERROR |
| LED6 | Motor Enable | motor_enable = 1 |
| LED7 | Done Event Latch | 생산 완료 이력 존재 |
| LED8 | Error Event Latch | 오류 발생 이력 존재 |

### 12.2. Representative LED Pattern

| State | ON LED | LED[7:0] | HEX |
|---|---|---|---|
| Main RESET | None | 00000000 | 0x00 |
| IDLE | LED1 | 00000001 | 0x01 |
| RUN | LED2, LED6 | 00100010 | 0x22 |
| STOP | LED3 | 00000100 | 0x04 |
| DONE | LED4, LED7 | 01001000 | 0x48 |
| ERROR | LED5, LED8 | 10010000 | 0x90 |
| DONE to ERROR | LED5, LED7, LED8 | 11010000 | 0xD0 |

### 12.3. LED Status Table

| State | LED1 | LED2 | LED3 | LED4 | LED5 | LED6 | LED7 | LED8 |
|---|---|---|---|---|---|---|---|---|
| RESET | OFF | OFF | OFF | OFF | OFF | OFF | OFF | OFF |
| IDLE | ON | OFF | OFF | OFF | OFF | OFF | OFF | OFF |
| RUN | OFF | ON | OFF | OFF | OFF | ON | OFF | OFF |
| STOP | OFF | OFF | ON | OFF | OFF | OFF | OFF | OFF |
| DONE | OFF | OFF | OFF | ON | OFF | OFF | ON | OFF |
| ERROR | OFF | OFF | OFF | OFF | ON | OFF | OFF | ON |
| DONE to ERROR | OFF | OFF | OFF | OFF | ON | OFF | ON | ON |

위 표는 각 상태의 대표적인 정상 LED 표시를 나타낸다.

LED7 및 LED8은 현재 FSM 상태만을 표시하는 것이 아니라
이전에 발생한 이벤트 이력을 저장하여 표시한다.

따라서 DONE 상태에서 ERROR 상태로 전환하면 기존
LED7이 유지되면서 LED5 및 LED8이 활성화될 수 있다.

LED6은 Motor Enable 제어 신호의 표시이며,
실제 Step Motor 구동 여부를 직접 증명하지 않는다.

---

## 13. Virtual Verification Plan

### 13.1. Verification Scenario

| CASE | Verification Scenario | Test Items |
|---|---|---:|
| CASE 01 | Normal Production | 10 |
| CASE 02 | Production Stop | 13 |
| CASE 03 | Production Resume | 13 |
| CASE 04 | Target Configuration Protection | 18 |
| CASE 05 | Error During Production | 20 |
| CASE 06 | Error Recovery | 19 |
| CASE 07 | Zero Target Count | 22 |
| CASE 08 | Maximum Target Count | 33 |
| CASE 09 | Additional Product Protection | 31 |
| CASE 10 | Error After Production Done | 32 |
| CASE 11 | Main RESET During Production | 35 |
| CASE 12 | Long Button Press | 70 |
| CASE 13 | Simultaneous Command Priority | 50 |
| Total | 13 Verification Scenarios | 366 |

### 13.2. Test ID Classification

| CASE | Basic Test ID | Basic | Additional | Total |
|---|---|---:|---:|---:|
| CASE 01 | VT-001 ~ VT-009 | 9 | 1 | 10 |
| CASE 02 | VT-010 ~ VT-019 | 10 | 3 | 13 |
| CASE 03 | VT-020 ~ VT-026 | 7 | 6 | 13 |
| CASE 04 | VT-027 ~ VT-038 | 12 | 6 | 18 |
| CASE 05 | VT-039 ~ VT-052 | 14 | 6 | 20 |
| CASE 06 | VT-053 ~ VT-063 | 11 | 8 | 19 |
| CASE 07 | VT-064 ~ VT-077 | 14 | 8 | 22 |
| CASE 08 | VT-078 ~ VT-100 | 23 | 10 | 33 |
| CASE 09 | VT-101 ~ VT-121 | 21 | 10 | 31 |
| CASE 10 | VT-122 ~ VT-141 | 20 | 12 | 32 |
| CASE 11 | VT-142 ~ VT-164 | 23 | 12 | 35 |
| CASE 12 | VT-165 ~ VT-219 | 55 | 15 | 70 |
| CASE 13 | VT-220 ~ VT-249 | 30 | 20 | 50 |
| Total | VT-001 ~ VT-249 | 249 | 117 | 366 |

CASE 01의 세부 추가 항목 명칭은 기존 제출 기록의
항목 수를 기준으로 분류하였다.

본 시험 번호 체계는 프로젝트 진행 과정에서 구성한
가상 검증 계획이며 공식 요구사항 추적표와의 전체
대조는 아직 완료되지 않았다.

---

## 14. CASE 01 - Normal Production Verification

### 14.1. Objective

정상적인 생산 시작, 생산 수량 증가 및 목표 수량 도달에
따른 DONE 상태 전환을 검증한다.

### 14.2. Initial Condition

| Item | Value |
|---|---|
| Initial State | IDLE |
| Target Count | 3 |
| Current Count | 0 |
| BUS_SW | 0011 |
| BUS Switch | SW1, SW2 ON |

### 14.3. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-001 | Main RESET | All LED OFF | PASS |
| VT-002 | RESET Release | IDLE | PASS |
| VT-003 | Target Setting | Target = 3 | PASS |
| VT-004 | START | RUN, Count = 0 | PASS |
| VT-005 | PRODUCT 1 | RUN, Count = 1 | PASS |
| VT-006 | PRODUCT 2 | RUN, Count = 2 | PASS |
| VT-007 | PRODUCT 3 | DONE, Count = 3 | PASS |
| VT-008 | Wait | DONE Maintain | PASS |
| VT-009 | Logical RESET | IDLE, Count = 0 | PASS |

### 14.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 10 |
| PASS | 10 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 15. CASE 02 - Production Stop Verification

### 15.1. Objective

생산 진행 중 STOP 명령이 입력되었을 때 생산을
정지하고 현재 생산 수량을 유지하는지 검증한다.

### 15.2. Initial Condition

| Item | Value |
|---|---|
| Target Count | 5 |
| BUS_SW | 0101 |
| BUS Switch | SW1, SW3 ON |
| Stop Count | 2 |

### 15.3. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-010 | Main RESET | All LED OFF | PASS |
| VT-011 | RESET Release | IDLE | PASS |
| VT-012 | Target Setting | Target = 5 | PASS |
| VT-013 | START | RUN | PASS |
| VT-014 | PRODUCT 1 | Count = 1 | PASS |
| VT-015 | PRODUCT 2 | Count = 2 | PASS |
| VT-016 | STOP | STOP, Count = 2 | PASS |
| VT-017 | Wait | STOP Maintain | PASS |
| VT-018 | PRODUCT | Count = 2 Maintain | PASS |
| VT-019 | PRODUCT | Count = 2 Maintain | PASS |

### 15.4. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Motor Enable | 0 | PASS |
| Target Count | 5 Maintain | PASS |
| Done / Error Event | Clear | PASS |

### 15.5. Verification Summary

| Item | Result |
|---|---|
| Total Items | 13 |
| PASS | 13 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 16. CASE 03 - Production Resume Verification

### 16.1. Objective

STOP 상태에서 START 명령을 입력하였을 때 기존 생산
수량을 유지하면서 정상 생산을 재개하는지 검증한다.

### 16.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-020 | Initial Condition | STOP, Count = 2 | PASS |
| VT-021 | START | RUN, Count = 2 | PASS |
| VT-022 | Wait | RUN Maintain | PASS |
| VT-023 | PRODUCT | Count = 3 | PASS |
| VT-024 | PRODUCT | Count = 4 | PASS |
| VT-025 | PRODUCT | DONE, Count = 5 | PASS |
| VT-026 | Wait | DONE Maintain | PASS |

### 16.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Previous Count | Maintain | PASS |
| Motor Enable at RUN | 1 | PASS |
| Motor Enable at DONE | 0 | PASS |
| Target Count | 5 Maintain | PASS |
| Done Event Latch | 1 | PASS |
| Error Event Latch | 0 | PASS |

### 16.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 13 |
| PASS | 13 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 17. CASE 04 - Target Configuration Protection

### 17.1. Objective

생산 진행 중 BUS Switch 설정값이 변경되더라도
내부 목표 생산 수량이 변경되지 않는지 검증한다.

### 17.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-027 | Main RESET | All LED OFF | PASS |
| VT-028 | RESET Release | IDLE | PASS |
| VT-029 | BUS = 3 | Target = 3 | PASS |
| VT-030 | START | RUN | PASS |
| VT-031 | PRODUCT | Count = 1 | PASS |
| VT-032 | BUS = 7 | Target = 3 Maintain | PASS |
| VT-033 | BUS = 15 | Target = 3 Maintain | PASS |
| VT-034 | Wait | Target = 3 Maintain | PASS |
| VT-035 | PRODUCT | Count = 2 | PASS |
| VT-036 | PRODUCT | DONE, Count = 3 | PASS |
| VT-037 | Wait | DONE Maintain | PASS |
| VT-038 | Logical RESET | IDLE, Target = 15 after settling | PASS |

### 17.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| IDLE Configuration | Enable | PASS |
| RUN Configuration | Disable | PASS |
| External BUS Change | Internal Target Maintain | PASS |
| Production Completion | Count = 3 | PASS |
| Motor Enable at DONE | 0 | PASS |
| Logical RESET | New Target and Clear Events | PASS |

### 17.4. Verification Summary

| Item | Virtual | FPGA Reported |
|---|---:|---:|
| Total Items | 18 | 18 |
| PASS | 18 | 18 |
| FAIL | 0 | 0 |
| Pass Rate | 100% | 100% |
| Final Result | REPORTED PASS | REPORTED PASS |

CASE 04는 가상 검증과 실제 FPGA 검증 결과가 각각
제출된 항목이다.

FPGA LED 표시를 통한 기능 검증 결과와 내부 Register
및 제어 신호의 직접 측정 결과는 구분한다.

---

## 18. CASE 05 - Error During Production

### 18.1. Objective

생산 진행 중 ERROR 명령 발생 시 생산을 중지하고
현재 생산 수량 및 오류 발생 이력을 유지하는지 검증한다.

### 18.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-039 | Main RESET | All LED OFF | PASS |
| VT-040 | RESET Release | IDLE | PASS |
| VT-041 | Target Setting | Target = 5 | PASS |
| VT-042 | START | RUN | PASS |
| VT-043 | PRODUCT | Count = 1 | PASS |
| VT-044 | PRODUCT | Count = 2 | PASS |
| VT-045 | ERROR | ERROR, Count = 2 | PASS |
| VT-046 | Wait | ERROR Maintain | PASS |
| VT-047 | PRODUCT | Count = 2 Maintain | PASS |
| VT-048 | PRODUCT | Count = 2 Maintain | PASS |
| VT-049 | START | ERROR Maintain | PASS |
| VT-050 | STOP | ERROR Maintain | PASS |
| VT-051 | ERROR | ERROR Maintain | PASS |
| VT-052 | Wait | ERROR Maintain | PASS |

### 18.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Motor Enable | 0 | PASS |
| Current Count | 2 Maintain | PASS |
| Target Count | 5 Maintain | PASS |
| Error Event Latch | 1 | PASS |
| Done Event Latch | 0 | PASS |
| Config Enable | 0 | PASS |

### 18.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 20 |
| PASS | 20 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 19. CASE 06 - Error Recovery Verification

### 19.1. Objective

ERROR 상태에서 Logical RESET을 입력한 이후
정상 생산이 가능한 상태로 복구되는지 검증한다.

### 19.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-053 | Initial ERROR | Count = 2, Target = 5 | PASS |
| VT-054 | Logical RESET | IDLE, Count = 0 | PASS |
| VT-055 | Wait | IDLE, Target = 5 | PASS |
| VT-056 | BUS SW1 OFF | Target = 4 | PASS |
| VT-057 | BUS SW3 OFF | Target = 0 | PASS |
| VT-058 | BUS SW2 ON | Target = 2 | PASS |
| VT-059 | START | RUN | PASS |
| VT-060 | Wait | Count = 0 | PASS |
| VT-061 | PRODUCT | Count = 1 | PASS |
| VT-062 | PRODUCT | DONE, Count = 2 | PASS |
| VT-063 | Wait | DONE Maintain | PASS |

### 19.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Previous Count Reset | 0 | PASS |
| Error Event Clear | 0 | PASS |
| Config Enable at IDLE | 1 | PASS |
| Motor Enable at RUN | 1 | PASS |
| New Target Completion | Count = 2 | PASS |
| Motor Enable at DONE | 0 | PASS |
| Done Event Latch | 1 | PASS |
| Error Event Latch | 0 | PASS |

### 19.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 19 |
| PASS | 19 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 20. CASE 07 - Zero Target Count Verification

### 20.1. Objective

목표 생산 수량이 0인 경우 생산 시작 및 생산 수량
증가가 차단되는지 검증한다.

### 20.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-064 | Main RESET | All LED OFF | PASS |
| VT-065 | RESET Release | IDLE, Target = 0 | PASS |
| VT-066 | Wait | IDLE Maintain | PASS |
| VT-067 | START | IDLE Maintain | PASS |
| VT-068 | START | IDLE Maintain | PASS |
| VT-069 | PRODUCT | Count = 0 | PASS |
| VT-070 | PRODUCT | Count = 0 | PASS |
| VT-071 | STOP | IDLE Maintain | PASS |
| VT-072 | Logical RESET | IDLE | PASS |
| VT-073 | Wait | LED1 ON | PASS |
| VT-074 | BUS SW1 ON | Target = 1 | PASS |
| VT-075 | START | RUN | PASS |
| VT-076 | PRODUCT | DONE, Count = 1 | PASS |
| VT-077 | Wait | DONE Maintain | PASS |

### 20.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Zero Target Valid | 0 | PASS |
| Zero Target Reached | 0 | PASS |
| Motor Enable at Zero Target | 0 | PASS |
| Current Count at Zero Target | 0 | PASS |
| Done LED at Zero Target | OFF | PASS |
| Error LED at Zero Target | OFF | PASS |
| Config Enable at IDLE | 1 | PASS |
| Minimum Valid Target | 1, DONE | PASS |

### 20.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 22 |
| PASS | 22 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 21. CASE 08 - Maximum Target Count Verification

### 21.1. Objective

4 bit 최대 생산 수량인 15개까지 정상 생산이
가능한지 검증한다.

### 21.2. Initial Condition

| Item | Value |
|---|---|
| Target Count | 15 |
| BUS_SW | 1111 |
| BUS Switch | SW1 ~ SW4 ON |
| Current Count | 0 |

### 21.3. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-078 | Main RESET | All LED OFF | PASS |
| VT-079 | RESET Release | IDLE | PASS |
| VT-080 | BUS SW1 ON | Target = 1 | PASS |
| VT-081 | BUS SW2 ON | Target = 3 | PASS |
| VT-082 | BUS SW3 ON | Target = 7 | PASS |
| VT-083 | BUS SW4 ON | Target = 15 | PASS |
| VT-084 | START | RUN, Count = 0 | PASS |
| VT-085 | PRODUCT 1 | RUN, Count = 1 | PASS |
| VT-086 | PRODUCT 2 | RUN, Count = 2 | PASS |
| VT-087 | PRODUCT 3 | RUN, Count = 3 | PASS |
| VT-088 | PRODUCT 4 | RUN, Count = 4 | PASS |
| VT-089 | PRODUCT 5 | RUN, Count = 5 | PASS |
| VT-090 | PRODUCT 6 | RUN, Count = 6 | PASS |
| VT-091 | PRODUCT 7 | RUN, Count = 7 | PASS |
| VT-092 | PRODUCT 8 | RUN, Count = 8 | PASS |
| VT-093 | PRODUCT 9 | RUN, Count = 9 | PASS |
| VT-094 | PRODUCT 10 | RUN, Count = 10 | PASS |
| VT-095 | PRODUCT 11 | RUN, Count = 11 | PASS |
| VT-096 | PRODUCT 12 | RUN, Count = 12 | PASS |
| VT-097 | PRODUCT 13 | RUN, Count = 13 | PASS |
| VT-098 | PRODUCT 14 | RUN, Count = 14 | PASS |
| VT-099 | PRODUCT 15 | DONE, Count = 15 | PASS |
| VT-100 | Wait | DONE, Count = 15 | PASS |

### 21.4. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Maximum Target | 1111 | PASS |
| Target Valid | 1 | PASS |
| Sequential Count | 0 to 15 | PASS |
| MSB Transition | 0111 to 1000 | PASS |
| Count 14 State | RUN | PASS |
| Count 15 State | DONE | PASS |
| Wrap-around at Completion | Prevented | PASS |
| Motor Enable at DONE | 0 | PASS |
| Done Event Latch | 1 | PASS |
| Error Event Latch | 0 | PASS |

### 21.5. Verification Summary

| Item | Result |
|---|---|
| Total Items | 33 |
| PASS | 33 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 22. CASE 09 - Additional Product Protection

### 22.1. Objective

DONE 상태에서 추가 PRODUCT 명령 및 START 명령이
입력되어도 생산 수량이 증가하지 않는지 검증한다.

### 22.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-101 | Initial DONE | Count = 15 | PASS |
| VT-102 | Additional PRODUCT 1 | Count = 15 | PASS |
| VT-103 | Additional PRODUCT 2 | Count = 15 | PASS |
| VT-104 | Additional PRODUCT 3 | Count = 15 | PASS |
| VT-105 | Additional PRODUCT 4 | Count = 15 | PASS |
| VT-106 | Additional PRODUCT 5 | Count = 15 | PASS |
| VT-107 | START | DONE Maintain | PASS |
| VT-108 | START | DONE Maintain | PASS |
| VT-109 | STOP | DONE Maintain | PASS |
| VT-110 | BUS SW1 OFF | Target = 15 | PASS |
| VT-111 | BUS SW2 OFF | Target = 15 | PASS |
| VT-112 | BUS SW3 OFF | Target = 15 | PASS |
| VT-113 | BUS SW4 OFF | Target = 15 | PASS |
| VT-114 | PRODUCT at BUS 0 | Count = 15 | PASS |
| VT-115 | START at BUS 0 | DONE Maintain | PASS |
| VT-116 | Wait | DONE Maintain | PASS |
| VT-117 | BUS SW1 ON | Target = 15 | PASS |
| VT-118 | BUS SW2 ON | Target = 15 | PASS |
| VT-119 | BUS SW3 ON | Target = 15 | PASS |
| VT-120 | BUS SW4 ON | Target = 15 | PASS |
| VT-121 | Final Wait | DONE Maintain | PASS |

### 22.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Maximum Count | 15 | PASS |
| Wrap-around Prevention | Count Maintain | PASS |
| Additional PRODUCT | 6 Events Blocked | PASS |
| START Protection | Blocked | PASS |
| DONE State | Maintain | PASS |
| Target Count | 15 Maintain | PASS |
| Motor Enable | 0 | PASS |
| Done Event Latch | 1 | PASS |
| Error Event Latch | 0 | PASS |
| Target Valid / Reached | 1 / 1 | PASS |

### 22.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 31 |
| PASS | 31 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | REPORTED PASS |

---

## 23. CASE 10 - Error After Production Done

### 23.1. Objective

생산 완료 이후 ERROR가 발생하는 경우 기존 생산 완료
이력을 유지하면서 새로운 오류 발생 이력을 저장하는지
검증한다.

### 23.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-122 | Initial DONE | LED4, LED7 ON | PASS |
| VT-123 | ERROR | LED5, LED7, LED8 ON | PASS |
| VT-124 | Wait | ERROR Maintain | PASS |
| VT-125 | PRODUCT | Count = 15 | PASS |
| VT-126 | PRODUCT | Count = 15 | PASS |
| VT-127 | START | ERROR Maintain | PASS |
| VT-128 | STOP | ERROR Maintain | PASS |
| VT-129 | Repeated ERROR | No New Entry Event | PASS |
| VT-130 | Wait | ERROR Maintain | PASS |
| VT-131 | BUS SW1 OFF | Target = 15 | PASS |
| VT-132 | BUS SW2 OFF | Target = 15 | PASS |
| VT-133 | BUS SW3 OFF | Target = 15 | PASS |
| VT-134 | BUS SW4 OFF | Target = 15 | PASS |
| VT-135 | PRODUCT at BUS 0 | Count = 15 | PASS |
| VT-136 | START at BUS 0 | ERROR Maintain | PASS |
| VT-137 | BUS SW1 ON | Target = 15 | PASS |
| VT-138 | BUS SW2 ON | Target = 15 | PASS |
| VT-139 | BUS SW3 ON | Target = 15 | PASS |
| VT-140 | BUS SW4 ON | Target = 15 | PASS |
| VT-141 | Final Wait | ERROR Maintain | PASS |

### 23.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| DONE to ERROR | State Transition | PASS |
| DONE State LED | OFF | PASS |
| ERROR State LED | ON | PASS |
| Previous Done Event | Maintain | PASS |
| New Error Event | Store | PASS |
| Dual Event Latch | Both 1 | PASS |
| Current Count | 15 Maintain | PASS |
| Target Count | 15 Maintain | PASS |
| Motor Enable | 0 | PASS |
| Config Enable | 0 | PASS |
| Repeated Error Pulse | Prevented | PASS |
| Target Valid / Reached | 1 / 1 | PASS |

### 23.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 32 |
| PASS | 32 |
| FAIL | 0 |
| Pass Rate | 100% |
| Virtual Transcript | Not Available |
| Final Result | REPORTED PASS |

---

## 24. CASE 11 - Main RESET During Production

### 24.1. Objective

생산 진행 중 Main RESET이 입력되었을 때 시스템이
정상적으로 초기화되고 RESET 해제 이후 자동으로
생산을 재시작하지 않는지 검증한다.

### 24.2. Main Verification Result

| Test ID | Test Operation | Expected Result | Reported Result |
|---|---|---|---|
| VT-142 | Initial ERROR | Previous Event History | PASS |
| VT-143 | First Main RESET | All LED OFF | PASS |
| VT-144 | RESET Hold | Reset Maintain | PASS |
| VT-145 | RESET Release | IDLE | PASS |
| VT-146 | BUS SW2 OFF | Target = 13 | PASS |
| VT-147 | BUS SW4 OFF | Target = 5 | PASS |
| VT-148 | START | RUN | PASS |
| VT-149 | PRODUCT 1 | Count = 1 | PASS |
| VT-150 | PRODUCT 2 | Count = 2 | PASS |
| VT-151 | Wait | RUN, Count = 2 | PASS |
| VT-152 | Main RESET During RUN | All LED OFF | PASS |
| VT-153 | RESET Hold | Count = 0 | PASS |
| VT-154 | Additional Wait | Reset Maintain | PASS |
| VT-155 | RESET Release | IDLE, Target = 5 after settling | PASS |
| VT-156 | Wait | No Automatic Restart | PASS |
| VT-157 | PRODUCT at IDLE | Count = 0 | PASS |
| VT-158 | START | RUN | PASS |
| VT-159 | PRODUCT 1 | Count = 1 | PASS |
| VT-160 | PRODUCT 2 | Count = 2 | PASS |
| VT-161 | PRODUCT 3 | Count = 3 | PASS |
| VT-162 | PRODUCT 4 | Count = 4 | PASS |
| VT-163 | PRODUCT 5 | DONE, Count = 5 | PASS |
| VT-164 | Final Wait | DONE Maintain | PASS |

### 24.3. Additional Verification

| Item | Expected Result | Reported Result |
|---|---|---|
| Previous Done Event Reset | Clear | PASS |
| Previous Error Event Reset | Clear | PASS |
| RUN State Reset | IDLE | PASS |
| Current Count Reset | 0 | PASS |
| Target Count During RESET | 0 | PASS |
| External BUS Setting | Maintain | PASS |
| Motor Enable During RESET | 0 | PASS |
| LED During RESET | All OFF | PASS |
| Target Reload After RESET | 5 | PASS |
| Automatic Restart | Prevented | PASS |
| PRODUCT at IDLE | Blocked | PASS |
| Production After RESET | DONE | PASS |

### 24.4. Verification Summary

| Item | Result |
|---|---|
| Total Items | 35 |
| PASS | 35 |
| FAIL | 0 |
| Pass Rate | 100% |
| Virtual Transcript | Not Available |
| Final Result | REPORTED PASS |

---

## 25. CASE 12 - Long Button Press Verification

### 25.1. Objective

Button Debounce 및 One-shot Pulse 기능을 검증하고
버튼을 장시간 누르는 경우 중복 명령 발생 및 생산
수량의 비정상 증가가 방지되는지 확인한다.

### 25.2. Basic Verification Result

| Test ID | Test Operation | Reported Result |
|---|---|---|
| VT-165 | Main RESET Assert | PASS |
| VT-166 | Main RESET Release | PASS |
| VT-167 | BUS SW1 ON | PASS |
| VT-168 | BUS SW3 ON | PASS |
| VT-169 | Short START Press | PASS |
| VT-170 | START Hold 5 ms | PASS |
| VT-171 | START Release | PASS |
| VT-172 | Wait 100 ms | PASS |
| VT-173 | START Press | PASS |
| VT-174 | START Hold 10 ms | PASS |
| VT-175 | START Additional Hold 10 ms | PASS |
| VT-176 | START Additional Hold 3 sec | PASS |
| VT-177 | START Release | PASS |
| VT-178 | Release Stabilization | PASS |
| VT-179 | First PRODUCT Press | PASS |
| VT-180 | PRODUCT Hold 3 sec | PASS |
| VT-181 | PRODUCT Additional Hold 3 sec | PASS |
| VT-182 | PRODUCT Release | PASS |
| VT-183 | Release Stabilization | PASS |
| VT-184 | Second PRODUCT Press | PASS |
| VT-185 | Second PRODUCT Hold 3 sec | PASS |
| VT-186 | Second PRODUCT Release | PASS |
| VT-187 | Release Stabilization | PASS |
| VT-188 | STOP Press | PASS |
| VT-189 | STOP Hold 3 sec | PASS |
| VT-190 | STOP Release | PASS |
| VT-191 | Release Stabilization | PASS |
| VT-192 | START Re-input | PASS |
| VT-193 | START Hold and Resume | PASS |
| VT-194 | START Release | PASS |
| VT-195 | Release Stabilization | PASS |
| VT-196 | Third PRODUCT Press | PASS |
| VT-197 | Third PRODUCT Hold 3 sec | PASS |
| VT-198 | Third PRODUCT Release | PASS |
| VT-199 | Release Stabilization | PASS |
| VT-200 | Fourth PRODUCT Press | PASS |
| VT-201 | Fourth PRODUCT Hold 3 sec | PASS |
| VT-202 | Fourth PRODUCT Release | PASS |
| VT-203 | Release Stabilization | PASS |
| VT-204 | Fifth PRODUCT Press | PASS |
| VT-205 | Fifth PRODUCT Hold 3 sec | PASS |
| VT-206 | Fifth PRODUCT Release | PASS |
| VT-207 | Release Stabilization | PASS |
| VT-208 | Additional PRODUCT at DONE | PASS |
| VT-209 | Additional PRODUCT Hold 3 sec | PASS |
| VT-210 | Additional PRODUCT Release | PASS |
| VT-211 | Release Stabilization | PASS |
| VT-212 | ERROR Press | PASS |
| VT-213 | ERROR Hold 3 sec | PASS |
| VT-214 | ERROR Release | PASS |
| VT-215 | Release Stabilization | PASS |
| VT-216 | Logical RESET Press | PASS |
| VT-217 | Logical RESET Hold 3 sec | PASS |
| VT-218 | Logical RESET Release | PASS |
| VT-219 | Final Wait | PASS |

### 25.3. Additional Verification

| No. | Verification Item | Reported Result |
|---:|---|---|
| 01 | Short Input Rejection | PASS |
| 02 | Debounce Threshold | PASS |
| 03 | START One-shot | PASS |
| 04 | START Release Protection | PASS |
| 05 | First PRODUCT Processing | PASS |
| 06 | Long PRODUCT Duplicate Prevention | PASS |
| 07 | PRODUCT Release Count Maintain | PASS |
| 08 | PRODUCT Re-input | PASS |
| 09 | STOP One-shot | PASS |
| 10 | START Resume and Count Maintain | PASS |
| 11 | Normal Production Completion | PASS |
| 12 | Additional PRODUCT at DONE | PASS |
| 13 | ERROR One-shot | PASS |
| 14 | Logical RESET One-shot | PASS |
| 15 | Total Command Pulse Count | PASS |

### 25.4. Expected Command Pulse Count

| Command | Expected Pulse Count |
|---|---:|
| START | 2 |
| STOP | 1 |
| PRODUCT | 6 |
| ERROR | 1 |
| Logical RESET | 1 |
| Total | 11 |

### 25.5. Expected Product Processing

| Item | Expected Count |
|---|---:|
| PRODUCT Command Pulse | 6 |
| Accepted Product Event | 5 |
| Blocked Product Event at DONE | 1 |

위 펄스 횟수는 시험 시나리오에 따른 예상값이다.

실제 20 ms Debounce 임계시간과 20 ns One-shot Pulse는
ModelSim Waveform 또는 FPGA 내부 신호 측정을 통해
별도로 확인해야 한다.

### 25.6. Verification Summary

| Item | Result |
|---|---|
| Basic Test Items | 55 |
| Additional Test Items | 15 |
| Total Items | 70 |
| PASS | 70 |
| FAIL | 0 |
| Pass Rate | 100% |
| Virtual Transcript | Not Available |
| Final Result | REPORTED PASS |

---

## 26. CASE 13 - Simultaneous Command Priority

### 26.1. Objective

복수의 명령이 동일한 클럭에서 동시에 발생하는 경우
FACT_FSM의 명령 우선순위 및 생산 수량 증가 제어가
설계 조건에 따라 동작하는지 검증한다.

### 26.2. Basic Verification Result

각 시험은 독립적인 초기 상태에서 수행하도록 구성하였다.

| Test ID | Initial State | Current / Target | Simultaneous Command | Expected State | Expected Count | Reported Result |
|---|---|---|---|---|---:|---|
| VT-220 | IDLE | 0 / 5 | START + STOP | IDLE | 0 | PASS |
| VT-221 | IDLE | 0 / 5 | START + PRODUCT | RUN | 0 | PASS |
| VT-222 | IDLE | 0 / 5 | START + ERROR | ERROR | 0 | PASS |
| VT-223 | RUN | 2 / 5 | STOP + PRODUCT | STOP | 2 | PASS |
| VT-224 | RUN | 2 / 5 | ERROR + PRODUCT | ERROR | 2 | PASS |
| VT-225 | RUN | 2 / 5 | ERROR + STOP | ERROR | 2 | PASS |
| VT-226 | RUN | 2 / 5 | RESET + ERROR | IDLE | 0 | PASS |
| VT-227 | RUN | 2 / 5 | RESET + STOP | IDLE | 0 | PASS |
| VT-228 | RUN | 2 / 5 | RESET + PRODUCT | IDLE | 0 | PASS |
| VT-229 | RUN | 2 / 5 | START + STOP | STOP | 2 | PASS |
| VT-230 | RUN | 2 / 5 | START + PRODUCT | RUN | 3 | PASS |
| VT-231 | STOP | 2 / 5 | START + ERROR | ERROR | 2 | PASS |
| VT-232 | STOP | 2 / 5 | START + STOP | STOP | 2 | PASS |
| VT-233 | STOP | 2 / 5 | START + PRODUCT | RUN | 2 | PASS |
| VT-234 | RUN | 4 / 5 | STOP + PRODUCT | STOP | 4 | PASS |
| VT-235 | RUN | 4 / 5 | ERROR + PRODUCT | ERROR | 4 | PASS |
| VT-236 | RUN | 4 / 5 | RESET + PRODUCT | IDLE | 0 | PASS |
| VT-237 | RUN | 4 / 5 | START + PRODUCT | DONE | 5 | PASS |
| VT-238 | DONE | 5 / 5 | START + PRODUCT | DONE | 5 | PASS |
| VT-239 | DONE | 5 / 5 | ERROR + PRODUCT | ERROR | 5 | PASS |
| VT-240 | DONE | 5 / 5 | ERROR + RESET | IDLE | 0 | PASS |
| VT-241 | ERROR | 2 / 5 | START + PRODUCT | ERROR | 2 | PASS |
| VT-242 | ERROR | 2 / 5 | START + RESET | IDLE | 0 | PASS |
| VT-243 | RUN | 2 / 5 | All Commands | IDLE | 0 | PASS |
| VT-244 | RUN | 2 / 5 | All Except RESET | ERROR | 2 | PASS |
| VT-245 | RUN | 2 / 5 | START + STOP + PRODUCT | STOP | 2 | PASS |
| VT-246 | IDLE | 0 / 0 | START + PRODUCT | IDLE | 0 | PASS |
| VT-247 | RUN | 14 / 15 | STOP + PRODUCT | STOP | 14 | PASS |
| VT-248 | RUN | 14 / 15 | ERROR + PRODUCT | ERROR | 14 | PASS |
| VT-249 | RUN | 14 / 15 | START + PRODUCT | DONE | 15 | PASS |

CASE 13의 개별 PASS 표시는 사용자가 제출한 기본 시험
30/30 PASS의 종합 판정을 각 시험에 적용하여 기록한
것이다.

개별 자동 실행 로그는 확보되지 않았다.

### 26.3. Additional Verification

| No. | Verification Item | Reported Result |
|---:|---|---|
| 01 | RESET Highest Priority | PASS |
| 02 | ERROR Priority | PASS |
| 03 | STOP Priority | PASS |
| 04 | STOP and PRODUCT Protection | PASS |
| 05 | ERROR and PRODUCT Protection | PASS |
| 06 | RESET and PRODUCT Processing | PASS |
| 07 | PRODUCT Protection at IDLE | PASS |
| 08 | PRODUCT Protection at STOP | PASS |
| 09 | Normal PRODUCT at RUN | PASS |
| 10 | STOP Before Target Reached | PASS |
| 11 | ERROR Before Target Reached | PASS |
| 12 | RESET Before Target Reached | PASS |
| 13 | Previous Done Event Maintain | PASS |
| 14 | Error Event Storage | PASS |
| 15 | Event Latch Reset | PASS |
| 16 | All Command Conflict | PASS |
| 17 | Zero Target Protection | PASS |
| 18 | Maximum Count Boundary | PASS |
| 19 | Motor Enable Control | PASS |
| 20 | Config Enable Control | PASS |

### 26.4. Expected Internal Signal Result

| Transition | Count Update | Done Pulse | Error Pulse | Motor Enable After Transition |
|---|---:|---:|---:|---:|
| RUN to STOP | 0 | 0 | 0 | 0 |
| RUN to ERROR | 0 | 0 | 1 | 0 |
| RUN to IDLE | 0 | 0 | 0 | 0 |
| RUN to RUN with PRODUCT | 1 | 0 | 0 | 1 |
| RUN to DONE by Last PRODUCT | 1 | 1 | 0 | 0 |
| STOP to RUN | 0 | 0 | 0 | 1 |
| DONE to ERROR | 0 | 0 | 1 | 0 |
| ERROR to ERROR | 0 | 0 | 0 | 0 |

Count Update는 상태 전환에 사용되는 클럭의 갱신 허용
조건이며 Done Pulse 및 Error Pulse는 상태 진입 이벤트를
나타낸다.

### 26.5. Verification Summary

| Item | Result |
|---|---|
| Basic Test Items | 30 |
| Basic Test PASS | 30 |
| Additional Test Items | 20 |
| Additional Test PASS | 20 |
| Total Items | 50 |
| PASS | 50 |
| FAIL | 0 |
| Pass Rate | 100% |
| User Reported Remarks | None |
| Virtual Transcript | Not Available |
| Automatic Model Execution | NOT CONFIRMED |
| Final Result | REPORTED PASS |

### 26.6. Verification Limitation

CASE 13의 가상 시뮬레이터 화면에서 초기 조건,
예상 결과 및 검증 진행 수치가 공란으로 표시되는
현상이 확인되었다.

정확한 화면 표시 오류 원인은 확인되지 않았다.

사용자는 기본 시험 30/30 PASS 및 추가 기능 검증
20/20 PASS를 제출하였으나 Virtual Transcript는
제출되지 않았다.

따라서 CASE 13은 사용자 제출 체크리스트 기준으로
REPORTED PASS 처리한다.

자동 가상 기능 모델의 전체 실행 완료 또는 실제 RTL의
동일 클럭 명령 처리 완료를 의미하지 않는다.

동시 명령의 실제 RTL 처리 결과는 ModelSim TestBench를
이용하여 추가 확인할 필요가 있다.

---

## 27. Virtual Verification Summary

### 27.1. CASE Verification Result

| CASE | Total | PASS | FAIL | Pass Rate | Result |
|---|---:|---:|---:|---:|---|
| CASE 01 | 10 | 10 | 0 | 100% | REPORTED PASS |
| CASE 02 | 13 | 13 | 0 | 100% | REPORTED PASS |
| CASE 03 | 13 | 13 | 0 | 100% | REPORTED PASS |
| CASE 04 | 18 | 18 | 0 | 100% | REPORTED PASS |
| CASE 05 | 20 | 20 | 0 | 100% | REPORTED PASS |
| CASE 06 | 19 | 19 | 0 | 100% | REPORTED PASS |
| CASE 07 | 22 | 22 | 0 | 100% | REPORTED PASS |
| CASE 08 | 33 | 33 | 0 | 100% | REPORTED PASS |
| CASE 09 | 31 | 31 | 0 | 100% | REPORTED PASS |
| CASE 10 | 32 | 32 | 0 | 100% | REPORTED PASS |
| CASE 11 | 35 | 35 | 0 | 100% | REPORTED PASS |
| CASE 12 | 70 | 70 | 0 | 100% | REPORTED PASS |
| CASE 13 | 50 | 50 | 0 | 100% | REPORTED PASS |
| Total | 366 | 366 | 0 | 100% | REPORTED PASS |

### 27.2. Verification Statistics

| Item | Result |
|---|---:|
| Total Verification Scenarios | 13 |
| Submitted Verification Scenarios | 13 |
| Basic Test Items | 249 |
| Additional Test Items | 117 |
| Total Check Items | 366 |
| Reported PASS | 366 |
| Reported FAIL | 0 |
| Reported Unconfirmed Items | 0 |
| Checklist Completion Rate | 100% |
| Reported Pass Rate | 100% |

### 27.3. Pass Rate Calculation

    Pass Rate = (PASS / Total Check Items) * 100

              = (366 / 366) * 100

              = 100%

### 27.4. Verification Result Chart

```mermaid
pie showData
    title Virtual Checklist Verification
    "Reported PASS" : 366
```

### 27.5. CASE Completion Checklist

- [x] CASE 01 - Normal Production
- [x] CASE 02 - Production Stop
- [x] CASE 03 - Production Resume
- [x] CASE 04 - Target Configuration Protection
- [x] CASE 05 - Error During Production
- [x] CASE 06 - Error Recovery
- [x] CASE 07 - Zero Target Count
- [x] CASE 08 - Maximum Target Count
- [x] CASE 09 - Additional Product Protection
- [x] CASE 10 - Error After Production Done
- [x] CASE 11 - Main RESET During Production
- [x] CASE 12 - Long Button Press
- [x] CASE 13 - Simultaneous Command Priority

위 체크 표시는 사용자 검증 결과 제출 완료를 의미한다.

전체 자동 기능 모델 실행 또는 실제 RTL 검증 완료를
의미하지 않는다.

---

## 28. FPGA Hardware Verification

### 28.1. Hardware Verification Environment

| Item | Description |
|---|---|
| FPGA Board | HBE-Combo III |
| Clock Frequency | 50 MHz |
| Input Device | BUS Switch / Button Switch |
| Output Device | LED1 ~ LED8 |
| Hardware Test TOP | FACT_FSM_TEST_TOP |
| Verification Method | Manual FPGA Board Operation |
| Result Source | Developer A Reported Observation |

### 28.2. Initial Hardware Issue

최초 FPGA 프로그램 다운로드 이후 별도의 정상 생산
명령을 입력하지 않은 상태에서 LED5 및 LED8이
ON 상태로 표시되는 현상이 보고되었다.

정상 초기 상태는 IDLE 상태이며 LED1만 ON 상태가
되어야 한다.

| Item | Expected | Observed |
|---|---|---|
| Initial State | IDLE | ERROR Indication |
| LED1 | ON | OFF |
| LED5 | OFF | ON |
| LED8 | OFF | ON |
| LED HEX | 0x01 | 0x90 |
| Result | Normal | Abnormal |

### 28.3. Hardware Issue Analysis

FACT_FSM_TEST_TOP의 Button 입력 극성 설정이
실제 FPGA 보드에서 사용되는 Button 입력 조건과
일치하지 않았을 가능성이 높은 것으로 판단하였다.

기존 설정은 다음과 같다.

```verilog
parameter BUTTON_ACTIVE_LOW = 1'b1,
```

개선 설정은 다음과 같다.

```verilog
parameter BUTTON_ACTIVE_LOW = 1'b0,
```

Button 입력 극성을 Active High로 변경한 이후
FPGA 재검증을 수행하였으며 정상 동작이 보고되었다.

### 28.4. FPGA Retest Result

| Test ID | Test Operation | Expected LED | Reported LED | Result |
|---|---|---|---|---|
| R01 | Main RESET Assert | All OFF | All OFF | PASS |
| R02 | Main RESET Release | LED1 | LED1 | PASS |
| R03 | Wait 5 sec | LED1 | LED1 | PASS |
| R04 | START at Target 0 | LED1 | LED1 | PASS |
| R05 | ERROR | LED5, LED8 | LED5, LED8 | PASS |
| R06 | ERROR Button Release | LED5, LED8 | LED5, LED8 | PASS |
| R07 | Logical RESET | LED1 | LED1 | PASS |
| R08 | Wait 5 sec | LED1 | LED1 | PASS |
| R09 | Target = 2 | LED1 | LED1 | PASS |
| R10 | START | LED2, LED6 | LED2, LED6 | PASS |
| R11 | PRODUCT 1 | LED2, LED6 | LED2, LED6 | PASS |
| R12 | PRODUCT 2 | LED4, LED7 | LED4, LED7 | PASS |

### 28.5. FPGA Retest Summary

| Item | Result |
|---|---|
| Total Retest Items | 12 |
| PASS | 12 |
| FAIL | 0 |
| Pass Rate | 100% |
| Result | REPORTED PASS |

### 28.6. Additional FPGA CASE 04 Verification

생산 중 목표 수량 변경 제한 기능에 대하여
CASE 04 실제 FPGA 검증 결과가 별도로 제출되었다.

| Item | Result |
|---|---|
| Verification CASE | CASE 04 |
| Verification Function | Target Configuration Protection |
| Total Items | 18 |
| PASS | 18 |
| FAIL | 0 |
| Pass Rate | 100% |
| Result | REPORTED PASS |

### 28.7. FPGA Hardware Verification Summary

| Verification Group | Total | PASS | FAIL |
|---|---:|---:|---:|
| Hardware Basic Retest | 12 | 12 | 0 |
| CASE 04 Hardware Verification | 18 | 18 | 0 |
| Total | 30 | 30 | 0 |

### 28.8. Hardware Verification Conclusion

보고된 FPGA 검증 범위에서는 Button 입력 극성 변경
이후 정상 동작이 확인되었다.

초기 ERROR 표시 문제는 재검증 과정에서 재현되지
않은 것으로 보고되었다.

다만 Button Raw Signal, Debounce Signal, Command Pulse
및 FSM 내부 신호를 직접 측정하지 않았으므로 정확한
오류 발생 순서 및 물리적인 원인은 확정하지 않는다.

전체 CASE 01~13의 실제 FPGA 검증 완료 여부는
아직 확인되지 않았다.

---

## 29. Defect and Corrective Action

### 29.1. Defect Register

| Item | Description |
|---|---|
| Defect ID | DEF-FSM-001 |
| Defect Title | Unexpected ERROR State After FPGA Download |
| Related File | FACT_FSM_TEST_TOP.v |
| Initial Symptom | LED5 and LED8 ON |
| Expected Behavior | LED1 ON |
| Probable Cause | Button Input Polarity Mismatch |
| Corrective Action | BUTTON_ACTIVE_LOW = 1'b0 |
| Retest Result | 12/12 REPORTED PASS |
| Current Status | Reported Symptom Resolved |
| Root Cause Measurement | Not Performed |

### 29.2. Corrective Action Detail

| Item | Before | After |
|---|---|---|
| BUTTON_ACTIVE_LOW | 1'b1 | 1'b0 |
| Button Interpretation | Active Low | Active High |
| Initial LED Indication | ERROR | IDLE |
| Test TOP Version | V1.0 | V1.1 Recommended |
| Core FSM Version | V1.0 | V1.0 |

### 29.3. Verification Tool Issue

| Item | Description |
|---|---|
| Issue ID | TOOL-FSM-001 |
| Related Verification | CASE 13 Virtual Simulator |
| Symptom | Initial Condition and Result Fields Blank |
| Root Cause | Not Confirmed |
| Virtual Transcript | Not Available |
| User Checklist Result | 50/50 PASS |
| Current Status | Evidence Limitation Remains |

TOOL-FSM-001은 가상 검증 도구의 화면 표시 문제이며
FACT_FSM RTL의 기능 오류로 확정된 사항은 아니다.

---

## 30. ModelSim RTL Simulation Verification

### 30.1. Simulation File

| File Name | Description |
|---|---|
| FACT_FSM.v | RTL Design |
| TB_FACT_FSM.v | TestBench |
| run_FACT_FSM.do | Simulation Script |

### 30.2. Simulation Environment

| Item | Specification |
|---|---|
| Simulator | ModelSim ALTERA 10.1d |
| Simulation Language | Verilog HDL |
| Clock Frequency | 50 MHz |
| Clock Period | 20 ns |
| Planned TestBench Cases | 40 |
| Actual Execution Result | NOT CONFIRMED |

TestBench의 40개 시험 항목은 기존 작성 계획을
기준으로 기록하였다.

최신 TestBench 파일 및 실제 실행 결과와의 대조가
필요하다.

### 30.3. Simulation Execution Procedure

1. ModelSim ALTERA 실행
2. FACT 프로젝트의 simulation/system 폴더 이동
3. run_FACT_FSM.do 실행
4. RTL Compile 결과 확인
5. TestBench Compile 결과 확인
6. Simulation 실행 결과 확인
7. PASS / FAIL Summary 확인
8. Waveform 확인
9. Transcript 저장
10. 검증 증거 자료 등록

### 30.4. ModelSim Command

```tcl
cd C:/Users/<USER>/STM32F411_Projects/FACT/simulation/system

do run_FACT_FSM.do
```

실제 로컬 PC의 FACT 프로젝트 경로에 맞게
사용자 폴더 및 경로를 변경한다.

### 30.5. Required Waveform Signals

| Signal | Verification Purpose |
|---|---|
| CLK | Clock Timing |
| RESETN | Hardware Reset |
| cmd_start | START Command |
| cmd_stop | STOP Command |
| cmd_reset | Logical RESET |
| cmd_product | Product Event |
| cmd_error | Error Event |
| target_valid | Target Validity |
| target_reached | Target Reached |
| next_reached | Next Target Reached |
| system_state | State Transition |
| motor_enable | Motor Enable |
| count_update_en | Count Update Control |
| config_en | Configuration Control |
| done_pulse | DONE Entry Event |
| error_pulse | ERROR Entry Event |

TEST_TOP의 Button Debounce 및 내부 Count Register를
검증하려면 해당 TEST_TOP을 포함하는 별도의 TestBench
또는 통합 검증 환경이 필요할 수 있다.

### 30.6. Simulation Result Record

| Item | Result |
|---|---|
| RTL Compile | NOT CONFIRMED |
| TestBench Compile | NOT CONFIRMED |
| Simulation Execution | NOT CONFIRMED |
| Total Executed Test Cases | TBD |
| PASS Count | TBD |
| FAIL Count | TBD |
| Transcript | TBD |
| Waveform | TBD |
| Final Simulation Result | NOT CONFIRMED |

### 30.7. Simulation Acceptance Criteria

- [ ] RTL Compile Error = 0
- [ ] TestBench Compile Error = 0
- [ ] Planned Test Cases Executed
- [ ] TestBench FAIL Count = 0
- [ ] State Transition Waveform Verified
- [ ] Command Priority Verified
- [ ] Count Update Enable Verified
- [ ] Done Pulse Width Verified
- [ ] Error Pulse Width Verified
- [ ] Transcript Saved
- [ ] Waveform Saved

ModelSim 실행 결과가 확보된 이후 본 항목을 갱신한다.

---

## 31. Functional Verification Coverage

### 31.1. State Coverage

| State | Related CASE | Reported Checklist Result |
|---|---|---|
| IDLE | CASE 01, 06, 07, 11 | PASS |
| RUN | CASE 01, 03, 08, 12 | PASS |
| STOP | CASE 02, 03, 13 | PASS |
| DONE | CASE 01, 08, 09, 10 | PASS |
| ERROR | CASE 05, 06, 10, 13 | PASS |

### 31.2. Functional Coverage

| Function | Related CASE | Reported Result |
|---|---|---|
| System Initialization | CASE 01, 11 | PASS |
| Normal Production | CASE 01 | PASS |
| Production Stop | CASE 02 | PASS |
| Production Resume | CASE 03 | PASS |
| Configuration Protection | CASE 04 | PASS |
| Error Handling | CASE 05 | PASS |
| Error Recovery | CASE 06 | PASS |
| Zero Target Protection | CASE 07 | PASS |
| Maximum Count | CASE 08 | PASS |
| Additional Product Protection | CASE 09 | PASS |
| Event History Maintain | CASE 10 | PASS |
| Main RESET | CASE 11 | PASS |
| Button Debounce | CASE 12 | PASS |
| One-shot Pulse | CASE 12 | PASS |
| Simultaneous Command Priority | CASE 13 | PASS |

### 31.3. Internal Signal Coverage

| Signal | Checklist Coverage | Direct Measurement |
|---|---|---|
| system_state | Reported PASS | Pending |
| motor_enable | Reported PASS | Pending |
| count_update_en | Reported PASS | Pending |
| config_en | Reported PASS | Pending |
| target_valid | Reported PASS | Pending |
| target_reached | Reported PASS | Pending |
| next_reached | Related Scenario Included | Pending |
| done_pulse | Reported PASS | Pending |
| error_pulse | Reported PASS | Pending |
| done_event_latch | Reported PASS | Pending |
| error_event_latch | Reported PASS | Pending |

본 Coverage는 기능별 시험 시나리오 포함 여부 및
사용자 제출 결과를 정리한 것이다.

RTL Code Coverage, Branch Coverage, Toggle Coverage
또는 FSM Transition Coverage 도구를 이용하여 측정한
정량적 Coverage 결과가 아니다.

---

## 32. Verification Evidence Management

### 32.1. Recommended Directory Structure

```text
FACT/
|
+-- rtl/
|   +-- system/
|       +-- FACT_FSM.v
|
+-- simulation/
|   +-- system/
|       +-- TB_FACT_FSM.v
|       +-- run_FACT_FSM.do
|
+-- quartus/
|   +-- system_test/
|       +-- FACT_FSM_TEST_TOP.v
|       +-- FACT_FSM_TEST.qpf
|       +-- FACT_FSM_TEST.qsf
|       +-- FACT_FSM_TEST.sdc
|
+-- test_results/
    +-- developer_a/
        +-- FACT_FSM/
            +-- FACT_FSM_Verification_Report.md
            |
            +-- hardware/
            |   +-- FACT_FSM_Hardware_Test_Result.md
            |   +-- FACT_FSM_FPGA_Test_Result.png
            |
            +-- simulation/
                +-- FACT_FSM_Virtual_Test_Result.md
                +-- FACT_FSM_Virtual_Transcript.log
                +-- FACT_FSM_Transcript.png
                +-- FACT_FSM_Waveform.png
```

위 구조는 권장 관리 구조이며 실제 GitHub 디렉터리
및 파일 등록 상태는 별도로 확인한다.

### 32.2. Evidence File Register

| Evidence File | Description | Status |
|---|---|---|
| FACT_FSM_Verification_Report.md | Integrated Report | Draft Prepared |
| FACT_FSM_Hardware_Test_Result.md | FPGA Hardware Result | Registration Check Required |
| FACT_FSM_FPGA_Test_Result.png | FPGA Hardware Evidence | Not Confirmed |
| FACT_FSM_Virtual_Test_Result.md | Virtual Checklist Result | Registration Check Required |
| FACT_FSM_Virtual_Transcript.log | Virtual Model Execution Log | Incomplete |
| FACT_FSM_Transcript.png | ModelSim Transcript | Not Confirmed |
| FACT_FSM_Waveform.png | ModelSim Waveform | Not Confirmed |

### 32.3. Evidence Registration Policy

실제 확보되지 않은 Transcript 또는 Waveform 파일을
검증 완료 자료로 등록하지 않는다.

검증 증거 자료가 추가되는 경우 다음 항목을 기록한다.

- Verification Date
- Developer
- RTL Version
- Git Commit ID
- TestBench Version
- Test ID
- Test Condition
- Expected Result
- Actual Result
- PASS / FAIL
- Evidence File Name

---

## 33. RTL Revision Management

### 33.1. RTL File Status

| File Name | Version | Status |
|---|---|---|
| FACT_FSM.v | V1.0 | Maintain |
| TB_FACT_FSM.v | V1.0 | Simulation Result Pending |
| run_FACT_FSM.do | V1.0 | Execution Result Pending |
| FACT_FSM_TEST_TOP.v | V1.1 Recommended | Button Polarity Corrected |
| FACT_FSM_TEST.qsf | Current | Pin Assignment Check |
| FACT_FSM_TEST.sdc | Current | Timing Verification Pending |

### 33.2. RTL Change History

| Version | File | Description |
|---|---|---|
| V1.0 | FACT_FSM.v | Initial FSM Design |
| V1.0 | FACT_FSM_TEST_TOP.v | Initial FPGA Test Wrapper |
| V1.1 Recommended | FACT_FSM_TEST_TOP.v | Button Active High Correction |

### 33.3. RTL Revision Decision

현재까지 제출된 가상 검증 및 실제 FPGA 검증 결과에서
FACT_FSM 핵심 RTL의 추가 수정이 필요한 기능상 오류는
보고되지 않았다.

따라서 FACT_FSM.v는 V1.0을 유지하는 것을 권장한다.

FACT_FSM_TEST_TOP.v는 Button 입력 극성 변경 내용을
반영하여 V1.1로 관리하는 것을 권장한다.

실제 Version Header 및 Git Commit 등록 여부는
최종 파일과 대조하여 확인한다.

---

## 34. Overall Verification Summary

### 34.1. Virtual Verification

| Item | Result |
|---|---|
| Verification Scenarios | 13 |
| Total Check Items | 366 |
| PASS | 366 |
| FAIL | 0 |
| Reported Pass Rate | 100% |
| Final Result | REPORTED PASS |

### 34.2. FPGA Hardware Verification

| Item | Result |
|---|---|
| Basic Hardware Retest | 12/12 PASS |
| CASE 04 Hardware Verification | 18/18 PASS |
| Total Hardware Check Items | 30 |
| PASS | 30 |
| FAIL | 0 |
| Reported Pass Rate | 100% |
| Final Result | REPORTED PASS |

### 34.3. Combined Verification Statistics

| Verification Type | Total | PASS | FAIL |
|---|---:|---:|---:|
| Virtual Checklist | 366 | 366 | 0 |
| FPGA Reported Verification | 30 | 30 | 0 |
| Total Submitted Check Items | 396 | 396 | 0 |

    Combined Reported Pass Rate

        = (396 / 396) * 100

        = 100%

위 합계는 가상 검증과 실제 FPGA 검증의 제출 항목을
단순 합산한 수치이다.

서로 중복되는 기능 및 동일 기능의 반복 확인 항목을
포함하므로 396개의 독립적인 RTL 시험 또는 전체 RTL
Coverage 100%를 의미하지 않는다.

최초 FPGA 오류 발견 기록은 별도의 Defect History에
관리하며 위 정상 재검증 항목의 FAIL 수치에 포함하지
않았다.

### 34.4. Overall Verification Status

| Verification Stage | Status |
|---|---|
| RTL Design | IMPLEMENTED |
| TestBench Development | REPORTED COMPLETE |
| Virtual Checklist Verification | REPORTED PASS |
| Virtual Functional Model Verification | PARTIALLY VERIFIED |
| ModelSim RTL Simulation | NOT CONFIRMED |
| FPGA Basic Verification | REPORTED PASS |
| FPGA Full Verification | PARTIALLY VERIFIED |
| Timing Verification | NOT CONFIRMED |
| System Integration Verification | PENDING |
| Overall Verification | PARTIALLY VERIFIED |

---

## 35. Verification Limitations

본 검증 결과서에는 다음과 같은 제한사항이 존재한다.

1. 가상 검증 결과는 사용자 제출 체크리스트를 기준으로 한다.

2. 모든 CASE의 Virtual Transcript가 확보된 것은 아니다.

3. CASE 13 자동 가상 시험의 전체 실행 결과는 확인되지 않았다.

4. CASE 13 가상 시뮬레이터에서 화면 표시 문제가 확인되었다.

5. 실제 ModelSim RTL Compile 및 Simulation 결과는
   본 문서 작성 시점에 확인되지 않았다.

6. Button Debounce 및 One-shot Pulse의 실제 시간 측정
   결과는 확보되지 않았다.

7. FPGA 내부 신호를 SignalTap 등으로 직접 측정한
   결과는 확보되지 않았다.

8. FPGA 전체 CASE 01~13의 Hardware Verification은
   완료된 것으로 확정하지 않는다.

9. Quartus Timing Analysis 결과는 확인되지 않았다.

10. 최신 GitHub RTL, TestBench, QSF 및 SDC 파일의
    전체 내용을 본 문서 작성 과정에서 다시 검사하지 않았다.

11. 공식 프로젝트 요구사항 및 검증 계획서와의 전체
    Traceability 검토는 추가 수행이 필요하다.

12. FACT_TOP 기반 시스템 통합 검증은 아직 완료되지 않았다.

13. 본 문서의 100% Pass Rate는 제출된 체크리스트
    항목에 대한 결과이며 실제 RTL Code Coverage를
    의미하지 않는다.

---

## 36. Remaining Verification Items

### 36.1. ModelSim Verification

- [ ] FACT_FSM.v 최신 소스 확인
- [ ] TB_FACT_FSM.v 최신 소스 확인
- [ ] run_FACT_FSM.do 실행
- [ ] RTL Compile 결과 확인
- [ ] TestBench PASS / FAIL 결과 확인
- [ ] RESET 우선순위 Waveform 확인
- [ ] ERROR 우선순위 Waveform 확인
- [ ] STOP 우선순위 Waveform 확인
- [ ] Count Update Enable Waveform 확인
- [ ] Done Pulse Waveform 확인
- [ ] Error Pulse Waveform 확인
- [ ] Transcript 저장
- [ ] Waveform 저장

### 36.2. FPGA Verification

- [x] Button Input Polarity Correction Reported
- [x] FPGA Basic Retest Reported PASS
- [x] CASE 04 Hardware Result Reported PASS
- [ ] Remaining Hardware Scenario Verification
- [ ] Internal Signal Measurement
- [ ] Button Debounce Timing Measurement
- [ ] One-shot Pulse Measurement
- [ ] Simultaneous Command Verification
- [ ] FPGA Timing Analysis
- [ ] Hardware Evidence Registration

### 36.3. System Integration Verification

- [ ] FACT_ALU Interface Verification
- [ ] FACT_REG Interface Verification
- [ ] FACT_CMD_CTRL Interface Verification
- [ ] FACT_INPUT_CTRL Interface Verification
- [ ] FACT_UART_RX Command Path Verification
- [ ] FACT_UART_TX / FACT_STATUS_TX Interface Verification
- [ ] FACT_STEP_MOTOR Control Interface Verification
- [ ] FACT_LED_CTRL Interface Verification
- [ ] FACT_TOP Integration
- [ ] End-to-End System Verification

### 36.4. Documentation and GitHub

- [x] Virtual Checklist Result Collection
- [x] FPGA Reported Result Collection
- [x] Defect and Corrective Action Documentation
- [x] Integrated Verification Report Draft
- [ ] Latest RTL Revision Check
- [ ] Git Commit ID Registration
- [ ] Verification Evidence Registration
- [ ] GitHub Upload
- [ ] Final Review
- [ ] Final Approval

---

## 37. Final Verification Conclusion

F.A.C.T. 프로젝트 Developer A의 A-03 모듈인
FACT_FSM에 대하여 총 13개의 가상 검증 시나리오를
구성하였다.

기본 검증 항목 249개와 추가 기능 검증 항목 117개를
포함하여 총 366개의 체크리스트 결과가 제출되었다.

제출된 결과는 다음과 같다.

    Total Virtual Verification CASE : 13

    Total Virtual Check Items       : 366

    Reported PASS                   : 366

    Reported FAIL                   : 0

    Reported Pass Rate              : 100%

    Virtual Checklist Result        : REPORTED PASS

실제 FPGA 검증에서는 최초 Button 입력 극성 관련
오류 현상이 보고되었다.

FACT_FSM_TEST_TOP의 Button 입력 극성을 Active High로
변경한 이후 기본 동작 재검증 12개 항목이 모두 PASS로
보고되었다.

또한 CASE 04 목표 생산 수량 변경 제한에 대한 실제
FPGA 검증 18개 항목이 모두 PASS로 보고되었다.

    Total FPGA Reported Check Items : 30

    Reported PASS                   : 30

    Reported FAIL                   : 0

    Reported Pass Rate              : 100%

    FPGA Reported Result            : REPORTED PASS

가상 검증과 실제 FPGA 검증을 합산한 제출 결과는
다음과 같다.

    Total Submitted Check Items     : 396

    Reported PASS                   : 396

    Reported FAIL                   : 0

    Reported Pass Rate              : 100%

현재 제출된 검증 범위에서는 핵심 FACT_FSM RTL의
추가 수정이 필요한 기능상 오류가 보고되지 않았다.

다만 전체 Virtual Transcript, ModelSim RTL Simulation,
FPGA 내부 신호 검증, Timing Analysis 및 System
Integration Verification의 근거는 추가 확보가 필요하다.

따라서 최종 검증 판정은 다음과 같이 기록한다.

---

### FINAL VERIFICATION RESULT

| Item | Final Result |
|---|---|
| Virtual Checklist | REPORTED PASS |
| Virtual Functional Model | PARTIALLY VERIFIED |
| FPGA Basic Verification | REPORTED PASS |
| FPGA Full Verification | PARTIALLY VERIFIED |
| ModelSim RTL Verification | NOT CONFIRMED |
| Timing Verification | NOT CONFIRMED |
| System Integration | PENDING |
| Core RTL Revision | V1.0 Maintain Recommended |
| FPGA Test TOP Revision | V1.1 Recommended |
| Overall Verification | PARTIALLY VERIFIED |

---

## 38. Final Approval

| Role | Name | Status | Date |
|---|---|---|---|
| Developer A | TBD | Verification Report Draft | 2026.12.09 |
| Developer B | TBD | Review Pending | TBD |
| Project Reviewer | TBD | Review Pending | TBD |
| Final Approver | TBD | Approval Pending | TBD |

최종 검증 완료 승인은 ModelSim 및 필요한 실제 FPGA
검증 증거를 확보한 이후 수행한다.

---

## 39. Document Revision History

| Version | Date | Developer | Description |
|---|---|---|---|
| V1.0 | 2026.12.09 | Developer A | Initial Integrated Verification Report |
| TBD | TBD | Developer A | ModelSim Verification Result Update |
| TBD | TBD | Developer A | Additional FPGA Verification Update |
| TBD | TBD | Developer A | Final Verification Approval |

---

## 40. Reference

### 40.1. RTL Reference

- rtl/system/FACT_FSM.v
- simulation/system/TB_FACT_FSM.v
- simulation/system/run_FACT_FSM.do
- FACT_FSM_TEST_TOP.v
- FACT_FSM_TEST.qsf
- FACT_FSM_TEST.sdc

### 40.2. Verification Reference

- FACT_FSM Virtual Verification CASE 01 ~ CASE 13
- FACT_FSM FPGA Hardware Basic Retest R01 ~ R12
- FACT_FSM CASE 04 FPGA Hardware Verification
- FACT_FSM Button Polarity Corrective Action
- FACT_FSM Virtual Checklist Submission Records

### 40.3. Version Control Reference

| Item | Description |
|---|---|
| Repository | FACT |
| Branch | main |
| RTL Commit ID | TBD |
| TestBench Commit ID | TBD |
| FPGA Test TOP Commit ID | TBD |
| Verification Report Commit ID | TBD |

---

**F.A.C.T. Project**

**Developer A - FACT_FSM Verification Report**

**Document Version : V1.0**

**Virtual Verification : REPORTED PASS**

**Overall Verification : PARTIALLY VERIFIED**

**End of Document**
