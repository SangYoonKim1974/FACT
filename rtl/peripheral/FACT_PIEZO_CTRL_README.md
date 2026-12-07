# F.A.C.T. - FACT_PIEZO_CTRL Design Specification


---

## 1. Document Information

| Item | Description |
|---|---|
| Project | F.A.C.T. |
| Module ID | B-05 |
| Module Name | FACT_PIEZO_CTRL |
| Document Name | FACT_PIEZO_CTRL_README.md |
| Document Version | V1.1 |
| RTL File | FACT_PIEZO_CTRL.v |
| RTL Version | V1.0 |
| Testbench File | TB_FACT_PIEZO_CTRL.v |
| Testbench Version | V1.0 |
| Simulation Script | run_FACT_PIEZO_CTRL.do |
| Author | Developer B |
| Created Date | 2026.12.07 |
| Last Updated | 2026.12.07 |
| Target Board | HBE-Combo III |
| HDL | Verilog-2001 |
| Synthesis Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim |
| Development Status | RTL / Testbench Implemented |
| Verification Status | PENDING |

---

## 2. Purpose

FACT_PIEZO_CTRL은 F.A.C.T. 시스템의 생산 완료 및
오류 발생 상태를 사용자에게 알림음으로 전달하기 위한
PIEZO 제어 RTL 모듈이다.

FACT_FSM에서 생성한 done_pulse 및 error_pulse를
입력받아 각각 정의된 주파수와 지속 시간에 따라
PIEZO 알림음을 출력한다.

FACT_TIMER에서 생성한 piezo_tick_en을 사용하여
알림음의 주파수, 지속 시간 및 반복 횟수를 제어한다.

본 모듈은 다음 기능을 제공한다.

1. 생산 완료 알림음 생성
2. 오류 발생 알림음 생성
3. DONE / ERROR 알림음 구분
4. Parameter 기반 주파수 제어
5. Parameter 기반 지속 시간 제어
6. ERROR 알림음 반복 제어
7. ERROR 이벤트 우선 처리
8. 중복 이벤트에 의한 재시작 방지
9. Hardware RESET 처리
10. Logical RESET 처리
11. Invalid Parameter Protection
12. Clock Enable 기반 동작

---

## 3. Reference Documents

| No. | Document | Description |
|---:|---|---|
| 1 | FACT_05_System_Architecture.md | System Architecture |
| 2 | FACT_09_RTL_Interface_Definition.md | RTL Interface Definition |
| 3 | FACT_10_RTL_Design_Standard.md | RTL Design Standard |
| 4 | FACT_11_RTL_Verification_Plan.md | RTL Verification Plan |
| 5 | FACT_TIMER.v | Clock Enable Generator |
| 6 | FACT_PIEZO_CTRL.v | PIEZO Controller RTL |
| 7 | TB_FACT_PIEZO_CTRL.v | PIEZO Self-checking Testbench |
| 8 | run_FACT_PIEZO_CTRL.do | ModelSim Simulation Script |

공통 RTL Interface는 FACT_09_RTL_Interface_Definition.md를
우선 적용한다.

공통 RTL 설계 규칙은 FACT_10_RTL_Design_Standard.md를
준수한다.

필수 검증 항목은 FACT_11_RTL_Verification_Plan.md를
기준으로 관리한다.

공통 문서와 본 모듈의 구현 내용이 일치하지 않는 경우
임의로 공통 Interface를 변경하지 않는다.

---

## 4. Development Scope

### 4.1. Included Functions

- DONE Alarm Generation
- ERROR Alarm Generation
- Tone Frequency Control
- Alarm Duration Control
- ERROR Repeat Control
- Event Edge Detection
- ERROR Priority Control
- Hardware RESET
- Logical RESET
- Invalid Parameter Protection

### 4.2. Excluded Functions

다음 기능은 FACT_PIEZO_CTRL의 직접적인 개발 범위에
포함하지 않는다.

- System Clock Generation
- Clock Enable Generation
- Production Counter Control
- Step Motor Control
- LCD Control
- Seven Segment Control
- LED Control
- System FSM Control
- External Audio Amplifier Control
- Analog Volume Control

Clock Enable Generation은 FACT_TIMER에서 수행한다.

DONE 및 ERROR 이벤트 생성은 FACT_FSM 또는
상위 시스템 모듈에서 수행한다.

---

## 5. Directory Structure

```text
FACT/
|
+-- rtl/
|   |
|   +-- peripheral/
|       |
|       +-- README.md
|       +-- FACT_TIMER.v
|       +-- FACT_STEP_MOTOR.v
|       +-- FACT_PIEZO_CTRL.v
|       +-- FACT_PIEZO_CTRL_README.md
|
+-- simulation/
|   |
|   +-- peripheral/
|       |
|       +-- TB_FACT_PIEZO_CTRL.v
|       +-- run_FACT_PIEZO_CTRL.do
|
+-- quartus/
|   |
|   +-- peripheral_test/
|       |
|       +-- FACT_PIEZO_CTRL_TEST_TOP.v
|
+-- test_results/
|   |
|   +-- developer_b/
|       |
|       +-- FACT_PIEZO_CTRL_ModelSim.log
|
+-- development_log/
    |
    +-- developer_b/
```

### 5.1. File Description

| File Name | Description | Status |
|---|---|---|
| FACT_PIEZO_CTRL_README.md | Design Specification | V1.1 |
| FACT_PIEZO_CTRL.v | RTL Source | Implemented |
| TB_FACT_PIEZO_CTRL.v | Self-checking Testbench | Implemented |
| run_FACT_PIEZO_CTRL.do | ModelSim Script | IN_PROGRESS |
| FACT_PIEZO_CTRL_TEST_TOP.v | FPGA Board Test Top | PLANNED |
| FACT_PIEZO_CTRL_ModelSim.log | Simulation Result | PENDING |

PLANNED 및 PENDING 상태의 파일은 향후 개발 및
검증 과정에서 생성한다.

---

## 6. System Architecture

FACT_PIEZO_CTRL은 FACT_FSM에서 발생한 이벤트와
FACT_TIMER에서 생성한 Clock Enable을 입력받는다.

```text
                        FACT_TOP
+------------------------------------------------------+
|                                                      |
|   +----------------+                                 |
|   |    FACT_FSM    |                                 |
|   |                |                                 |
|   | done_pulse     |------------------+              |
|   | error_pulse    |---------------+  |              |
|   +----------------+               |  |              |
|                                    |  |              |
|                                    v  v              |
|   +----------------+      +----------------------+   |
|   |   FACT_TIMER   |      |   FACT_PIEZO_CTRL    |   |
|   |                |      |                      |   |
|   | piezo_tick_en  |----->| Clock Enable Control |   |
|   +----------------+      | Event Detection      |   |
|                           | Sound FSM            |   |
|   CLK ------------------->| Tone Generator       |   |
|   RESETN ---------------->| Duration Control     |   |
|   cmd_reset ------------->| Repeat Control       |   |
|                           +----------+-----------+   |
|                                      |               |
+--------------------------------------|---------------+
                                       |
                                     PIEZO
                                       |
                               HBE-Combo III
```

### 6.1. Module Responsibility

| Module | Responsibility |
|---|---|
| FACT_FSM | DONE / ERROR Event Generation |
| FACT_TIMER | PIEZO Clock Enable Generation |
| FACT_PIEZO_CTRL | Alarm Sound Generation |
| FACT_TOP | System Integration |

---

## 7. System Clock and Clock Enable

FACT_PIEZO_CTRL은 50 MHz System Clock을 사용한다.

PIEZO 알림음의 시간 제어는 FACT_TIMER에서 생성한
piezo_tick_en 신호를 기준으로 수행한다.

### 7.1. Clock Specification

| Item | Value |
|---|---:|
| System Clock Frequency | 50 MHz |
| System Clock Frequency in Hz | 50000000 |
| System Clock Period | 20 ns |
| PIEZO Tick Frequency | 10000 Hz |
| PIEZO Tick Period | 100 us |
| PIEZO Tick Divider | 5000 |
| Clock Enable Pulse Width | 1 System Clock |

### 7.2. Clock Calculation

System Clock Period:

    CLK_PERIOD = 1 / CLK_FREQ_HZ

    CLK_PERIOD = 1 / 50000000

    CLK_PERIOD = 20 ns

PIEZO Tick Divider:

    PIEZO_TICK_DIVIDER = CLK_FREQ_HZ / PIEZO_TICK_HZ

    PIEZO_TICK_DIVIDER = 50000000 / 10000

    PIEZO_TICK_DIVIDER = 5000

PIEZO Tick Period:

    PIEZO_TICK_PERIOD = 1 / PIEZO_TICK_HZ

    PIEZO_TICK_PERIOD = 1 / 10000

    PIEZO_TICK_PERIOD = 100 us

