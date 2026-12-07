# F.A.C.T. V1.0 — FACT_PIEZO_CTRL

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

---

## 1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Project | F.A.C.T. |
| Project Version | V1.0 |
| Module ID | B-05 |
| Module Name | FACT_PIEZO_CTRL |
| RTL File | FACT_PIEZO_CTRL.v |
| Document Version | V1.0 |
| Developer | Developer B |
| Date | 2026.12.07 |
| FPGA Board | HBE-Combo III |
| RTL Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim |
| Design Language | Verilog-2001 HDL |
| System Clock | 50 MHz (Board B 기준) |
| Git Branch | main |
| Development Status | IN_PROGRESS |
| Verification Status | PENDING |
| Document Status | 공동 검토 예정 |

---

## 2. 모듈 개발 목적

FACT_PIEZO_CTRL은 F.A.C.T. 시스템의 생산 완료 및 오류 발생을 사용자에게 청각적으로 전달하기 위한 주변장치 제어 RTL 모듈이다.

FACT_FSM에서 생성하는 완료 및 오류 이벤트를 입력받아 HBE-Combo III 보드의 PIEZO 장치를 제어한다.

### 2.1. 주요 개발 목표

- 생산 완료 알림음 출력
- 시스템 오류 알림음 출력
- 완료 및 오류 알림음 구분
- 이벤트 기반 알림음 제어
- 알림음 주파수 제어
- 알림음 지속 시간 제어
- ERROR 이벤트 우선 처리
- Hardware RESET 시 무음 처리
- Clock Enable 기반 RTL 설계
- 독립적인 모듈 검증
- FACT_TOP 통합 지원

---

## 3. 시스템 내 모듈 위치

### 3.1. Level 0 — System Architecture

```mermaid
flowchart TD
    FSM["FACT_FSM"]
    TIMER["FACT_TIMER"]
    PIEZO["FACT_PIEZO_CTRL"]
    DEVICE["HBE-Combo III PIEZO"]

    FSM -->|done_pulse| PIEZO
    FSM -->|error_pulse| PIEZO
    TIMER -->|piezo_tick_en| PIEZO
    PIEZO -->|PIEZO| DEVICE
```

### 3.2. Level 1 — Internal Architecture

```mermaid
flowchart TD
    DONE["done_pulse"]
    ERROR["error_pulse"]
    TICK["piezo_tick_en"]
    RESET["RESETN"]

    EVENT["Event Control"]
    FSM["Sound State Machine"]
    DURATION["Duration Counter"]
    TONE["Tone Generator"]
    OUT["PIEZO Output"]

    DONE --> EVENT
    ERROR --> EVENT

    EVENT --> FSM

    FSM --> DURATION
    FSM --> TONE

    TICK --> DURATION
    TICK --> TONE

    RESET --> FSM
    RESET --> DURATION
    RESET --> TONE

    DURATION -->|Duration Complete| FSM
    TONE --> OUT
```

위 구성도는 기능적 설계 구조이다.

실제 Tone Generator 및 Duration Counter의 Clock Enable 연결 방식은 FACT_TIMER의 Enable 주기를 확인한 후 확정한다.

---

## 4. RTL Interface

### 4.1. Module Name

```verilog
FACT_PIEZO_CTRL
```

### 4.2. Input Port 설계 초안

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1-bit | System Clock |
| RESETN | Input | 1-bit | Active Low Hardware RESET |
| piezo_tick_en | Input | 1-bit | PIEZO Timing Enable |
| done_pulse | Input | 1-bit | 생산 완료 이벤트 |
| error_pulse | Input | 1-bit | 시스템 오류 이벤트 |

### 4.3. Output Port 설계 초안

| Port | Direction | Width | Description |
|---|---|---:|---|
| PIEZO | Output | 1-bit | PIEZO 구동 출력 |

### 4.4. Interface 연결 관계