### 7.3. Clock Design Rules

- Single System Clock Architecture를 사용한다.
- 모든 Sequential Logic은 CLK 상승 에지에서 동작한다.
- Generated Clock을 사용하지 않는다.
- Gated Clock을 사용하지 않는다.
- piezo_tick_en을 Clock으로 사용하지 않는다.
- 시간 제어 Counter는 piezo_tick_en이 HIGH일 때 증가한다.
- 이벤트 검출은 piezo_tick_en과 독립적으로 수행한다.
- RESET 처리는 Clock Enable과 독립적으로 수행한다.

---

## 8. RTL Interface Definition

### 8.1. Module Interface

| No. | Port Name | Direction | Width | Description |
|---:|---|---|---|---|
| 1 | CLK | Input | 1-bit | 50 MHz System Clock |
| 2 | RESETN | Input | 1-bit | Active Low Hardware RESET |
| 3 | cmd_reset | Input | 1-bit | Active High Logical RESET |
| 4 | piezo_tick_en | Input | 1-bit | PIEZO Clock Enable |
| 5 | done_pulse | Input | 1-bit | Production Completion Event |
| 6 | error_pulse | Input | 1-bit | Error Detection Event |
| 7 | PIEZO | Output | 1-bit | PIEZO Alarm Output |

### 8.2. Input Signal Description

#### CLK

50 MHz System Clock 입력이다.

모든 Sequential Logic은 CLK 상승 에지에서 동작한다.

#### RESETN

Active Low Hardware RESET 입력이다.

RESETN이 LOW이면 비동기 방식으로 알림음 상태,
Counter 및 Event Edge Detection Register를 초기화한다.

#### cmd_reset

Active High Logical RESET 입력이다.

cmd_reset이 HIGH이면 다음 CLK 상승 에지에서
알림음 상태 및 시간 제어 Counter를 초기화한다.

#### piezo_tick_en

FACT_TIMER에서 생성한 10 kHz Clock Enable이다.

시간 제어 Counter의 증가 조건으로 사용한다.

#### done_pulse

생산 완료 이벤트 입력이다.

입력 신호의 상승 에지를 검출하여 DONE Alarm을
시작한다.

#### error_pulse

오류 발생 이벤트 입력이다.

입력 신호의 상승 에지를 검출하여 ERROR Alarm을
시작한다.

ERROR 이벤트는 DONE 이벤트보다 높은 우선순위를
가진다.

### 8.3. Output Signal Description

#### PIEZO

PIEZO 장치의 구동 출력이다.

알림음 출력 상태에서는 설정된 주파수에 따라
출력값을 반전한다.

무음 상태에서는 PIEZO_IDLE_LEVEL을 출력한다.

현재 기본 무음 출력값은 1'b0이다.

실제 보드에서 요구되는 출력 극성은 FPGA Board
Verification을 통해 최종 확인한다.

---

## 9. Parameter Definition

### 9.1. Default Parameter

| No. | Parameter Name | Default Value | Description |
|---:|---|---:|---|
| 1 | PIEZO_TICK_HZ | 10000 | PIEZO Clock Enable Frequency |
| 2 | DONE_TONE_HZ | 1000 | DONE Alarm Frequency |
| 3 | DONE_DURATION_MS | 500 | DONE Alarm Duration |
| 4 | ERROR_TONE_HZ | 500 | ERROR Alarm Frequency |
| 5 | ERROR_ON_MS | 200 | ERROR Alarm ON Duration |
| 6 | ERROR_OFF_MS | 200 | ERROR Alarm OFF Duration |
| 7 | ERROR_REPEAT_COUNT | 3 | ERROR Alarm Repeat Count |
| 8 | PIEZO_IDLE_LEVEL | 1'b0 | PIEZO Inactive Output Level |

### 9.2. Parameter Design Policy

FACT_PIEZO_CTRL은 FACT_TIMER에서 생성한
Clock Enable을 사용한다.

따라서 별도의 CLK_FREQ_HZ Parameter를 사용하지 않는다.

PIEZO_TICK_HZ는 FACT_TIMER의 PIEZO_TICK_HZ 설정과
일치해야 한다.

두 모듈의 PIEZO_TICK_HZ 설정이 일치하지 않으면
실제 알림음 주파수와 지속 시간이 달라질 수 있다.

정확한 주파수 출력을 위해 정수 분주가 가능한
Tone Frequency 설정을 권장한다.

PIEZO_IDLE_LEVEL은 실제 보드의 출력 극성에 따라
설정할 수 있도록 Parameter로 구성한다.

---

## 10. Alarm Specification

### 10.1. Alarm Summary

| Item | DONE Alarm | ERROR Alarm |
|---|---:|---:|
| Trigger | done_pulse | error_pulse |
| Tone Frequency | 1000 Hz | 500 Hz |
| Tone Period | 1 ms | 2 ms |
| Half Period | 500 us | 1 ms |
| ON Duration | 500 ms | 200 ms |
| OFF Duration | Not Applicable | 200 ms |
| Repeat Count | 1 | 3 |
| Total ON Time | 500 ms | 600 ms |
| Total Sequence Duration | 500 ms | 1200 ms |
| Priority | Lower | Higher |

### 10.2. Normal System State

| System State | PIEZO Operation |
|---|---|
| RESET | Silence |
| IDLE | Silence |
| RUN | Silence if no alarm is active |
| STOP | Silence if no alarm is active |
| DONE | DONE Alarm on event |
| ERROR | ERROR Alarm on event |

FACT_PIEZO_CTRL은 System State를 직접 입력받지 않는다.

DONE 및 ERROR 이벤트를 기준으로 알림음을 제어한다.

따라서 RUN 또는 STOP 상태에서의 실제 시스템 동작은
FACT_TOP 통합 검증을 통해 확인해야 한다.

---

## 11. DONE Alarm Specification

### 11.1. DONE Alarm Parameter

| Item | Value |
|---|---:|
| Trigger | done_pulse Rising Edge |
| Tone Frequency | 1000 Hz |
| Tone Period | 1 ms |
| Half Period | 500 us |
| Sound Duration | 500 ms |
| Repeat Count | 1 |
| Half Period Ticks | 5 |
| Duration Ticks | 5000 |

### 11.2. DONE Half Period Calculation

    DONE_HALF_TICKS = PIEZO_TICK_HZ / (2 * DONE_TONE_HZ)

    DONE_HALF_TICKS = 10000 / (2 * 1000)

    DONE_HALF_TICKS = 5

### 11.3. DONE Duration Calculation

    DONE_DURATION_TICKS =
        PIEZO_TICK_HZ * DONE_DURATION_MS / 1000

    DONE_DURATION_TICKS = 10000 * 500 / 1000

    DONE_DURATION_TICKS = 5000

### 11.4. DONE Operation Sequence

1. S_IDLE 상태에서 done_pulse 상승 에지를 검출한다.
2. S_DONE 상태로 전환한다.
3. Tone Counter 및 Duration Counter를 초기화한다.
4. piezo_tick_en을 기준으로 Counter를 증가시킨다.
5. 정상 Tone 구간에서 5 Tick마다 PIEZO를 반전한다.
6. 5000 Tick 도달 시 알림음을 종료한다.
7. PIEZO 출력을 PIEZO_IDLE_LEVEL로 설정한다.
8. S_IDLE 상태로 복귀한다.

### 11.5. DONE Timing Diagram

```text
done_pulse   ______|--|____________________________

                   |<--------- 500 ms -------->|

Alarm        ______|       1000 Hz Tone        |_____

State          IDLE          S_DONE             IDLE
```

### 11.6. DONE Event Policy

- DONE Alarm은 한 번만 출력한다.
- done_pulse가 HIGH로 유지되어도 재시작하지 않는다.
- DONE Alarm 동작 중 새로운 DONE 이벤트는 무시한다.
- DONE Alarm 동작 중 ERROR 이벤트가 발생하면
  DONE Alarm을 종료하고 ERROR Alarm을 시작한다.
- RESET 발생 시 현재 알림음을 종료한다.
- 알림음 종료 후 새로운 DONE 상승 에지를 검출하면
  DONE Alarm을 다시 시작할 수 있다.

---

## 12. ERROR Alarm Specification

### 12.1. ERROR Alarm Parameter

| Item | Value |
|---|---:|
| Trigger | error_pulse Rising Edge |
| Tone Frequency | 500 Hz |
| Tone Period | 2 ms |
| Half Period | 1 ms |
| ON Duration | 200 ms |
| OFF Duration | 200 ms |
| Repeat Count | 3 |
| Half Period Ticks | 10 |
| ON Duration Ticks | 2000 |
| OFF Duration Ticks | 2000 |
| Total ON Time | 600 ms |
| Total OFF Time | 600 ms |
| Total Sequence Duration | 1200 ms |
| Total Sequence Ticks | 12000 |