| Signal | Source | Destination |
|---|---|---|
| CLK | System Clock | FACT_PIEZO_CTRL |
| RESETN | System RESET | FACT_PIEZO_CTRL |
| piezo_tick_en | FACT_TIMER | FACT_PIEZO_CTRL |
| done_pulse | FACT_FSM | FACT_PIEZO_CTRL |
| error_pulse | FACT_FSM | FACT_PIEZO_CTRL |
| PIEZO | FACT_PIEZO_CTRL | FPGA Board |

최종 Port 이름, 방향 및 데이터 폭은 FACT_09_RTL_Interface_Definition.md의 정의를 우선 적용한다.

---

## 5. Parameter 설계

### 5.1. Parameter 제안값

| Parameter | Proposed Value | Unit | Description |
|---|---:|---|---|
| CLK_FREQ_HZ | 50000000 | Hz | System Clock Frequency |
| DONE_TONE_HZ | 1000 | Hz | 완료 알림음 주파수 |
| ERROR_TONE_HZ | 2000 | Hz | 오류 알림음 주파수 |
| DONE_DURATION_MS | 500 | ms | 완료 알림음 지속 시간 |
| ERROR_DURATION_MS | 1000 | ms | 오류 알림음 지속 시간 |

### 5.2. Parameter 설계 원칙

- 알림음 주파수는 Parameter로 관리한다.
- 알림음 지속 시간은 Parameter로 관리한다.
- Simulation용 Parameter 변경을 지원한다.
- 실제 보드용 Parameter와 Simulation용 Parameter를 구분한다.
- 불필요한 Magic Number 사용을 방지한다.
- Counter Bit Width는 최대 Counter 값을 표현할 수 있도록 설정한다.
- 0으로 나누는 연산 및 유효하지 않은 Parameter 설정을 방지한다.

위 Parameter 이름 및 값은 설계 제안이며 공동 검토 후 확정한다.

---

## 6. 알림음 동작 정책

### 6.1. System Event

| System State / Event | PIEZO Operation |
|---|---|
| IDLE | 무음 |
| RUN | 무음 |
| STOP | 무음 |
| DONE Event | 완료 알림음 출력 |
| ERROR Event | 오류 알림음 출력 |
| Hardware RESET | 즉시 무음 |

IDLE, RUN 및 STOP 상태는 새로운 알림음을 발생시키지 않는다.

FACT_PIEZO_CTRL은 시스템 상태 자체가 아닌 이벤트 Pulse를 기준으로 동작한다.

### 6.2. DONE 알림음

| Item | Value |
|---|---|
| Trigger | done_pulse |
| Frequency | 1000 Hz |
| Duration | 500 ms |
| Repeat | 1회 |
| Waveform | Square Wave |
| Duty Cycle | 약 50% |
| Priority | 2 |

### 6.3. ERROR 알림음

| Item | Value |
|---|---|
| Trigger | error_pulse |
| Frequency | 2000 Hz |
| Duration | 1000 ms |
| Repeat | 1회 |
| Waveform | Square Wave |
| Duty Cycle | 약 50% |
| Priority | 1 |

### 6.4. 알림음 비교

```text
DONE Event

          |<------ 500 ms ------>|

PIEZO     |     1000 Hz Tone     |
__________|~~~~~~~~~~~~~~~~~~~~~~|__________


ERROR Event

          |<----------- 1000 ms ----------->|

PIEZO     |           2000 Hz Tone          |
__________|~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~|__________
```

위 파형은 알림음 출력 구간을 표현한 개념도이다.

### 6.5. 알림음 우선순위

| Priority | Event | Operation |
|---:|---|---|
| 1 | Hardware RESET | 모든 알림음 종료 |
| 2 | error_pulse | 오류 알림음 출력 |
| 3 | done_pulse | 완료 알림음 출력 |
| 4 | Normal Operation | 현재 동작 유지 또는 종료 |

### 6.6. 중복 이벤트 처리 정책

다음 정책을 V1.0 설계 초안으로 적용한다.