### 12.2. ERROR Half Period Calculation

    ERROR_HALF_TICKS =
        PIEZO_TICK_HZ / (2 * ERROR_TONE_HZ)

    ERROR_HALF_TICKS = 10000 / (2 * 500)

    ERROR_HALF_TICKS = 10

### 12.3. ERROR ON Duration Calculation

    ERROR_ON_TICKS =
        PIEZO_TICK_HZ * ERROR_ON_MS / 1000

    ERROR_ON_TICKS = 10000 * 200 / 1000

    ERROR_ON_TICKS = 2000

### 12.4. ERROR OFF Duration Calculation

    ERROR_OFF_TICKS =
        PIEZO_TICK_HZ * ERROR_OFF_MS / 1000

    ERROR_OFF_TICKS = 10000 * 200 / 1000

    ERROR_OFF_TICKS = 2000

### 12.5. ERROR Total Duration Calculation

    ERROR_TOTAL_DURATION_MS =
        ERROR_REPEAT_COUNT *
        (ERROR_ON_MS + ERROR_OFF_MS)

    ERROR_TOTAL_DURATION_MS = 3 * (200 + 200)

    ERROR_TOTAL_DURATION_MS = 1200 ms

    ERROR_TOTAL_TICKS =
        ERROR_REPEAT_COUNT *
        (ERROR_ON_TICKS + ERROR_OFF_TICKS)

    ERROR_TOTAL_TICKS = 3 * (2000 + 2000)

    ERROR_TOTAL_TICKS = 12000

### 12.6. ERROR Operation Sequence

1. error_pulse 상승 에지를 검출한다.
2. S_ERROR_ON 상태로 전환한다.
3. Tone Counter 및 Duration Counter를 초기화한다.
4. Repeat Counter를 초기화한다.
5. 정상 Tone 구간에서 10 Tick마다 PIEZO를 반전한다.
6. 2000 Tick 도달 시 S_ERROR_OFF로 전환한다.
7. PIEZO 출력을 PIEZO_IDLE_LEVEL로 설정한다.
8. 2000 Tick 동안 무음 상태를 유지한다.
9. Repeat Counter를 확인한다.
10. 반복 횟수가 남아 있으면 S_ERROR_ON으로 전환한다.
11. 총 3회의 ON/OFF 동작을 수행한다.
12. 마지막 OFF 구간 완료 후 S_IDLE로 복귀한다.

### 12.7. ERROR Timing Diagram

```text
             200ms  200ms  200ms  200ms  200ms  200ms
             |-----|-----|-----|-----|-----|-----|

             +-----+     +-----+     +-----+
Alarm        |500Hz|     |500Hz|     |500Hz|
_____________|     |_____|     |_____|     |________

                #1          #2          #3

             |<----------- 1200 ms ------------>|
```

### 12.8. ERROR Sequence Table

| Sequence | FSM State | Duration | Tick Count |
|---:|---|---:|---:|
| 1 | S_ERROR_ON | 200 ms | 2000 |
| 2 | S_ERROR_OFF | 200 ms | 2000 |
| 3 | S_ERROR_ON | 200 ms | 2000 |
| 4 | S_ERROR_OFF | 200 ms | 2000 |
| 5 | S_ERROR_ON | 200 ms | 2000 |
| 6 | S_ERROR_OFF | 200 ms | 2000 |
| Total | Complete | 1200 ms | 12000 |

ERROR Alarm의 Tone 활성 구간은 총 600 ms이다.

마지막 200 ms OFF 구간을 포함한 전체 FSM 동작
시간의 설계 기준은 1200 ms이다.

### 12.9. ERROR Event Policy

- ERROR Alarm은 DONE Alarm보다 높은 우선순위를 가진다.
- error_pulse가 HIGH로 유지되어도 재시작하지 않는다.
- ERROR Alarm 동작 중 새로운 ERROR 이벤트는 무시한다.
- ERROR Alarm 동작 중 DONE 이벤트는 무시한다.
- 무시한 이벤트는 별도로 저장하거나 예약하지 않는다.
- ERROR Alarm은 총 3회의 ON/OFF 동작을 수행한다.
- 마지막 OFF 구간 완료 후 S_IDLE 상태로 복귀한다.
- RESET 발생 시 현재 ERROR Alarm을 종료한다.

---

## 13. Internal Architecture

FACT_PIEZO_CTRL은 다음 내부 기능으로 구성한다.

```text
+------------------------------------------------+
|                FACT_PIEZO_CTRL                 |
|                                                |
|  +------------------------------------------+  |
|  | Event Edge Detection                     |  |
|  | done_pulse_d / error_pulse_d             |  |
|  +--------------------+---------------------+  |
|                       |                        |
|                       v                        |
|  +------------------------------------------+  |
|  | Event Priority Control                   |  |
|  | RESET > ERROR > DONE                     |  |
|  +--------------------+---------------------+  |
|                       |                        |
|                       v                        |
|  +------------------------------------------+  |
|  | Sound FSM                                |  |
|  | IDLE / DONE / ERROR_ON / ERROR_OFF       |  |
|  +--------------------+---------------------+  |
|                       |                        |
|          +------------+------------+           |
|          |            |            |           |
|          v            v            v           |
|  +------------+ +------------+ +------------+  |
|  | Tone       | | Duration   | | Repeat     |  |
|  | Counter    | | Counter    | | Counter    |  |
|  +------------+ +------------+ +------------+  |
|          |                                     |
|          v                                     |
|  +------------------------------------------+  |
|  | PIEZO Output Register                    |  |
|  +--------------------+---------------------+  |
|                       |                        |
+-----------------------|------------------------+
                        |
                      PIEZO
```

### 13.1. Functional Block Description

| Block | Description |
|---|---|
| Event Edge Detection | DONE / ERROR 상승 에지 검출 |
| Event Priority Control | RESET 및 ERROR 우선 처리 |
| Sound FSM | 알림음 상태 제어 |
| Tone Counter | 출력 주파수 제어 |
| Duration Counter | 알림음 지속 시간 제어 |
| Repeat Counter | ERROR 반복 횟수 제어 |
| Output Register | PIEZO 출력 제어 |

---

## 14. Internal FSM Definition

### 14.1. FSM State Definition

| State Name | Encoding | Description |
|---|---|---|
| S_IDLE | 2'b00 | Silence and Event Wait |
| S_DONE | 2'b01 | DONE Alarm Output |
| S_ERROR_ON | 2'b10 | ERROR Alarm Output |
| S_ERROR_OFF | 2'b11 | ERROR Alarm Silence |

### 14.2. FSM State Description

#### S_IDLE

- PIEZO 무음 상태를 유지한다.
- Tone Counter를 초기화한다.
- Duration Counter를 초기화한다.
- Repeat Counter를 초기화한다.
- DONE 및 ERROR 이벤트를 대기한다.

#### S_DONE

- DONE Alarm을 출력한다.
- Tone Counter를 기준으로 출력값을 반전한다.
- Duration Counter를 기준으로 종료 시간을 제어한다.
- ERROR 이벤트 발생 시 S_ERROR_ON으로 전환한다.

#### S_ERROR_ON

- ERROR Alarm을 출력한다.
- Tone Counter를 기준으로 출력값을 반전한다.
- ON Duration 완료 시 S_ERROR_OFF로 전환한다.

#### S_ERROR_OFF

- PIEZO 무음 상태를 유지한다.
- Tone Counter를 초기화한다.
- OFF Duration을 제어한다.
- 반복 횟수가 남아 있으면 S_ERROR_ON으로 전환한다.
- 모든 반복이 완료되면 S_IDLE로 복귀한다.

### 14.3. State Transition Table

| Current State | Condition | Next State |
|---|---|---|
| S_IDLE | No Event | S_IDLE |
| S_IDLE | DONE Event only | S_DONE |
| S_IDLE | ERROR Event | S_ERROR_ON |
| S_IDLE | DONE and ERROR Event | S_ERROR_ON |
| S_DONE | Duration Not Complete | S_DONE |
| S_DONE | Duration Complete | S_IDLE |
| S_DONE | ERROR Event | S_ERROR_ON |
| S_ERROR_ON | ON Duration Not Complete | S_ERROR_ON |
| S_ERROR_ON | ON Duration Complete | S_ERROR_OFF |
| S_ERROR_OFF | OFF Duration Not Complete | S_ERROR_OFF |
| S_ERROR_OFF | OFF Complete and Repeat Remaining | S_ERROR_ON |
| S_ERROR_OFF | OFF Complete and All Repeats Complete | S_IDLE |
| Any State | Hardware RESET | S_IDLE |
| Any State | Logical RESET | S_IDLE |
| Any State | Invalid Parameter | S_IDLE |

RESET 및 ERROR 우선순위 조건은 일반 상태 전이보다
먼저 처리한다.

### 14.4. FSM State Diagram

```mermaid
stateDiagram-v2
    [*] --> S_IDLE

    S_IDLE --> S_IDLE : No Event
    S_IDLE --> S_DONE : DONE Event
    S_IDLE --> S_ERROR_ON : ERROR Event

    S_DONE --> S_DONE : Duration Running
    S_DONE --> S_IDLE : Duration Complete
    S_DONE --> S_ERROR_ON : ERROR Event

    S_ERROR_ON --> S_ERROR_ON : ON Running
    S_ERROR_ON --> S_ERROR_OFF : ON Complete

    S_ERROR_OFF --> S_ERROR_OFF : OFF Running
    S_ERROR_OFF --> S_ERROR_ON : Repeat Remaining
    S_ERROR_OFF --> S_IDLE : All Repeats Complete

    S_DONE --> S_IDLE : RESET
    S_ERROR_ON --> S_IDLE : RESET
    S_ERROR_OFF --> S_IDLE : RESET
```

---

## 15. Event Edge Detection

### 15.1. Event Detection Register

| Register | Width | Description |
|---|---:|---|
| done_pulse_d | 1-bit | Previous DONE Input |
| error_pulse_d | 1-bit | Previous ERROR Input |

### 15.2. Event Detection Logic

```verilog
assign done_event =
    done_pulse & ~done_pulse_d;

assign error_event =
    error_pulse & ~error_pulse_d;
```

입력 신호의 상승 에지를 검출한다.

입력 신호가 여러 System Clock 동안 HIGH로 유지되어도
새로운 상승 에지가 발생하지 않으면 이벤트를
다시 생성하지 않는다.

### 15.3. Event Detection Timing

| Clock Cycle | Input | Previous Input | Event |
|---:|---:|---:|---:|
| 1 | 0 | 0 | 0 |
| 2 | 1 | 0 | 1 |
| 3 | 1 | 1 | 0 |
| 4 | 1 | 1 | 0 |
| 5 | 0 | 1 | 0 |
| 6 | 0 | 0 | 0 |
| 7 | 1 | 0 | 1 |

표의 Previous Input 및 Event는 해당 Clock 상승 에지
직전의 값을 기준으로 한다.

### 15.4. Event Detection Rules

- 이벤트 검출은 System Clock을 기준으로 수행한다.
- piezo_tick_en과 독립적으로 이벤트를 검출한다.
- 정상적인 동기 입력의 1 Clock Pulse를 처리할 수 있다.
- 입력 신호는 CLK Clock Domain에 동기화되어야 한다.
- 비동기 입력에 대한 별도의 CDC Synchronizer는
  본 모듈에 포함하지 않는다.
- Hardware RESET은 Event Detection Register를 초기화한다.
- Logical RESET 중에도 Event Detection Register는
  입력값을 계속 샘플링한다.

---

## 16. Counter Design

### 16.1. Tone Counter

Tone Counter는 PIEZO 출력 주파수를 제어한다.

    HALF_PERIOD_TICKS = PIEZO_TICK_HZ / (2 * TONE_HZ)

    TONE_COUNTER_LIMIT = HALF_PERIOD_TICKS - 1

| Item | DONE | ERROR |
|---|---:|---:|
| Tone Frequency | 1000 Hz | 500 Hz |
| Half Period Ticks | 5 | 10 |
| Counter Minimum | 0 | 0 |
| Counter Maximum | 4 | 9 |
| Minimum Bit Width | 3-bit | 4-bit |

공통 Tone Counter의 기본 Bit Width는 4-bit이다.

### 16.2. Duration Counter

Duration Counter는 알림음의 지속 시간을 제어한다.

    DURATION_TICKS =
        PIEZO_TICK_HZ * DURATION_MS / 1000

    DURATION_COUNTER_LIMIT = DURATION_TICKS - 1

| Item | Tick Count | Counter Limit | Minimum Width |
|---|---:|---:|---:|
| DONE Duration | 5000 | 4999 | 13-bit |
| ERROR ON Duration | 2000 | 1999 | 11-bit |
| ERROR OFF Duration | 2000 | 1999 | 11-bit |

공통 Duration Counter의 기본 Bit Width는 13-bit이다.

### 16.3. Repeat Counter

Repeat Counter는 ERROR Alarm 반복 횟수를 제어한다.

    REPEAT_COUNTER_LIMIT = ERROR_REPEAT_COUNT - 1

    REPEAT_COUNTER_LIMIT = 3 - 1

    REPEAT_COUNTER_LIMIT = 2

| Item | Value |
|---|---:|
| Repeat Count | 3 |
| Counter Minimum | 0 |
| Counter Maximum | 2 |
| Counter Bit Width | 2-bit |

Repeat Counter는 0부터 시작한다.

| Repeat Counter | ERROR Alarm Sequence |
|---:|---|
| 0 | First ON/OFF Sequence |
| 1 | Second ON/OFF Sequence |
| 2 | Third ON/OFF Sequence |

### 16.4. Counter Width Calculation

Counter Bit Width는 Parameter 설정에 따라
Constant Function을 사용하여 자동으로 계산한다.

    COUNTER_WIDTH = max(1, ceil(log2(COUNT)))

Verilog-2001 호환성을 유지하기 위해
SystemVerilog 전용 문법을 사용하지 않는다.

### 16.5. Counter Summary

| Counter | Default Width | Maximum Count |
|---|---:|---:|
| tone_cnt | 4-bit | 9 |
| duration_cnt | 13-bit | 4999 |
| repeat_cnt | 2-bit | 2 |

Counter는 설정된 종료 조건에서 초기화하거나
다음 FSM 상태로 전환한다.

---

## 17. Constant Function Definition

RTL에서는 Parameter 계산을 위해 다음 Constant
Function을 사용한다.

| Function | Description |
|---|---|
| calc_half_period | Tone Half Period Tick Calculation |
| calc_duration | Alarm Duration Tick Calculation |
| calc_width | Counter Bit Width Calculation |
| max_value | Maximum Value Calculation |

### 17.1. calc_half_period

Tone Frequency에 필요한 Half Period Tick 수를
계산한다.

유효하지 않은 입력값에 대해서는 안전한 계산값을
반환하여 Division by Zero를 방지한다.

### 17.2. calc_duration

알림음의 지속 시간에 필요한 Tick 수를 계산한다.

곱셈 과정에서 64-bit 값을 사용하여 일반적인
32-bit 정수 곱셈의 Overflow 위험을 줄인다.

계산 결과가 0이면 최소 1 Tick으로 설정한다.

### 17.3. calc_width

Counter의 필요한 Bit Width를 계산한다.

최소 Bit Width는 1-bit이다.

### 17.4. max_value

두 계산값 중 큰 값을 반환한다.

공통 Counter의 Bit Width를 결정할 때 사용한다.

---

## 18. Internal Register Definition

### 18.1. Register Summary

| No. | Register | Default Width | Description |
|---:|---|---:|---|
| 1 | sound_state | 2-bit | Sound FSM State |
| 2 | tone_cnt | 4-bit | Tone Frequency Counter |
| 3 | duration_cnt | 13-bit | Alarm Duration Counter |
| 4 | repeat_cnt | 2-bit | ERROR Repeat Counter |
| 5 | done_pulse_d | 1-bit | Previous DONE Input |
| 6 | error_pulse_d | 1-bit | Previous ERROR Input |
| 7 | PIEZO | 1-bit | PIEZO Output Register |
| Total | RTL Register Bits | 24-bit | Default Parameter |

### 18.2. Internal Wire Summary

| Wire | Width | Description |
|---|---:|---|
| done_event | 1-bit | DONE Rising Edge Event |
| error_event | 1-bit | ERROR Rising Edge Event |
| error_active | 1-bit | ERROR Alarm Active |

### 18.3. FPGA Resource Usage

24-bit는 기본 Parameter를 기준으로 계산한
RTL Register의 논리적 Bit 수이다.

실제 FPGA Register 및 Logic Element 사용량은
Quartus Compilation 결과를 통해 확인한다.

FSM Encoding 및 Synthesis Optimization에 따라
실제 FPGA Resource 사용량은 달라질 수 있다.

---

## 19. Event Priority

### 19.1. Priority Definition