| Current Sound | Input Event | Expected Operation |
|---|---|---|
| IDLE | DONE | DONE 알림 시작 |
| IDLE | ERROR | ERROR 알림 시작 |
| IDLE | DONE + ERROR | ERROR 알림 시작 |
| DONE | DONE | 현재 알림 유지 |
| DONE | ERROR | DONE 종료 후 ERROR 시작 |
| ERROR | DONE | DONE 이벤트 무시 |
| ERROR | ERROR | 현재 알림 유지 |
| Any | Hardware RESET | 즉시 무음 |

DONE 및 ERROR 상태가 유지되는 동안 새로운 이벤트가 발생하지 않으면 알림음을 재시작하지 않는다.

---

## 7. Internal FSM 설계

### 7.1. State Definition

| State | Encoding | Description |
|---|---|---|
| S_IDLE | 2'b00 | 이벤트 입력 대기 |
| S_DONE | 2'b01 | 완료 알림음 출력 |
| S_ERROR | 2'b10 | 오류 알림음 출력 |
| Reserved | 2'b11 | 비정상 상태 |

### 7.2. State Diagram

```mermaid
stateDiagram-v2
    [*] --> S_IDLE

    S_IDLE --> S_DONE : done_pulse
    S_IDLE --> S_ERROR : error_pulse

    S_DONE --> S_DONE : Sound Active
    S_DONE --> S_ERROR : error_pulse
    S_DONE --> S_IDLE : Duration Complete

    S_ERROR --> S_ERROR : Sound Active
    S_ERROR --> S_IDLE : Duration Complete

    S_DONE --> S_IDLE : RESET
    S_ERROR --> S_IDLE : RESET
```

### 7.3. FSM 설계 원칙

- 시스템 FACT_FSM과 독립적으로 동작한다.
- Hardware RESET 시 S_IDLE로 초기화한다.
- 이벤트 Pulse는 시스템 Clock 기준으로 검출한다.
- 이벤트 입력을 Clock Enable 조건으로 제한하지 않는다.
- ERROR 이벤트는 DONE 이벤트보다 우선 처리한다.
- 알림음 출력 시간이 종료되면 S_IDLE로 복귀한다.
- 비정상 상태에서는 안전하게 S_IDLE로 복귀한다.
- 비정상 상태의 PIEZO 출력은 무음으로 처리한다.

---

## 8. Timing 설계

### 8.1. System Clock

```text
CLK_FREQ_HZ = 50,000,000 Hz

Clock Period = 20 ns
```

모든 순차논리는 공통 System Clock의 Rising Edge를 사용한다.

### 8.2. Tone Frequency 계산

System Clock을 직접 기준으로 사용하는 경우:

```text
HALF_PERIOD_COUNT =
    CLK_FREQ_HZ / (2 × TONE_FREQ_HZ)
```

DONE Tone:

```text
HALF_PERIOD_COUNT =
    50,000,000 / (2 × 1,000)

HALF_PERIOD_COUNT = 25,000
```

ERROR Tone:

```text
HALF_PERIOD_COUNT =
    50,000,000 / (2 × 2,000)

HALF_PERIOD_COUNT = 12,500
```

### 8.3. Tone Timing 비교

| Item | DONE | ERROR |
|---|---:|---:|
| Frequency | 1000 Hz | 2000 Hz |
| Period | 1 ms | 0.5 ms |
| Half Period | 0.5 ms | 0.25 ms |
| Half Period Clock Count | 25000 | 12500 |

### 8.4. Duration Counter 계산

System Clock을 직접 기준으로 사용하는 경우:

```text
DURATION_COUNT =
    CLK_FREQ_HZ × DURATION_MS / 1000
```

DONE Duration:

```text
50,000,000 × 500 / 1000
= 25,000,000 Clocks
```

ERROR Duration:

```text
50,000,000 × 1000 / 1000
= 50,000,000 Clocks
```

RTL Parameter 연산 시 중간 연산의 Overflow가 발생하지 않도록 주의한다.