| Priority | Condition | Operation |
|---:|---|---|
| 1 | Hardware RESET | Asynchronous Silence |
| 2 | Logical RESET | Synchronous Silence |
| 2 | Invalid Parameter | Synchronous Silence Protection |
| 3 | ERROR Event when not active | Start ERROR Alarm |
| 4 | DONE Event in IDLE | Start DONE Alarm |
| 5 | Normal Operation | Current State Operation |

### 19.2. Event Handling Table

| Current State | DONE Event | ERROR Event |
|---|---|---|
| S_IDLE | Start DONE | Start ERROR |
| S_DONE | Ignore | Preempt DONE |
| S_ERROR_ON | Ignore | Ignore |
| S_ERROR_OFF | Ignore | Ignore |

### 19.3. Simultaneous Event

DONE 및 ERROR 이벤트가 동시에 발생하면
ERROR 이벤트를 우선 처리한다.

S_IDLE 상태에서는 ERROR Alarm을 시작한다.

S_DONE 상태에서는 DONE Alarm을 종료하고
ERROR Alarm을 시작한다.

ERROR Alarm 동작 중에는 현재 ERROR Sequence를
유지한다.

### 19.4. Event Preemption

DONE Alarm 동작 중 ERROR 이벤트가 발생하면
Clock Enable과 관계없이 다음 CLK 상승 에지에서
ERROR Alarm으로 전환한다.

기존 DONE Alarm의 Tone Counter 및 Duration Counter는
초기화한다.

ERROR Alarm의 Repeat Counter도 초기화한다.

### 19.5. Duplicate Event Policy

알림음 출력 중 발생한 중복 이벤트는 현재 상태의
이벤트 처리 정책에 따라 무시한다.

무시된 이벤트는 Queue 또는 Pending Register에
저장하지 않는다.

---

## 20. RESET Policy

### 20.1. Hardware RESET

| Item | Description |
|---|---|
| Signal | RESETN |
| Active Level | LOW |
| RESET Type | Asynchronous |
| Clock Enable Dependency | None |
| Output | PIEZO_IDLE_LEVEL |

RESETN이 LOW가 되면 CLK 상승 에지를 기다리지 않고
알림음 상태 및 관련 Register를 초기화한다.

### 20.2. Hardware RESET Value

| Register | RESET Value |
|---|---|
| sound_state | S_IDLE |
| tone_cnt | 0 |
| duration_cnt | 0 |
| repeat_cnt | 0 |
| done_pulse_d | 0 |
| error_pulse_d | 0 |
| PIEZO | PIEZO_IDLE_LEVEL |

### 20.3. Logical RESET

| Item | Description |
|---|---|
| Signal | cmd_reset |
| Active Level | HIGH |
| RESET Type | Synchronous |
| Clock Enable Dependency | None |
| Output | PIEZO_IDLE_LEVEL |

cmd_reset이 HIGH이면 다음 CLK 상승 에지에서
알림음 상태 및 시간 제어 Counter를 초기화한다.

### 20.4. Logical RESET Value

| Register | RESET Value / Operation |
|---|---|
| sound_state | S_IDLE |
| tone_cnt | 0 |
| duration_cnt | 0 |
| repeat_cnt | 0 |
| done_pulse_d | Continue Input Sampling |
| error_pulse_d | Continue Input Sampling |
| PIEZO | PIEZO_IDLE_LEVEL |

Logical RESET은 Event Edge Detection Register를
강제로 0으로 초기화하지 않는다.

Logical RESET 중 발생한 이벤트는 알림음 제어
로직에서 처리하지 않는다.

Logical RESET 해제 후 새로운 알림음을 시작하려면
정상적인 신규 이벤트 상승 에지가 필요하다.

### 20.5. RESET Priority

Hardware RESET은 모든 알림음 제어 동작보다
높은 우선순위를 가진다.

Logical RESET은 DONE 및 ERROR 이벤트보다
높은 우선순위를 가진다.

---

## 21. Invalid Parameter Protection

### 21.1. Valid Parameter Conditions

다음 조건을 만족해야 정상적인 알림음 출력을
허용한다.

| Parameter | Valid Condition |
|---|---|
| PIEZO_TICK_HZ | Greater than 0 |
| DONE_TONE_HZ | Greater than 0 |
| DONE_TONE_HZ | Less than or equal to PIEZO_TICK_HZ / 2 |
| ERROR_TONE_HZ | Greater than 0 |
| ERROR_TONE_HZ | Less than or equal to PIEZO_TICK_HZ / 2 |
| DONE_DURATION_MS | Greater than 0 |
| ERROR_ON_MS | Greater than 0 |
| ERROR_OFF_MS | Greater than 0 |
| ERROR_REPEAT_COUNT | Greater than 0 |

### 21.2. Invalid Parameter Operation

유효하지 않은 Parameter가 설정되면
PARAM_VALID를 비활성화한다.

다음 CLK 상승 에지에서 아래 상태를 유지하도록
제어한다.

- sound_state = S_IDLE
- tone_cnt = 0
- duration_cnt = 0
- repeat_cnt = 0
- PIEZO = PIEZO_IDLE_LEVEL

### 21.3. Protection Scope

- Division by Zero 방지
- Zero Width Counter 방지
- 유효하지 않은 주파수 설정 보호
- 유효하지 않은 지속 시간 설정 보호
- 유효하지 않은 반복 횟수 설정 보호
- Invalid Parameter 조건에서 무음 유지

### 21.4. Frequency Accuracy

정수 분주가 불가능한 주파수 설정에서는
Half Period Tick 계산 과정의 정수 나눗셈으로 인해
실제 출력 주파수에 오차가 발생할 수 있다.

    ACTUAL_TONE_HZ =
        PIEZO_TICK_HZ / (2 * HALF_PERIOD_TICKS)

기본 DONE 및 ERROR 주파수는 10 kHz Tick에서
정수 분주가 가능하다.

Parameter Validation은 모든 종류의 잘못된 설정을
검출하는 기능을 의미하지 않는다.

FACT_TIMER와의 Tick Frequency 불일치 및 실제 보드의
출력 극성은 별도로 검증해야 한다.

---

## 22. RTL Design Standard

FACT_PIEZO_CTRL은 다음 RTL 설계 규칙을 적용한다.

### 22.1. HDL Rules

- Verilog-2001 사용
- ANSI Style Port Declaration 사용
- Single Clock Domain 사용
- Parameter 기반 설계
- Localparam 기반 FSM Encoding
- Constant Function 기반 Counter Width 계산
- 명시적인 Register Bit Width 사용
- Sequential Logic에 Non-blocking Assignment 사용
- Synthesizable RTL 구조 사용

### 22.2. Prohibited RTL Structure

- Generated Clock
- Gated Clock
- Multiple Driver
- Unintended Latch
- RTL Delay Statement
- SystemVerilog 전용 문법
- Clock Enable을 Clock으로 사용하는 구조

### 22.3. Naming Convention

| Item | Naming Rule | Example |
|---|---|---|
| File | Uppercase | FACT_PIEZO_CTRL.v |
| Module | Uppercase | FACT_PIEZO_CTRL |
| External Clock | Uppercase | CLK |
| External RESET | Uppercase | RESETN |
| External Output | Uppercase | PIEZO |
| Internal Signal | Lowercase | tone_cnt |
| Parameter | Uppercase | DONE_TONE_HZ |
| Localparam | Uppercase | S_IDLE |
| Instance | u_ Prefix | u_dut |

---

## 23. Verification Strategy

### 23.1. Verification Level

| Level | Verification | Status |
|---:|---|---|
| 1 | RTL Source Review | PENDING |
| 2 | ModelSim RTL Compilation | PENDING |
| 3 | ModelSim Testbench Compilation | PENDING |
| 4 | Module Functional Simulation | PENDING |
| 5 | Quartus Compilation | PENDING |
| 6 | FPGA Board Verification | PENDING |
| 7 | FACT_TOP Integration Verification | PENDING |

### 23.2. Verification Method

FACT_PIEZO_CTRL은 Self-checking Testbench를
사용하여 기능을 검증한다.

Testbench는 예상 결과와 실제 DUT 결과를 비교하여
각 Test Case의 PASS 또는 FAIL을 자동으로 출력한다.

### 23.3. Testbench Environment

| Item | Value |
|---|---|
| Testbench | TB_FACT_PIEZO_CTRL |
| DUT | FACT_PIEZO_CTRL |
| HDL | Verilog-2001 |
| Simulator | ModelSim |
| Timescale | 1ns / 1ps |
| System Clock | 50 MHz |
| System Clock Period | 20 ns |
| Input Drive | Negative Clock Edge |
| Output Sampling | Positive Clock Edge + 1 ns |
| Verification Method | Self-checking |
| Required Test Cases | 12 |
| Additional Test Cases | 8 |
| Total Test Cases | 20 |

Hardware RESET의 비동기 동작 검증에서는
Clock Edge 사이에서 RESETN을 변경하여 확인한다.

### 23.4. DUT Instance

| Instance | Description |
|---|---|
| u_dut | Normal Parameter DUT |
| u_invalid_dut | Invalid Parameter DUT |

u_invalid_dut에는 PIEZO_TICK_HZ = 0을 설정하여
Invalid Parameter Protection을 검증한다.

---

## 24. Verification Test Cases

### 24.1. Required Test Cases

| Test Case ID | Test Item | Expected Result | Status |
|---|---|---|---|
| TC-PIEZO-001 | Hardware RESET | Silence and Initialization | PENDING |
| TC-PIEZO-002 | IDLE Silence | Silence | PENDING |
| TC-PIEZO-003 | RUN No Event | Silence | PENDING |
| TC-PIEZO-004 | STOP No Event | Silence | PENDING |
| TC-PIEZO-005 | DONE Event | DONE Alarm Output | PENDING |
| TC-PIEZO-006 | ERROR Event | ERROR Alarm Output | PENDING |
| TC-PIEZO-007 | Held DONE Input | No Restart | PENDING |
| TC-PIEZO-008 | Held ERROR Input | No Restart | PENDING |
| TC-PIEZO-009 | Simultaneous Events | ERROR Priority | PENDING |
| TC-PIEZO-010 | RESET During Sound | Immediate Silence | PENDING |
| TC-PIEZO-011 | Sound Duration | Expected Tick Count | PENDING |
| TC-PIEZO-012 | Sound Frequency | Expected Half Period Ticks | PENDING |

### 24.2. Additional Test Cases

| Test Case ID | Test Item | Expected Result | Status |
|---|---|---|---|
| TC-PIEZO-013 | Logical RESET | Silence and Initialization | PENDING |
| TC-PIEZO-014 | ERROR Repeat Count | Exactly 3 Repetitions | PENDING |
| TC-PIEZO-015 | ERROR ON/OFF Timing | 2000 Ticks Each | PENDING |
| TC-PIEZO-016 | ERROR During DONE | ERROR Preemption | PENDING |
| TC-PIEZO-017 | DONE During ERROR | DONE Event Ignored | PENDING |
| TC-PIEZO-018 | Event Without Tick | Event Detected | PENDING |
| TC-PIEZO-019 | Invalid Parameter | Silence Protection | PENDING |
| TC-PIEZO-020 | New Event After Completion | New Alarm Output | PENDING |

TC-PIEZO-013부터 TC-PIEZO-020까지는 현재 RTL의
구현 기능을 검증하기 위해 추가한 모듈 단위
Test Case이다.

### 24.3. Verification Coverage Limitation

FACT_PIEZO_CTRL은 System State 입력을 사용하지 않는다.

따라서 RUN 및 STOP 검증은 단독 모듈 Testbench에서
이벤트가 없는 조건으로 모사한다.

실제 System State에 따른 알림음 동작은
FACT_TOP Integration Verification에서 확인한다.

Invalid Parameter Test는 현재 PIEZO_TICK_HZ = 0
조건을 대상으로 한다.

모든 Invalid Parameter 조합을 검증한 것은 아니다.

---

## 25. Simulation Acceleration Policy

### 25.1. Purpose

실제 50 MHz System Clock과 10 kHz Clock Enable을
사용하여 모든 Test Case를 검증하면 Simulation
실행 시간이 증가한다.

따라서 모듈 단위 검증에서는 Clock Enable의
입력 간격을 줄이는 가속 Simulation 방식을 사용한다.

### 25.2. Simulation Configuration

| Item | FPGA Operation | Accelerated Simulation |
|---|---:|---:|
| System Clock | 50 MHz | 50 MHz |
| System Clock Period | 20 ns | 20 ns |
| PIEZO Tick Interval | 5000 Clocks | 4 Clocks |
| PIEZO Tick Period | 100 us | 80 ns |
| DONE Half Period Ticks | 5 | 5 |
| ERROR Half Period Ticks | 10 | 10 |
| DONE Duration Ticks | 5000 | 5000 |
| ERROR ON Ticks | 2000 | 2000 |
| ERROR OFF Ticks | 2000 | 2000 |
| ERROR Repeat Count | 3 | 3 |
| ERROR Total Ticks | 12000 | 12000 |

Simulation의 4 Clock 간격은 send_tick Task를
연속 호출하는 구간을 기준으로 한다.

이벤트 입력 및 RESET 처리 구간에서는 Tick 간격이
달라질 수 있다.

### 25.3. Simulation Rules

- DUT Parameter는 실제 FPGA 설정값과 동일하게 유지한다.
- System Clock은 50 MHz로 유지한다.
- Clock Enable 입력 간격만 단축한다.
- Tone Counter의 Tick 수를 검증한다.
- Duration Counter의 Tick 수를 검증한다.
- ERROR 반복 횟수를 검증한다.
- FSM 상태 전이를 검증한다.

### 25.4. Simulation Limitation

가속 Simulation Waveform의 물리적인 시간 및
주파수는 실제 FPGA 동작값과 다르다.

가속 Simulation은 Tick 기반 기능 검증을 목적으로 한다.

실제 100 us Clock Enable 간격과 실제 알림음 주파수,
지속 시간은 FACT_TIMER 연동 검증 또는 실제 FPGA
Board Verification에서 확인해야 한다.

이벤트 검출 시점과 첫 Clock Enable 발생 시점의
위상 차이로 인해 이벤트 기준 실제 지속 시간은
설정된 명목 시간과 1 Tick 미만의 차이가 발생할 수 있다.

---

## 26. ModelSim Simulation Procedure

### 26.1. Simulation Files

| File | Description |
|---|---|
| FACT_PIEZO_CTRL.v | RTL Source |
| TB_FACT_PIEZO_CTRL.v | Self-checking Testbench |
| run_FACT_PIEZO_CTRL.do | Simulation Script |

### 26.2. Simulation Script Function

run_FACT_PIEZO_CTRL.do는 다음 작업을 수행하도록
구성한다.

1. 기존 Simulation 종료
2. Source File Path 확인
3. Work Library 생성
4. Work Library Mapping
5. RTL Compilation
6. Testbench Compilation
7. Simulation Loading
8. Waveform Signal 등록
9. Self-checking Testbench 실행
10. Transcript Log 저장

### 26.3. ModelSim Execution

ModelSim Transcript에서 다음 명령어를 실행한다.

먼저 FACT 프로젝트의 simulation/peripheral 폴더로
이동한다.

```tcl
cd <FACT_PROJECT_ROOT>/simulation/peripheral
```

Simulation Script를 실행한다.

```tcl
do run_FACT_PIEZO_CTRL.do
```

FACT_PROJECT_ROOT는 개발자 PC의 실제 프로젝트
경로로 변경한다.

### 26.4. Manual Compilation

Simulation Script 실행에 문제가 발생하면
simulation/peripheral 폴더에서 다음 명령어를
사용하여 수동으로 검증할 수 있다.

```tcl
vlib work_piezo

vmap work work_piezo

vlog -work work ../../rtl/peripheral/FACT_PIEZO_CTRL.v

vlog -work work TB_FACT_PIEZO_CTRL.v

vsim -t 1ps -voptargs=+acc work.TB_FACT_PIEZO_CTRL

onfinish stop

add wave -r sim:/TB_FACT_PIEZO_CTRL/*

run -all
```

이미 Work Library가 존재하는 경우에는 vlib 실행을
생략할 수 있다.

ModelSim 버전에 따라 일부 옵션의 호환성을
확인해야 한다.

---

## 27. Waveform Verification

### 27.1. System Signal

| Signal | Verification |
|---|---|
| CLK | System Clock |
| RESETN | Hardware RESET |
| cmd_reset | Logical RESET |

### 27.2. Event Signal

| Signal | Verification |
|---|---|
| done_pulse | DONE Input |
| error_pulse | ERROR Input |
| piezo_tick_en | Clock Enable |

### 27.3. Event Detection Signal

| Signal | Verification |
|---|---|
| done_pulse_d | Previous DONE Input |
| error_pulse_d | Previous ERROR Input |
| done_event | DONE Rising Edge |
| error_event | ERROR Rising Edge |
| error_active | ERROR Active State |

### 27.4. FSM Signal

| Signal | Verification |
|---|---|
| sound_state | Sound FSM Transition |

### 27.5. Counter Signal

| Signal | Verification |
|---|---|
| tone_cnt | Tone Half Period |
| duration_cnt | Alarm Duration |
| repeat_cnt | ERROR Repeat Count |

### 27.6. Output Signal