### 8.5. Clock Enable 적용

FACT_TIMER에서 생성한 piezo_tick_en을 사용하는 경우 다음 계산식을 적용한다.

```text
HALF_PERIOD_TICKS =
    PIEZO_TICK_HZ / (2 × TONE_FREQ_HZ)

DURATION_TICKS =
    PIEZO_TICK_HZ × DURATION_MS / 1000
```

정확한 주파수 생성을 위해 Tick 주파수, 정수 분주 오차 및 Counter 범위를 확인한다.

piezo_tick_en은 새로운 Clock으로 사용하지 않는다.

```verilog
always @(posedge CLK or negedge RESETN)
```

위 순차논리 구조 내부에서 Clock Enable로 사용한다.

### 8.6. Timing 설계 확정 조건

- FACT_TIMER의 실제 piezo_tick_en 주기 확인
- DONE Tone 생성 가능 여부 확인
- ERROR Tone 생성 가능 여부 확인
- 정수 분주 오차 확인
- Duration Counter 범위 확인
- Counter Bit Width 확인

System Clock 기준 계산값은 설계 검토용이며 최종 Counter 구현값은 Clock Enable 구조 확정 후 결정한다.

---

## 9. RESET 설계

### 9.1. Hardware RESET

| Item | RESET Value |
|---|---|
| sound_state | S_IDLE |
| tone_counter | 0 |
| duration_counter | 0 |
| tone_out | 비활성 |
| PIEZO | 무음 |

### 9.2. RESET 동작 원칙

- Active Low RESETN을 사용한다.
- RESET 입력 시 알림음을 즉시 종료한다.
- 모든 내부 Counter를 초기화한다.
- RESET 해제 후 새로운 이벤트를 대기한다.
- RESET 해제만으로 알림음을 발생시키지 않는다.
- 실제 PIEZO 비활성 출력값은 보드 규격 확인 후 확정한다.

---

## 10. RTL 설계 표준

| Item | Design Standard |
|---|---|
| HDL | Verilog-2001 |
| Clock Domain | Single Clock Domain |
| Clock Edge | Rising Edge |
| RESET | Active Low |
| Sequential Assignment | Non-blocking |
| Combinational Assignment | Blocking |
| Combinational Logic | always @(*) |
| Clock Control | Clock Enable |
| FSM | State Register / Next State / Output Logic |
| Counter | Parameter-based |
| Port Mapping | Named Port Mapping |

### 10.1. 금지 사항

- Internal Gated Clock
- Derived Clock 사용
- Unintended Latch
- Multiple Driver
- Undeclared Signal
- Counter Overflow
- 합성 RTL 내부의 시간 지연 구문
- 확인되지 않은 FPGA Pin Assignment

---

## 11. Testbench 검증 계획

### 11.1. Testbench File

```text
TB_FACT_PIEZO_CTRL.v
```

### 11.2. 필수 Test Case

| Test Case ID | Test Item | Expected Result | Status |
|---|---|---|---|
| TC-PIEZO-001 | RESET | 무음 | PENDING |
| TC-PIEZO-002 | IDLE | 무음 | PENDING |
| TC-PIEZO-003 | RUN | 무음 | PENDING |
| TC-PIEZO-004 | STOP | 무음 | PENDING |
| TC-PIEZO-005 | done_pulse | 완료 알림음 | PENDING |
| TC-PIEZO-006 | error_pulse | 오류 알림음 | PENDING |
| TC-PIEZO-007 | DONE 유지 | 불필요한 재시작 없음 | PENDING |
| TC-PIEZO-008 | ERROR 유지 | 정의된 알림 정책 | PENDING |
| TC-PIEZO-009 | DONE + ERROR Event | ERROR 우선 | PENDING |
| TC-PIEZO-010 | RESET during Sound | 무음 | PENDING |
| TC-PIEZO-011 | Sound Duration | 설정값 일치 | PENDING |
| TC-PIEZO-012 | Sound Frequency | 설정값 일치 | PENDING |