| Signal | Verification |
|---|---|
| PIEZO | Normal Alarm Output |
| invalid_piezo | Invalid Parameter Protection |

### 27.7. Test Result Signal

| Signal | Verification |
|---|---|
| test_count | Total Test Count |
| pass_count | PASS Count |
| fail_count | FAIL Count |
| test_ok | Individual Test Result |

---

## 28. Expected Simulation Result

모든 Test Case가 정상적으로 동작하면 다음과 같은
검증 결과가 출력되어야 한다.

```text
========================================
 FACT_PIEZO_CTRL TEST SUMMARY
========================================

 TOTAL TEST CASES : 20
 PASS             : 20
 FAIL             : 0
 FINAL RESULT     : PASS

========================================
```

위 내용은 예상 결과이며 실제 검증 결과가 아니다.

실제 Simulation 실행 전까지 Verification Status는
PENDING으로 유지한다.

### 28.1. Simulation Acceptance Criteria

| Item | Acceptance Criteria |
|---|---:|
| RTL Compilation Error | 0 |
| Testbench Compilation Error | 0 |
| Simulation Error | 0 |
| Total Test Cases | 20 |
| PASS Count | 20 |
| FAIL Count | 0 |
| Simulation Timeout | None |
| FINAL RESULT | PASS |

Compilation Warning이 발생한 경우 해당 Warning의
원인 및 설계 영향을 검토해야 한다.

### 28.2. Actual Simulation Result

| Item | Actual Result |
|---|---|
| Simulation Date | TBD |
| Simulator Version | TBD |
| RTL Commit ID | TBD |
| Testbench Commit ID | TBD |
| RTL Compilation | PENDING |
| Testbench Compilation | PENDING |
| Total Test Cases Executed | TBD |
| PASS Count | TBD |
| FAIL Count | TBD |
| FINAL RESULT | PENDING |

---

## 29. Simulation Result Management

### 29.1. Result Directory

```text
FACT/
└── test_results/
    └── developer_b/
        └── FACT_PIEZO_CTRL_ModelSim.log
```

### 29.2. Verification Evidence

Simulation 검증 완료 후 다음 결과를 관리한다.

- ModelSim Compilation Result
- ModelSim Transcript
- Test Case PASS / FAIL Result
- DONE Alarm Waveform
- ERROR Alarm Waveform
- RESET Waveform
- ERROR Priority Waveform
- Final Verification Summary
- RTL 및 Testbench Commit ID

### 29.3. Result Policy

실제 실행 결과가 없는 Test Case는 PASS로
기록하지 않는다.

실제 실행 결과를 기준으로 다음 상태를 관리한다.

| Status | Description |
|---|---|
| PENDING | Not Executed |
| PASS | Expected Result Matched |
| FAIL | Expected Result Not Matched |
| BLOCKED | Verification Cannot Proceed |

---

## 30. FPGA Board Verification Plan

### 30.1. Target Environment

| Item | Value |
|---|---|
| Target Board | HBE-Combo III |
| System Clock | 50 MHz |
| Synthesis Tool | Quartus II 13.0.1 SP1 |
| Test Top | FACT_PIEZO_CTRL_TEST_TOP.v |
| Verification Status | PENDING |

### 30.2. Test Top Function

FPGA Board Verification을 위해 독립적인
FACT_PIEZO_CTRL_TEST_TOP 모듈을 작성할 예정이다.

Test Top은 다음 기능을 제공하도록 설계한다.

- System Clock Input
- Hardware RESET Input
- Logical RESET Test
- DONE Event Generation
- ERROR Event Generation
- FACT_TIMER Instance
- FACT_PIEZO_CTRL Instance
- PIEZO Output
- LED Debug Output

실제 입력 장치 및 LED Debug Signal의 할당은
Test Top 설계 단계에서 확정한다.

### 30.3. Planned Board Test Cases

다음 HW Test Case ID는 모듈 보드 검증을 위해
제안한 항목이며 최종 Test Top 설계 시 확정한다.

| Test Case ID | Test Item | Expected Result | Status |
|---|---|---|---|
| HW-PIEZO-001 | Hardware RESET | Silence | PENDING |
| HW-PIEZO-002 | RESET Release | Silence | PENDING |
| HW-PIEZO-003 | DONE Event | 1000 Hz / 500 ms | PENDING |
| HW-PIEZO-004 | ERROR Event | 500 Hz / 3 Repetitions | PENDING |
| HW-PIEZO-005 | ERROR Priority | ERROR Preempts DONE | PENDING |
| HW-PIEZO-006 | Logical RESET | Silence | PENDING |
| HW-PIEZO-007 | Held DONE Input | No Restart | PENDING |
| HW-PIEZO-008 | Held ERROR Input | No Restart | PENDING |
| HW-PIEZO-009 | Actual Tone Frequency | Expected Frequency | PENDING |
| HW-PIEZO-010 | Actual Alarm Duration | Expected Duration | PENDING |

### 30.4. Measurement Requirement

DONE 및 ERROR 알림음의 구분 여부는 청각으로
기능을 확인할 수 있다.

정확한 출력 주파수 및 지속 시간은 Oscilloscope,
Logic Analyzer 또는 적절한 측정 장비를 사용하여
확인하는 것을 권장한다.

---

## 31. Pin Assignment

### 31.1. Planned Pin Assignment

| Signal | Direction | FPGA Pin | Status |
|---|---|---|---|
| CLK | Input | TBD | PENDING |
| RESETN | Input | TBD | PENDING |
| PIEZO | Output | TBD | PENDING |

추가 입력 장치 및 LED Debug Output은 Test Top
설계 단계에서 확정한다.

### 31.2. Pin Assignment Policy

FPGA Pin 번호는 HBE-Combo III Board Manual 및
기존 검증된 Pin Assignment를 기준으로 설정한다.

확인되지 않은 FPGA Pin 번호를 임의로 설정하지 않는다.

PIEZO 출력 극성 및 I/O Standard도 실제 보드의
회로 구성에 따라 확인한다.

---

## 32. Timing Constraint

### 32.1. System Clock Constraint

50 MHz System Clock의 Period는 20 ns이다.

예상 SDC 설정은 다음과 같다.

```tcl
create_clock -name CLK -period 20.000 [get_ports {CLK}]
```

실제 SDC 적용 시 Test Top의 Clock Port 이름과
일치하는지 확인한다.

### 32.2. Clock Enable Constraint

piezo_tick_en은 별도의 Clock이 아니다.

따라서 piezo_tick_en에 대한 Generated Clock
Constraint를 정의하지 않는다.

### 32.3. Timing Verification

| Item | Result |
|---|---|
| System Clock Constraint | PENDING |
| Setup Timing | PENDING |
| Hold Timing | PENDING |
| Unconstrained Path Review | PENDING |
| Timing Analysis Result | PENDING |

---

## 33. System Integration Plan

FACT_PIEZO_CTRL은 향후 FACT_TOP에 연결한다.

### 33.1. Integration Connection Example

```verilog
FACT_PIEZO_CTRL #(

    .PIEZO_TICK_HZ      (10000),

    .DONE_TONE_HZ       (1000),
    .DONE_DURATION_MS   (500),

    .ERROR_TONE_HZ      (500),
    .ERROR_ON_MS        (200),
    .ERROR_OFF_MS       (200),
    .ERROR_REPEAT_COUNT (3),

    .PIEZO_IDLE_LEVEL   (1'b0)

) u_fact_piezo_ctrl (

    .CLK           (CLK),
    .RESETN        (RESETN),

    .cmd_reset     (cmd_reset),
    .piezo_tick_en (piezo_tick_en),

    .done_pulse    (done_pulse),
    .error_pulse   (error_pulse),

    .PIEZO         (PIEZO)

);
```

### 33.2. Integration Requirements

- FACT_TIMER와 PIEZO_TICK_HZ 설정을 일치시킨다.
- FACT_FSM의 DONE 및 ERROR 이벤트를 연결한다.
- 동일한 System Clock Domain을 사용한다.
- Hardware RESET 연결을 확인한다.
- Logical RESET 연결을 확인한다.
- 실제 PIEZO 출력 극성을 확인한다.
- FACT_TOP 통합 Testbench를 통해 동작을 검증한다.

상기 Instance는 연결 예시이며 실제 FACT_TOP의
신호명 및 RESET 구조에 맞추어 적용한다.

---

## 34. GitHub Management

### 34.1. Repository Policy

| Item | Value |
|---|---|
| Repository | FACT |
| Development Branch | main |
| Module Owner | Developer B |
| Source Directory | rtl/peripheral |
| Simulation Directory | simulation/peripheral |

### 34.2. Source File Management

GitHub에는 다음 개발 파일을 관리한다.