### 11.3. 추가 Test Case 제안

| Test Case ID | Test Item | Expected Result |
|---|---|---|
| TC-PIEZO-013 | ERROR during DONE | ERROR 알림으로 전환 |
| TC-PIEZO-014 | DONE during ERROR | ERROR 알림 유지 |
| TC-PIEZO-015 | Repeated DONE Event | 현재 알림 유지 |
| TC-PIEZO-016 | Repeated ERROR Event | 현재 알림 유지 |
| TC-PIEZO-017 | New Event after Sound | 새로운 알림 시작 |
| TC-PIEZO-018 | RESET Release | 의도하지 않은 알림 없음 |
| TC-PIEZO-019 | Event without Tick | 이벤트 정상 저장 |

### 11.4. Simulation 검증 원칙

- Self-checking Testbench를 작성한다.
- Expected Result와 Actual Result를 비교한다.
- PASS 및 FAIL 개수를 출력한다.
- 알림음 주파수 및 지속 시간을 검증한다.
- ERROR 우선순위를 검증한다.
- RESET 동작을 검증한다.
- 비정상 X 또는 Z 출력이 발생하지 않아야 한다.
- Simulation Timeout을 방지한다.

IDLE, RUN 및 STOP 상태 검증은 단독 모듈에서는 이벤트가 없는 조건으로 확인하고, 실제 시스템 상태와의 연동은 FACT_TOP 통합 검증에서 확인한다.

---

## 12. FPGA Board 검증 계획

### 12.1. Test TOP Module

```text
FACT_PIEZO_CTRL_TEST_TOP.v
```

### 12.2. Board Test 구성 제안

| Board Device | Function |
|---|---|
| CLK | System Clock |
| RESETN | Hardware RESET |
| Push Button 1 | DONE Event |
| Push Button 2 | ERROR Event |
| PIEZO | Sound Output |

Push Button 입력에는 Synchronizer, Debounce 및 Edge Detection을 적용한다.

실제 버튼 및 Pin Assignment는 보드 회로와 기존 실습 자료를 확인한 후 확정한다.

### 12.3. Hardware Test Case 제안

| ID | Test Item | Expected Result | Status |
|---|---|---|---|
| HW-001 | FPGA Download | 정상 | PENDING |
| HW-002 | Hardware RESET | 무음 | PENDING |
| HW-003 | RESET Release | 무음 유지 | PENDING |
| HW-004 | DONE Button | 완료 알림음 | PENDING |
| HW-005 | ERROR Button | 오류 알림음 | PENDING |
| HW-006 | Sound Comparison | 알림음 구분 가능 | PENDING |
| HW-007 | DONE + ERROR | ERROR 우선 | PENDING |
| HW-008 | ERROR during DONE | 오류 알림음 전환 | PENDING |
| HW-009 | RESET during Sound | 즉시 무음 | PENDING |
| HW-010 | Repeated Operation | 정상 | PENDING |
| HW-011 | Long Button Press | 불필요한 반복 없음 | PENDING |
| HW-012 | Sound Duration | 설정값 일치 | PENDING |
| HW-013 | Sound Frequency | 설정값 일치 | PENDING |

알림음 주파수 및 지속 시간은 가능한 경우 SignalTap 또는 오실로스코프를 이용하여 정량적으로 확인한다.

---

## 13. 개발 산출물

### 13.1. Repository Structure

```text
FACT/
|
├── rtl/
│   └── peripheral/
│       ├── FACT_PIEZO_CTRL_README.md
│       └── FACT_PIEZO_CTRL.v
│
├── simulation/
│   └── peripheral/
│       └── TB_FACT_PIEZO_CTRL.v
│
├── quartus/
│   └── developer_b/
│       └── FACT_PERIPHERAL_TEST/
│           └── FACT_PIEZO_CTRL_TEST_TOP.v
│
└── test_results/
    └── developer_b/
        ├── FACT_PIEZO_CTRL_Test_Result.md
        ├── FACT_PIEZO_CTRL_ModelSim.png
        └── FACT_PIEZO_CTRL_Board_Test.png
```

### 13.2. Development Checklist

- [ ] STEP 01. README 작성 및 검토
- [ ] STEP 02. RTL Interface 확인
- [ ] STEP 03. RTL Source 작성
- [ ] STEP 04. RTL Code Review
- [ ] STEP 05. Testbench 작성
- [ ] STEP 06. ModelSim Simulation
- [ ] STEP 07. TEST_TOP 작성
- [ ] STEP 08. Pin Assignment
- [ ] STEP 09. Timing Constraint
- [ ] STEP 10. Quartus Compilation
- [ ] STEP 11. FPGA Download
- [ ] STEP 12. FPGA Board Test
- [ ] STEP 13. Test Result 작성
- [ ] STEP 14. GitHub 등록
- [ ] STEP 15. FACT_TOP Integration 준비

---

## 14. 개발 완료 기준

다음 조건을 모두 충족한 경우 FACT_PIEZO_CTRL의 독립 모듈 개발 완료로 판단한다.

- [ ] RTL Interface Definition 준수
- [ ] RTL Design Standard 준수
- [ ] Quartus Compilation 성공
- [ ] Compilation Error 0
- [ ] Critical Warning 검토 및 해결
- [ ] Unintended Latch 0
- [ ] Multiple Driver 0
- [ ] Timing Requirement 충족
- [ ] 필수 Simulation Test Case PASS
- [ ] 필수 Simulation FAIL 0
- [ ] DONE 알림음 정상
- [ ] ERROR 알림음 정상
- [ ] ERROR 우선순위 정상
- [ ] 알림음 주파수 정확
- [ ] 알림음 지속 시간 정확
- [ ] Hardware RESET 시 무음
- [ ] 실제 FPGA Board 검증 완료
- [ ] Test Result 문서 작성
- [ ] GitHub 등록 완료

FACT_TOP 연동 및 시스템 통합 검증은 별도 단계에서 수행한다.

---

## 15. 미확정 사항

| ID | Item | Status |
|---|---|---|
| TBD-01 | FACT_09 기준 최종 Port Definition | 확인 필요 |
| TBD-02 | FACT_TIMER piezo_tick_en 주파수 | 확인 필요 |
| TBD-03 | PIEZO 구동 Active Level | 확인 필요 |
| TBD-04 | PIEZO FPGA Pin Number | 확인 필요 |
| TBD-05 | DONE Tone Frequency | 제안값 |
| TBD-06 | ERROR Tone Frequency | 제안값 |
| TBD-07 | DONE Sound Duration | 제안값 |
| TBD-08 | ERROR Sound Duration | 제안값 |
| TBD-09 | Push Button Pin Assignment | 확인 필요 |
| TBD-10 | 중복 이벤트 처리 정책 | 공동 검토 예정 |
| TBD-11 | Logical RESET 중 알림음 처리 | 공동 검토 예정 |

미확정 사항은 실제 RTL 구현 및 보드 검증 전에 확인한다.

확인되지 않은 Pin Number 및 Active Level을 임의로 확정하지 않는다.

---

## 16. Reference Documents

| No. | Document |
|---:|---|
| 01 | FACT_05_System_Architecture.md |
| 02 | FACT_09_RTL_Interface_Definition.md |
| 03 | FACT_10_RTL_Design_Standard.md |
| 04 | FACT_11_RTL_Verification_Plan.md |
| 05 | FACT_TIMER.v |
| 06 | HBE-Combo III Board Reference |

---

## 17. Revision History

| Version | Date | Author | Description |
|---|---|---|---|
| V1.0 | 2026.12.07 | Developer B | Initial Design Specification Draft |

---

**F.A.C.T. V1.0 — Developer B**

**FPGA-based Automation Control Technology**