- RTL Source
- Testbench Source
- ModelSim Simulation Script
- Design Specification
- FPGA Test Top
- Verification Result Document
- 필요한 검증 결과 및 설정 파일

ModelSim Work Library 및 임시 Simulation 파일은
프로젝트의 Git 관리 정책에 따라 제외한다.

### 34.3. Git Commit History

| Commit ID | Description |
|---|---|
| 216b4de | Add README for FACT_PIEZO_CTRL module |
| feded68 | Set CLK_FREQ_HZ parameter to 50 MHz |
| 6f02548 | Add FACT_PIEZO_CTRL module for alarm control |
| TBD | Add FACT_PIEZO_CTRL self-checking testbench |
| TBD | Add FACT_PIEZO_CTRL ModelSim simulation script |
| TBD | Update FACT_PIEZO_CTRL design specification V1.1 |

TBD Commit ID는 실제 Git Commit 이력을 확인한 후
갱신한다.

### 34.4. Synchronization Policy

공동 개발자의 변경 사항을 유지하기 위해
Git Push 이전에 Remote 변경 사항을 확인한다.

충돌이 발생하면 강제 Push를 수행하지 않는다.

의도하지 않은 파일이 함께 등록되지 않도록
Git Add 대상 파일을 명시한다.

---

## 35. Development Status

| STEP | Development Item | Status |
|---:|---|---|
| 01 | README Design Specification | UPDATED V1.1 |
| 02 | README GitHub Synchronization | UPDATE REQUIRED |
| 03 | RTL Interface and Timer Review | COMPLETE |
| 04-1 | FACT_PIEZO_CTRL.v Implementation | COMPLETE |
| 04-2 | RTL GitHub Synchronization | COMPLETE |
| 05-1 | TB_FACT_PIEZO_CTRL.v Implementation | COMPLETE |
| 05-2 | Testbench GitHub Synchronization | COMPLETE |
| 06 | run_FACT_PIEZO_CTRL.do Implementation | IN_PROGRESS |
| 07 | ModelSim Simulation | PENDING |
| 08 | FACT_PIEZO_CTRL_TEST_TOP.v Implementation | PLANNED |
| 09 | Pin Assignment | PLANNED |
| 10 | Timing Constraint | PLANNED |
| 11 | Quartus Compilation | PENDING |
| 12 | FPGA Board Verification | PENDING |
| 13 | Verification Result Document | PLANNED |
| 14 | Final GitHub Release | PENDING |

### 35.1. Status Definition

| Status | Description |
|---|---|
| PLANNED | Development Planned |
| IN_PROGRESS | Development in Progress |
| COMPLETE | Implementation or Assigned Task Complete |
| UPDATED | Document Updated |
| UPDATE REQUIRED | Additional Update Required |
| PENDING | Verification Not Executed |
| PASS | Verification Passed |
| FAIL | Verification Failed |
| BLOCKED | Development or Verification Blocked |

COMPLETE는 해당 개발 작업의 완료를 의미하며
기능 검증 PASS를 의미하지 않는다.

---

## 36. Open Issues and TBD

| ID | Item | Current Setting | Status |
|---|---|---|---|
| TBD-01 | PIEZO Idle Level | 1'b0 | Board Verification Required |
| TBD-02 | PIEZO Pin Assignment | TBD | PENDING |
| TBD-03 | ModelSim Compatibility | Target Environment | PENDING |
| TBD-04 | Quartus Compilation | Not Verified | PENDING |
| TBD-05 | Actual DONE Frequency | 1000 Hz Target | PENDING |
| TBD-06 | Actual ERROR Frequency | 500 Hz Target | PENDING |
| TBD-07 | Actual DONE Duration | 500 ms Target | PENDING |
| TBD-08 | Actual ERROR Sequence Duration | 1200 ms Target | PENDING |
| TBD-09 | FPGA Resource Usage | TBD | PENDING |
| TBD-10 | System Integration | FACT_TOP | PENDING |
| TBD-11 | ModelSim Verification Result | TBD | PENDING |
| TBD-12 | FPGA Board Verification Result | TBD | PENDING |
| TBD-13 | Final OFF Interval Policy | Included in RTL | Review Required |
| TBD-14 | Duplicate Event Policy | Ignore during active alarm | Review Required |
| TBD-15 | Testbench Coverage Extension | Additional Boundary Cases | Review Required |

Open Issue는 실제 검증 결과 및 개발자 간 합의에
따라 갱신한다.

---

## 37. Completion Criteria

FACT_PIEZO_CTRL의 최종 개발 완료 조건은 다음과 같다.

### 37.1. Design Completion

- RTL Interface Definition 확인
- RTL Design Standard 준수
- README 및 RTL 설계 내용 일치
- RTL Source 작성 완료
- Testbench Source 작성 완료
- Simulation Script 작성 완료

### 37.2. Simulation Completion

- RTL Compilation 완료
- Testbench Compilation 완료
- 필수 Test Case 검증 완료
- 추가 Test Case 검증 완료
- FAIL Count = 0
- FINAL RESULT = PASS
- Simulation 결과 저장 완료

### 37.3. FPGA Verification Completion

- FPGA Test Top 작성 완료
- Pin Assignment 확인
- Timing Constraint 적용
- Quartus Compilation 완료
- Timing Analysis 검토 완료
- DONE Alarm 실제 보드 검증
- ERROR Alarm 실제 보드 검증
- Hardware RESET 검증
- Logical RESET 검증
- ERROR Priority 검증

### 37.4. Final Release Completion

- Verification Result 문서 작성
- Open Issue 검토 및 처리
- GitHub와 Local PC 동기화
- 최종 Commit ID 기록
- 개발 결과 공유

실제 검증 결과가 확보되지 않은 상태에서는
최종 검증 완료 또는 PASS 상태로 처리하지 않는다.

---

## 38. Revision History

| Version | Date | Author | Description |
|---|---|---|---|
| V1.0 | 2026.12.07 | Developer B | Initial Design Specification |
| V1.1 | 2026.12.07 | Developer B | Updated Specification Based on RTL and Testbench Implementation |

### 38.1. V1.0

- Initial PIEZO Controller Design Specification
- Initial Module Function Definition
- Initial Alarm Specification
- Initial Verification Plan

### 38.2. V1.1

- Updated System Clock Frequency to 50 MHz.
- Updated PIEZO Tick Frequency to 10 kHz.
- Updated DONE Alarm Specification.
- Updated ERROR Alarm Frequency to 500 Hz.
- Updated ERROR ON Duration to 200 ms.
- Updated ERROR OFF Duration to 200 ms.
- Updated ERROR Repeat Count to 3.
- Updated ERROR Total Sequence Duration to 1200 ms.
- Updated Internal FSM to 4 States.
- Added Logical RESET Specification.
- Added Event Edge Detection Policy.
- Added ERROR Preemption Policy.
- Added Duplicate Event Handling Policy.
- Added Parameter-based Counter Width Calculation.
- Added Constant Function Definition.
- Added Invalid Parameter Protection.
- Added Internal Register Definition.
- Added Additional Verification Test Cases.
- Updated Total Test Cases to 20.
- Added Simulation Acceleration Policy.
- Added ModelSim Simulation Procedure.
- Added Waveform Verification Signal Definition.
- Added FPGA Board Verification Plan.
- Added System Integration Example.
- Updated Development Status.
- Updated Open Issues and TBD.
- Added Final Completion Criteria.

---

## 39. Final Summary

FACT_PIEZO_CTRL은 F.A.C.T. 시스템의 생산 완료 및
오류 발생 이벤트를 구분된 알림음으로 전달하는
PIEZO 제어 RTL 모듈이다.

DONE Alarm은 1000 Hz 주파수로 500 ms 동안
출력하도록 설계한다.

ERROR Alarm은 500 Hz 주파수로 200 ms ON 및
200 ms OFF 동작을 총 3회 반복하도록 설계한다.

ERROR Alarm은 DONE Alarm보다 높은 우선순위를
가진다.

FACT_TIMER의 10 kHz Clock Enable을 사용하여
알림음 주파수 및 지속 시간을 제어한다.

본 모듈은 Verilog-2001 기반으로 구현하며
Quartus II 및 ModelSim 환경을 대상으로 한다.

현재 RTL 및 Self-checking Testbench 작성이
완료된 상태이다.

ModelSim Simulation, Quartus Compilation,
FPGA Board Verification 및 System Integration
Verification은 실제 검증 결과에 따라 완료 처리한다.

---

**Project:** F.A.C.T.

**Module ID:** B-05

**Module:** FACT_PIEZO_CTRL

**Document Version:** V1.1

**Developer:** Developer B

**Implementation Status:** COMPLETE

**Verification Status:** PENDING

---

End of Document
