# F.A.C.T. — FACT_PIEZO_CTRL Verification Report

---

## 01. Document Information

| Item | Description |
|---|---|
| Project | F.A.C.T. |
| Module Name | FACT_PIEZO_CTRL |
| Document Name | FACT_PIEZO_CTRL_Verification_Report.md |
| Document Version | V1.0 |
| Developer | Developer B |
| Verification Date | 2026.12.08 |
| HDL | Verilog HDL (Verilog-2001) |
| FPGA Board | HBE-Combo III |
| FPGA Device | Cyclone II EP2C70F672C8 |
| FPGA Development Tool | Quartus II 13.0 SP1 |
| Simulation Tool | ModelSim ALTERA STARTER EDITION 10.1d |
| FPGA Verification Status | COMPLETE |
| FPGA Verification Result | 20/20 PASS |
| Simulation Verification Status | FINAL RESULT CONFIRMATION REQUIRED |
| Document Status | FPGA BOARD VERIFIED |

---

## 02. Verification Objective

### 2.1 검증 목적

FACT_PIEZO_CTRL Module은 F.A.C.T. 시스템에서 생산 완료 및 오류 발생 상태를 PIEZO 알림음으로 사용자에게 전달하기 위한 Peripheral Control Module이다.

본 검증의 목적은 FACT_PIEZO_CTRL의 주요 기능이 실제 FPGA Board 환경에서 설계된 동작 기준에 따라 정상적으로 수행되는지 확인하는 것이다.

### 2.2 주요 검증 대상

- DONE Event 알림음 발생 기능
- ERROR Event 알림음 발생 기능
- PIEZO 출력 제어 기능
- 반복 Event 입력 처리
- 장시간 Button 입력에 대한 중복 실행 방지
- ERROR Event 우선순위 처리
- DONE 및 ERROR Event 충돌 처리
- Hardware RESET 기능
- Logical RESET 기능
- RESET 이후 자동 재실행 방지
- RESET 이후 정상 기능 복구
- 반복 RESET 안정성
- 미사용 Switch 입력 영향
- FACT_TIMER 연동 동작
- FPGA Board Pin Assignment 및 Hardware Configuration

### 2.3 검증 완료 기준

| Verification Item | Acceptance Criteria |
|---|---|
| FPGA Compilation | Successful |
| FPGA Pin Assignment | 정상 할당 확인 |
| FPGA Programming | Successful |
| DONE Function | 정상 알림음 1회 |
| ERROR Function | 정상 알림음 3회 |
| Event Priority | ERROR 우선 처리 |
| Hardware RESET | 알림음 중단 및 초기 상태 복귀 |
| Logical RESET | 알림음 중단 및 정상 시스템 상태 유지 |
| Recovery Function | 추가 RESET 없이 정상 기능 실행 |
| Unused Switch | 지정된 검증 조건에서 기능 영향 없음 |
| FPGA Board Test Case | 전체 정규 Test Case PASS |

---

## 03. Verification Environment

### 3.1 Hardware Environment

| Item | Configuration |
|---|---|
| FPGA Board | HBE-Combo III |
| FPGA Device Family | Cyclone II |
| FPGA Device | EP2C70F672C8 |
| FPGA Package | FBGA672 |
| Clock Select SW | 4D |
| System Clock | 50MHz |
| System Clock Period | 20ns |
| PIEZO Tick Frequency | 10kHz |
| PIEZO Tick Period | 100us |
| Piezo EN Switch | ON |
| Hardware RESET | Main Board RESET |
| Logical RESET | Button SW3 |
| DONE Input | Button SW1 |
| ERROR Input | Button SW2 |
| Status Display | LED1~LED8 |
| Unused BUS Switch | BUS SW1~SW8 |
| Unused Button Switch | Button SW4~SW16 |

System Clock 및 PIEZO Tick의 주파수와 주기는 설계 설정 기준값이며, 실제 전기적 출력 주파수를 계측한 결과는 아니다.

### 3.2 Software Environment

| Item | Configuration |
|---|---|
| Operating System | Windows |
| FPGA Development Tool | Quartus II 13.0 SP1 |
| Simulation Tool | ModelSim ALTERA STARTER EDITION 10.1d |
| Design Language | Verilog-2001 |
| Simulation Script | Tcl / DO Script |
| Version Control | Git / GitHub |

### 3.3 Verification Source Files

| File Name | Directory | Description |
|---|---|---|
| FACT_TIMER.v | rtl/peripheral/ | Timer 및 Tick Enable 생성 |
| FACT_PIEZO_CTRL.v | rtl/peripheral/ | PIEZO 제어 RTL |
| FACT_PIEZO_CTRL_README.md | rtl/peripheral/ | Module 설명 |
| TB_FACT_PIEZO_CTRL.v | simulation/peripheral/ | RTL TestBench |
| run_FACT_PIEZO_CTRL.do | simulation/peripheral/ | ModelSim 실행 Script |
| FACT_PIEZO_CTRL_TEST_TOP.v | quartus/peripheral_test/ | FPGA Board 검증용 Top Module |
| FACT_ProjectA.qsf | Quartus Project | FPGA Pin 및 Project 설정 |

### 3.4 FPGA Top Level Entity

    FACT_PIEZO_CTRL_TEST_TOP

최종 FPGA Board 검증은 직접 출력 진단용 Top Module이 아닌 기존 FACT_PIEZO_CTRL_TEST_TOP을 복원한 상태에서 수행하였다.

### 3.5 Functional Block Diagram

    HBE-Combo III
           |
           | 50MHz System Clock
           v
    +---------------------------+
    |        FACT_TIMER         |
    +---------------------------+
           |
           | piezo_tick_en
           v
    +---------------------------+
    |     FACT_PIEZO_CTRL       |
    |                           |
    | DONE Event                | <--- Button SW1
    | ERROR Event               | <--- Button SW2
    | Logical RESET             | <--- Button SW3
    | Hardware RESET            | <--- Main Board RESET
    +---------------------------+
           |
           | PIEZO Output
           v
    +---------------------------+
    |      Piezo EN Switch      |
    +---------------------------+
           |
           v
        PIEZO Sound

위 Block Diagram은 기능 연결 관계를 나타낸 개념도이며, 실제 Board 회로도를 의미하지 않는다.

---

## 04. FACT_PIEZO_CTRL Interface

### 4.1 RTL Module Interface

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1bit | System Clock |
| RESETN | Input | 1bit | Active-Low Hardware RESET |
| cmd_reset | Input | 1bit | Logical RESET Command |
| piezo_tick_en | Input | 1bit | PIEZO Tick Enable |
| done_pulse | Input | 1bit | DONE Event |
| error_pulse | Input | 1bit | ERROR Event |
| PIEZO | Output | 1bit | PIEZO Output Signal |

### 4.2 FPGA Test Top Interface

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1bit | FPGA System Clock |
| RESETN | Input | 1bit | Main Board RESET |
| SW[2:0] | Input | 3bit | DONE, ERROR, Logical RESET |
| LED[7:0] | Output | 8bit | Verification Status Display |
| PIEZO | Output | 1bit | PIEZO Output |

### 4.3 Button Switch Mapping

| Button Switch | Signal | Function |
|---|---|---|
| SW1 | SW[0] | DONE Event |
| SW2 | SW[1] | ERROR Event |
| SW3 | SW[2] | Logical RESET |
| SW4~SW16 | Unused | 미사용 Button |
| BUS SW1~SW8 | Unused | 미사용 BUS Switch |

### 4.4 LED Mapping

| LED | Signal | Function | Normal Operation |
|---|---|---|---|
| LED1 | LED[0] | System Clock Heartbeat | 정상 점멸 |
| LED2 | LED[1] | PIEZO Tick Heartbeat | 정상 점멸 |
| LED3 | LED[2] | DONE Switch Status | SW1 입력 시 ON |
| LED4 | LED[3] | ERROR Switch Status | SW2 입력 시 ON |
| LED5 | LED[4] | DONE Event Display | Event 발생 시 약 0.5초 ON |
| LED6 | LED[5] | ERROR Event Display | Event 발생 시 약 0.5초 ON |
| LED7 | LED[6] | Logical RESET Status | SW3 입력 유지 중 ON |
| LED8 | LED[7] | Hardware RESET Release | Hardware RESET 해제 시 ON |

LED5 및 LED6은 Event 발생 확인용 표시 신호이다.

특히 LED6의 표시 시간은 ERROR 알림음 전체 실행 시간과 동일하지 않으므로, ERROR 실행 상태를 LED6만으로 판단하지 않는다.

### 4.5 Event Processing Policy

| Condition | Expected Operation |
|---|---|
| IDLE + DONE | DONE 알림음 실행 |
| IDLE + ERROR | ERROR 알림음 실행 |
| DONE + ERROR | 기존 DONE 중단 후 ERROR 실행 |
| ERROR + DONE | DONE 무시 및 기존 ERROR 유지 |
| DONE + ERROR 동시 입력 | ERROR 우선 실행 |
| Button 입력 유지 | 동일 Event 자동 반복 실행 방지 |
| Hardware RESET | 현재 동작 중단 및 초기 상태 복귀 |
| Logical RESET | 현재 PIEZO 동작 중단 |
| RESET 해제 | 자동 알림음 재실행 방지 |

Interface 및 Event Processing Policy는 프로젝트에서 사용한 설계 기준과 검증 기준을 정리한 것이다.

---

## 05. PIEZO Parameter Configuration

### 5.1 System Clock Configuration

| Parameter | Value |
|---|---:|
| System Clock Frequency | 50,000,000Hz |
| System Clock Period | 20ns |
| PIEZO Tick Frequency | 10,000Hz |
| PIEZO Tick Period | 100us |
| PIEZO Tick Division Ratio | 5,000 |

### 5.2 DONE Configuration

| Parameter | Design Value |
|---|---:|
| DONE Tone Frequency | 1,000Hz |
| DONE Tone Period | 1ms |
| DONE Half Period | 0.5ms |
| DONE Duration | 500ms |
| DONE Repeat Count | 1 |
| DONE Half Period Tick Count | 5 |
| DONE Duration Tick Count | 5,000 |

### 5.3 ERROR Configuration

| Parameter | Design Value |
|---|---:|
| ERROR Tone Frequency | 500Hz |
| ERROR Tone Period | 2ms |
| ERROR Half Period | 1ms |
| ERROR ON Duration | 200ms |
| ERROR OFF Duration | 200ms |
| ERROR Repeat Count | 3 |
| ERROR Half Period Tick Count | 10 |
| ERROR ON Tick Count | 2,000 |
| ERROR OFF Tick Count | 2,000 |
| ERROR Total Audible Duration | 600ms |
| ERROR Total Sequence Duration | 1,200ms |

### 5.4 DONE Timing Diagram

    Time(ms)   0                  500
               |                   |
    DONE       +-------------------+
    Sound      |        ON         |
    ___________|                   |____________

    Repeat Count : 1
    ON Duration  : 500ms

### 5.5 ERROR Timing Diagram

    Time(ms)  0    200  400  600  800  1000 1200
              |     |    |    |    |     |    |
              +-----+    +----+    +-----+
    Sound     | ON1 |    |ON2 |    | ON3 |
    __________|     |____|    |____|     |______

    ON Duration      : 200ms
    OFF Duration     : 200ms
    Repeat Count     : 3
    Audible Duration : 600ms
    Total Sequence   : 1200ms

마지막 알림음은 설계 기준 약 1,000ms 시점에 종료되며, 마지막 OFF 구간까지 포함한 전체 Sequence는 1,200ms이다.

위 Timing Diagram은 설계 기준 Envelope이며 실제 Oscilloscope 측정 파형은 아니다.

### 5.6 FPGA Board Observation

| Item | Expected | Observed | Result |
|---|---|---|---|
| DONE Repeat Count | 1회 | 1회 | PASS |
| DONE Duration | 500ms | 약 0.5초 | PASS |
| ERROR Repeat Count | 3회 | 3회 | PASS |
| ERROR ON Duration | 200ms | 약 0.2초 | PASS |
| ERROR OFF Duration | 200ms | 약 0.2초 | PASS |
| IDLE Sound | 무음 | 무음 | PASS |
| Additional Sound | 없음 | 없음 | PASS |

---

## 06. ModelSim Verification Result

### 6.1 Simulation Configuration

| Item | Description |
|---|---|
| RTL Source | FACT_PIEZO_CTRL.v |
| TestBench | TB_FACT_PIEZO_CTRL.v |
| Simulation Script | run_FACT_PIEZO_CTRL.do |
| Simulation Tool | ModelSim ALTERA STARTER EDITION 10.1d |
| Planned Test Cases | 20 |
| Verification Method | Self-Checking TestBench |

### 6.2 Simulation Verification Scope

- Hardware RESET
- Logical RESET
- IDLE Output
- DONE Tone Generation
- ERROR Tone Generation
- Tone Frequency and Duration
- ERROR Repeat Count
- Event Priority
- Simultaneous Event Processing
- Duplicate Event Handling
- Tick Enable Handling
- RESET During Active Operation
- Recovery Operation
- Parameter Validation

### 6.3 Simulation Result Summary

| Item | Result |
|---|---|
| Planned Test Cases | 20 |
| Executed Test Cases | NOT CONFIRMED |
| PASS Count | NOT CONFIRMED |
| FAIL Count | NOT CONFIRMED |
| Final Simulation Time | NOT CONFIRMED |
| Simulation Log | FINAL REVIEW REQUIRED |
| Simulation Waveform | FINAL REVIEW REQUIRED |
| Final Simulation Result | PENDING CONFIRMATION |

### 6.4 Simulation Evidence

최종 ModelSim Transcript 및 Waveform을 확인한 후 실제 Test Case 실행 결과를 본 Section에 반영한다.

FPGA Board 검증 결과가 PASS라는 이유만으로 ModelSim 검증 결과를 PASS로 간주하지 않는다.

---

## 07. FPGA Pin Assignment

### 7.1 FPGA Device Configuration

| Item | Configuration |
|---|---|
| Device Family | Cyclone II |
| Device | EP2C70F672C8 |
| Package | FBGA672 |
| I/O Standard | 3.3-V LVTTL |
| Top Level Entity | FACT_PIEZO_CTRL_TEST_TOP |

### 7.2 Pin Assignment Table

| Signal | FPGA Pin | Board Function | Result |
|---|---|---|---|
| CLK | PIN_N2 | System Clock | PASS |
| RESETN | PIN_C5 | Main Board RESET | PASS |
| SW[0] | PIN_V4 | Button SW1 | PASS |
| SW[1] | PIN_V3 | Button SW2 | PASS |
| SW[2] | PIN_V2 | Button SW3 | PASS |
| LED[0] | PIN_AE11 | LED1 | PASS |
| LED[1] | PIN_AE10 | LED2 | PASS |
| LED[2] | PIN_AF9 | LED3 | PASS |
| LED[3] | PIN_AF8 | LED4 | PASS |
| LED[4] | PIN_AF7 | LED5 | PASS |
| LED[5] | PIN_AF6 | LED6 | PASS |
| LED[6] | PIN_AF5 | LED7 | PASS |
| LED[7] | PIN_B3 | LED8 | PASS |
| PIEZO | PIN_K6 | PIEZO Output | PASS |

### 7.3 QSF Pin Assignment Reference

    set_location_assignment PIN_N2 -to CLK
    set_location_assignment PIN_C5 -to RESETN

    set_location_assignment PIN_V4 -to SW[0]
    set_location_assignment PIN_V3 -to SW[1]
    set_location_assignment PIN_V2 -to SW[2]

    set_location_assignment PIN_AE11 -to LED[0]
    set_location_assignment PIN_AE10 -to LED[1]
    set_location_assignment PIN_AF9 -to LED[2]
    set_location_assignment PIN_AF8 -to LED[3]
    set_location_assignment PIN_AF7 -to LED[4]
    set_location_assignment PIN_AF6 -to LED[5]
    set_location_assignment PIN_AF5 -to LED[6]
    set_location_assignment PIN_B3 -to LED[7]

    set_location_assignment PIN_K6 -to PIEZO

### 7.4 Pin Assignment Verification Result

| Item | Result |
|---|---|
| Required Pin Count | 14 |
| Verified Pin Count | 14 |
| Pin Assignment | 14/14 PASS |
| Quartus Compilation | SUCCESS |
| FPGA Programming | SUCCESS |
| Final Pin Verification | PASS |

---

## 08. FPGA Board Verification Plan

### 8.1 Pre-Verification Configuration

FPGA Board 검증 시작 전 다음 설정을 확인한다.

- Top Level Entity: FACT_PIEZO_CTRL_TEST_TOP
- 최신 Compilation 결과 확인
- 최신 SOF File 확인
- FPGA Programming 성공 확인
- Clock Select SW: 4D
- Piezo EN Switch: ON
- BUS SW1~SW8: OFF
- Button SW1~SW16: 미입력
- Main Board RESET 위치 확인
- PIEZO 위치 확인

### 8.2 FPGA Board Test Case

| Test ID | Verification Item | Acceptance Criteria |
|---|---|---|
| HW-000 | Verification Environment | 검증 환경 정상 |
| HW-001 | Hardware RESET Assert | 전체 LED OFF 및 무음 |
| HW-002 | Hardware RESET Release | 정상 대기 상태 복귀 |
| HW-003 | Clock and Tick Heartbeat | LED1·LED2 정상 점멸 |
| HW-004 | DONE Tone | 정상 알림음 1회 |
| HW-005 | ERROR Tone | 정상 알림음 3회 |
| HW-006 | Repeated DONE | 5회 반복 정상 |
| HW-007 | Repeated ERROR | 5회 반복 정상 |
| HW-008 | DONE Input Hold | 중복 실행 없음 |
| HW-009 | ERROR Input Hold | 중복 실행 없음 |
| HW-010 | ERROR Priority | DONE 중단 후 ERROR 실행 |
| HW-011 | DONE During ERROR | 기존 ERROR 유지 |
| HW-012 | Simultaneous Event | ERROR 우선 실행 |
| HW-013 | Hardware RESET During DONE | DONE 중단 및 복구 |
| HW-014 | Hardware RESET During ERROR | ERROR 중단 및 복구 |
| HW-015 | Logical RESET During DONE | DONE 중단 및 복구 |
| HW-016 | Logical RESET During ERROR | ERROR 중단 및 복구 |
| HW-017 | Recovery After RESET | DONE·ERROR 정상 복구 |
| HW-018 | Repeated RESET Stability | 반복 RESET 정상 |
| HW-019 | Unused Switch Effect | 지정 조건에서 기능 영향 없음 |

### 8.3 Result Classification

| Classification | Description |
|---|---|
| PASS | 실제 결과가 검증 기준을 만족함 |
| FAIL | 실제 결과가 검증 기준을 만족하지 못함 |
| PENDING | 추가 확인 또는 재검증 필요 |
| N/A | 해당 검증 조건에서 평가 대상이 아님 |
| RETEST PASS | 최초 FAIL 이후 조치 및 재검증 통과 |

---

## 09. FPGA Board Detailed Verification Result

### 9.1 HW-000 — Verification Environment

| Verification Item | Result |
|---|---|
| Top Level Entity | PASS |
| Pin Assignment | PASS |
| Compilation | PASS |
| Pin Error/Warning Review | PASS |
| Button Switch Polarity Check | PASS |
| PIEZO and I/O Check | PASS |
| Latest SOF Selection | PASS |
| FPGA Programming | PASS |
| Clock Select SW 4D | PASS |
| BUS Switch Initial State | PASS |
| Button Switch Initial State | PASS |
| Main Board RESET Location | PASS |
| PIEZO Location | PASS |

Final Result: PASS

추가 Hardware Configuration 항목으로 Piezo EN Switch ON 조건을 확인하였다. 해당 항목은 최초 HW-000 이후 무음 문제 해결 과정에서 추가되었다.

### 9.2 HW-001 — Hardware RESET Assert

| Verification Item | Expected | Actual | Result |
|---|---|---|---|
| RESET Hold | 3초 | 3초 | PASS |
| LED1~LED8 | 전체 OFF | 전체 OFF | PASS |
| PIEZO | 무음 | 무음 | PASS |
| Abnormal Operation | 없음 | 없음 | PASS |

Final Result: PASS

### 9.3 HW-002 — Hardware RESET Release

| Verification Item | Expected | Actual | Result |
|---|---|---|---|
| LED1 | 점멸 | 점멸 | PASS |
| LED2 | 점멸 | 점멸 | PASS |
| LED3~LED7 | OFF | OFF | PASS |
| LED8 | ON | ON | PASS |
| PIEZO | 무음 | 무음 | PASS |
| Unintended Sound | 없음 | 없음 | PASS |

Final Result: PASS

### 9.4 HW-003 — Clock and PIEZO Tick Heartbeat

| Verification Item | Expected | Actual | Result |
|---|---|---|---|
| Clock Select SW | 4D | 4D | PASS |
| LED1 10 Cycles | 약 10초 | 10초 | PASS |
| LED2 10 Cycles | 약 10초 | 10초 | PASS |
| LED1 Average Period | 약 1초 | 1.000초 | PASS |
| LED2 Average Period | 약 1초 | 1.000초 | PASS |
| PIEZO | 무음 | 무음 | PASS |

Final Result: PASS

Heartbeat 관찰 결과는 정상이나 실제 50MHz System Clock 및 10kHz PIEZO Tick을 직접 계측한 것은 아니다.

### 9.5 HW-004 — DONE Tone Verification

최초 검증에서는 DONE Event LED가 정상적으로 동작하였으나 PIEZO 알림음이 발생하지 않았다.

| Verification Item | Initial Result | Retest Result |
|---|---|---|
| LED1·LED2 | PASS | PASS |
| LED3 DONE Switch | PASS | PASS |
| LED5 DONE Event | PASS | PASS |
| LED8 | PASS | PASS |
| DONE Tone Count | 0회 | 1회 |
| DONE Duration | 무음 | 약 0.5초 |
| Additional Sound | 평가 불가 | 없음 |
| Initial State Recovery | PASS | PASS |
| Final Result | FAIL | PASS |

Corrective Action:

Piezo EN Switch를 ON으로 변경하고 기존 Test Top을 복원한 후 HW-R004 및 HW-R004A 재검증을 수행하였다.

Final Result: RETEST PASS

### 9.6 HW-005 — ERROR Tone Verification

최초 검증에서는 ERROR Event LED가 정상적으로 동작하였으나 PIEZO 알림음이 발생하지 않았다.

| Verification Item | Initial Result | Retest Result |
|---|---|---|
| LED1·LED2 | PASS | PASS |
| LED4 ERROR Switch | PASS | PASS |
| LED6 ERROR Event | PASS | PASS |
| LED8 | PASS | PASS |
| ERROR Tone Count | 0회 | 3회 |
| ERROR ON Duration | 무음 | 약 0.2초 |
| ERROR OFF Duration | N/A | 약 0.2초 |
| Additional Sound | N/A | 없음 |
| Initial State Recovery | PASS | PASS |
| Final Result | FAIL | PASS |

Corrective Action:

Piezo EN Switch ON 설정 이후 HW-R005 재검증을 수행하였다.

Final Result: RETEST PASS

### 9.7 HW-006 — Repeated DONE Verification

| Trial | Tone Count | Duration | Additional Sound | Result |
|---|---:|---|---|---|
| 1 | 1 | 약 0.5초 | 없음 | PASS |
| 2 | 1 | 약 0.5초 | 없음 | PASS |
| 3 | 1 | 약 0.5초 | 없음 | PASS |
| 4 | 1 | 약 0.5초 | 없음 | PASS |
| 5 | 1 | 약 0.5초 | 없음 | PASS |

| Summary Item | Result |
|---|---|
| DONE Input Count | 5 |
| Expected Tone Count | 5 |
| Actual Tone Count | 5 |
| Intermediate RESET | 미사용 |
| Detailed Observations | 33/33 PASS |

Final Result: PASS

### 9.8 HW-007 — Repeated ERROR Verification

| Trial | Tone Count | ON Duration | OFF Duration | Result |
|---|---:|---|---|---|
| 1 | 3 | 약 0.2초 | 약 0.2초 | PASS |
| 2 | 3 | 약 0.2초 | 약 0.2초 | PASS |
| 3 | 3 | 약 0.2초 | 약 0.2초 | PASS |
| 4 | 3 | 약 0.2초 | 약 0.2초 | PASS |
| 5 | 3 | 약 0.2초 | 약 0.2초 | PASS |

| Summary Item | Result |
|---|---|
| ERROR Input Count | 5 |
| Expected Tone Count | 15 |
| Actual Tone Count | 15 |
| Additional Sound | 없음 |
| Intermediate RESET | 미사용 |
| Detailed Observations | 38/38 PASS |

Final Result: PASS

### 9.9 HW-008 — DONE Input Hold Verification

| Verification Item | Actual Result |
|---|---|
| Button SW1 Hold | 5초 |
| LED3 During Hold | ON 유지 |
| LED5 Event Display | 약 0.5초 후 OFF |
| DONE Tone Count | 1회 |
| DONE Duration | 약 0.5초 |
| Duplicate DONE During Hold | 없음 |
| Additional Sound After Release | 없음 |
| DONE Reinput | 정상 |
| Detailed Observations | 24/24 PASS |

Final Result: PASS

### 9.10 HW-009 — ERROR Input Hold Verification

| Verification Item | Actual Result |
|---|---|
| Button SW2 Hold | 5초 |
| LED4 During Hold | ON 유지 |
| LED6 Event Display | 약 0.5초 후 OFF |
| ERROR Tone Count | 3회 |
| ERROR ON Duration | 약 0.2초 |
| ERROR OFF Duration | 약 0.2초 |
| Duplicate ERROR During Hold | 없음 |
| Additional Sound After Release | 없음 |
| ERROR Reinput | 정상 |
| Detailed Observations | 26/26 PASS |

Final Result: PASS

### 9.11 HW-010 — ERROR Priority Verification

DONE 알림음 발생 중 ERROR Event를 입력하여 ERROR 우선순위 기능을 검증하였다.

| Trial | DONE Interrupted | ERROR Tone Count | DONE Resume | Result |
|---|---|---:|---|---|
| 1 | 정상 중단 | 3 | 없음 | PASS |
| 2 | 정상 중단 | 3 | 없음 | PASS |
| 3 | 정상 중단 | 3 | 없음 | PASS |

| Summary Item | Result |
|---|---|
| Valid Trials | 3/3 |
| Interrupted DONE | 3회 |
| ERROR Tone Count | 9회 |
| Delayed DONE | 없음 |
| Additional Sound | 없음 |
| Detailed Observations | 37/37 PASS |

Final Result: PASS

### 9.12 HW-011 — DONE During ERROR Verification

ERROR 알림음 실행 중 DONE Event를 입력하여 기존 ERROR Sequence 유지 여부를 검증하였다.

| Trial | ERROR Maintained | ERROR Tone Count | DONE Tone Count | Result |
|---|---|---:|---:|---|
| 1 | 정상 | 3 | 0 | PASS |
| 2 | 정상 | 3 | 0 | PASS |
| 3 | 정상 | 3 | 0 | PASS |

| Summary Item | Result |
|---|---|
| Valid Trials | 3/3 |
| ERROR Restart | 없음 |
| ERROR Interruption | 없음 |
| Delayed DONE | 없음 |
| Detailed Observations | 43/43 PASS |

Final Result: PASS

### 9.13 HW-012 — Simultaneous Event Verification

| Trial | DONE and ERROR Input | ERROR Tone Count | DONE Tone Count | Result |
|---|---|---:|---:|---|
| 1 | 동시 조작 | 3 | 0 | PASS |
| 2 | 동시 조작 | 3 | 0 | PASS |
| 3 | 동시 조작 | 3 | 0 | PASS |

| Summary Item | Result |
|---|---|
| Valid Board Trials | 3/3 |
| ERROR Priority | 정상 |
| Delayed DONE | 없음 |
| Additional Sound | 없음 |
| Detailed Observations | 43/43 PASS |

수동 Button 동시 조작 조건에서 ERROR 우선순위 동작을 확인하였다.

단, 동일한 20ns Clock Cycle에 DONE 및 ERROR Event가 입력되었는지는 실제 Board 수동 조작만으로 확정할 수 없다.

Final Result: PASS

### 9.14 HW-013 — Hardware RESET During DONE

| Verification Item | Trial 1 | Trial 2 | Trial 3 |
|---|---|---|---|
| RESET During DONE | PASS | PASS | PASS |
| DONE Interruption | PASS | PASS | PASS |
| RESET Hold 3sec | PASS | PASS | PASS |
| All LEDs OFF | PASS | PASS | PASS |
| PIEZO Silence | PASS | PASS | PASS |
| RESET Release | PASS | PASS | PASS |
| Automatic DONE Restart Prevention | PASS | PASS | PASS |
| DONE Recovery | PASS | PASS | PASS |
| Initial State Recovery | PASS | PASS | PASS |

| Summary Item | Result |
|---|---|
| Valid Trials | 3/3 |
| Interrupted DONE | 3회 |
| Recovery DONE Tone | 3회 |
| Automatic Restart | 없음 |
| Detailed Observations | 58/58 PASS |

Final Result: PASS

### 9.15 HW-014 — Hardware RESET During ERROR

| Verification Item | Trial 1 | Trial 2 | Trial 3 |
|---|---|---|---|
| RESET During First Tone | PASS | PASS | PASS |
| ERROR Interruption | PASS | PASS | PASS |
| Remaining Tone Cancellation | PASS | PASS | PASS |
| RESET Hold 3sec | PASS | PASS | PASS |
| All LEDs OFF | PASS | PASS | PASS |
| PIEZO Silence | PASS | PASS | PASS |
| RESET Release | PASS | PASS | PASS |
| Automatic ERROR Restart Prevention | PASS | PASS | PASS |
| ERROR Recovery | PASS | PASS | PASS |
| Initial State Recovery | PASS | PASS | PASS |

| Summary Item | Result |
|---|---|
| Valid Trials | 3/3 |
| RESET Timing | 첫 번째 ERROR 알림음 발생 중 |
| Interrupted ERROR Tone | 3회 |
| Remaining Tone Cancellation | 정상 |
| Recovery ERROR Tone | 9회 |
| Automatic Restart | 없음 |
| Detailed Observations | 67/67 PASS |

Final Result: PASS

### 9.16 HW-015 — Logical RESET During DONE

| Verification Item | Trial 1 | Trial 2 | Trial 3 |
|---|---|---|---|
| Logical RESET During DONE | PASS | PASS | PASS |
| DONE Interruption | PASS | PASS | PASS |
| Button SW3 Hold 3sec | PASS | PASS | PASS |
| LED1·LED2 Heartbeat | PASS | PASS | PASS |
| LED7 ON | PASS | PASS | PASS |
| LED8 ON | PASS | PASS | PASS |
| PIEZO Silence | PASS | PASS | PASS |
| Logical RESET Release | PASS | PASS | PASS |
| Automatic DONE Restart Prevention | PASS | PASS | PASS |
| DONE Recovery | PASS | PASS | PASS |
| Initial State Recovery | PASS | PASS | PASS |

| Summary Item | Result |
|---|---|
| Valid Trials | 3/3 |
| Interrupted DONE | 3회 |
| Recovery DONE Tone | 3회 |
| Hardware RESET During Test | 미사용 |
| Detailed Observations | 68/68 PASS |

Final Result: PASS

### 9.17 HW-016 — Logical RESET During ERROR

| Verification Item | Trial 1 | Trial 2 | Trial 3 |
|---|---|---|---|
| Logical RESET During First Tone | PASS | PASS | PASS |
| ERROR Interruption | PASS | PASS | PASS |
| Remaining Tone Cancellation | PASS | PASS | PASS |
| Button SW3 Hold 3sec | PASS | PASS | PASS |
| LED1·LED2 Heartbeat | PASS | PASS | PASS |
| LED7 ON | PASS | PASS | PASS |
| LED8 ON | PASS | PASS | PASS |
| PIEZO Silence | PASS | PASS | PASS |
| Logical RESET Release | PASS | PASS | PASS |
| Automatic ERROR Restart Prevention | PASS | PASS | PASS |
| ERROR Recovery | PASS | PASS | PASS |
| Initial State Recovery | PASS | PASS | PASS |

| Summary Item | Result |
|---|---|
| Valid Trials | 3/3 |
| RESET Timing | 첫 번째 ERROR 알림음 발생 중 |
| Interrupted ERROR Tone | 3회 |
| Recovery ERROR Tone | 9회 |
| Hardware RESET During Test | 미사용 |
| Detailed Observations | 77/77 PASS |

Final Result: PASS

### 9.18 HW-017 — Recovery After RESET

#### Verification A — Hardware RESET Recovery

Hardware RESET 이후 DONE 및 ERROR 순서로 기능 복구를 검증하였다.

| Trial | Hardware RESET | DONE | ERROR | Result |
|---|---|---|---|---|
| 1 | PASS | 1회 정상 | 3회 정상 | PASS |
| 2 | PASS | 1회 정상 | 3회 정상 | PASS |
| 3 | PASS | 1회 정상 | 3회 정상 | PASS |

#### Verification B — Logical RESET Recovery

Logical RESET 이후 ERROR 및 DONE 순서로 기능 복구를 검증하였다.

| Trial | Logical RESET | ERROR | DONE | Result |
|---|---|---|---|---|
| 1 | PASS | 3회 정상 | 1회 정상 | PASS |
| 2 | PASS | 3회 정상 | 1회 정상 | PASS |
| 3 | PASS | 3회 정상 | 1회 정상 | PASS |

#### Result Summary

| Verification Item | Result |
|---|---|
| Hardware RESET Recovery | 3/3 PASS |
| Logical RESET Recovery | 3/3 PASS |
| Total Recovery Trials | 6/6 PASS |
| DONE Event Count | 6회 |
| DONE Tone Count | 6회 |
| ERROR Event Count | 6회 |
| ERROR Tone Count | 18회 |
| Automatic Restart | 없음 |
| Additional RESET Between Events | 미사용 |
| Detailed Observations | 121/121 PASS |

Final Result: PASS

### 9.19 HW-018 — Repeated RESET Stability

#### Verification A — Hardware RESET

| Trial | RESET Assert | RESET Release | PIEZO Silence | Result |
|---|---|---|---|---|
| 1 | PASS | PASS | PASS | PASS |
| 2 | PASS | PASS | PASS | PASS |
| 3 | PASS | PASS | PASS | PASS |
| 4 | PASS | PASS | PASS | PASS |
| 5 | PASS | PASS | PASS | PASS |

#### Verification B — Logical RESET

| Trial | RESET Assert | RESET Release | PIEZO Silence | Result |
|---|---|---|---|---|
| 1 | PASS | PASS | PASS | PASS |
| 2 | PASS | PASS | PASS | PASS |
| 3 | PASS | PASS | PASS | PASS |
| 4 | PASS | PASS | PASS | PASS |
| 5 | PASS | PASS | PASS | PASS |

#### Verification C — Final Function Check

| Verification Item | Actual Result |
|---|---|
| Additional RESET | 미사용 |
| DONE Tone | 정상 1회 |
| DONE Duration | 약 0.5초 |
| ERROR Tone | 정상 3회 |
| ERROR ON Duration | 약 0.2초 |
| ERROR OFF Duration | 약 0.2초 |
| Additional Sound | 없음 |
| Final State Recovery | 정상 |

#### Result Summary

| Category | Observations | PASS | FAIL |
|---|---:|---:|---:|
| Common Verification | 8 | 8 | 0 |
| Hardware RESET | 40 | 40 | 0 |
| Logical RESET | 55 | 55 | 0 |
| Final Function Check | 15 | 15 | 0 |
| Total | 118 | 118 | 0 |

Final Result: PASS

### 9.20 HW-019 — Unused Switch Effect

#### Verification A — BUS Switch

| Switch | LED Status | PIEZO | Recovery | Result |
|---|---|---|---|---|
| BUS SW1 | 정상 | 무음 | 정상 | PASS |
| BUS SW2 | 정상 | 무음 | 정상 | PASS |
| BUS SW3 | 정상 | 무음 | 정상 | PASS |
| BUS SW4 | 정상 | 무음 | 정상 | PASS |
| BUS SW5 | 정상 | 무음 | 정상 | PASS |
| BUS SW6 | 정상 | 무음 | 정상 | PASS |
| BUS SW7 | 정상 | 무음 | 정상 | PASS |
| BUS SW8 | 정상 | 무음 | 정상 | PASS |

BUS Switch Individual Verification: 8/8 PASS

#### Verification B — Button Switch

| Switch | LED Status | PIEZO | Recovery | Result |
|---|---|---|---|---|
| Button SW4 | 정상 | 무음 | 정상 | PASS |
| Button SW5 | 정상 | 무음 | 정상 | PASS |
| Button SW6 | 정상 | 무음 | 정상 | PASS |
| Button SW7 | 정상 | 무음 | 정상 | PASS |
| Button SW8 | 정상 | 무음 | 정상 | PASS |
| Button SW9 | 정상 | 무음 | 정상 | PASS |
| Button SW10 | 정상 | 무음 | 정상 | PASS |
| Button SW11 | 정상 | 무음 | 정상 | PASS |
| Button SW12 | 정상 | 무음 | 정상 | PASS |
| Button SW13 | 정상 | 무음 | 정상 | PASS |
| Button SW14 | 정상 | 무음 | 정상 | PASS |
| Button SW15 | 정상 | 무음 | 정상 | PASS |
| Button SW16 | 정상 | 무음 | 정상 | PASS |

Unused Button Switch Verification: 13/13 PASS

#### Verification C — Combined Switch Operation

| Test ID | Switch Configuration | Result |
|---|---|---|
| C-01 | BUS SW1~SW8 All ON | PASS |
| C-02 | Odd BUS Switch ON | PASS |
| C-03 | Even BUS Switch ON | PASS |
| C-04 | Button SW4 and SW5 | PASS |
| C-05 | Button SW15 and SW16 | PASS |
| C-06 | All BUS ON + Button SW4 and SW16 | PASS |

Combined Switch Verification: 6/6 PASS

#### Verification D — Normal Function Check

BUS SW1~SW8 전체 ON 상태에서 정상 기능 실행 여부를 확인하였다.

| Verification Item | Actual Result | Result |
|---|---|---|
| All BUS Switch ON | 정상 대기 상태 유지 | PASS |
| DONE Tone Count | 1회 | PASS |
| DONE Duration | 약 0.5초 | PASS |
| ERROR Tone Count | 3회 | PASS |
| ERROR ON Duration | 약 0.2초 | PASS |
| ERROR OFF Duration | 약 0.2초 | PASS |
| Logical RESET | 정상 | PASS |
| PIEZO Silence During RESET | 무음 | PASS |
| Automatic Restart | 없음 | PASS |
| Final BUS Switch State | 전체 OFF | PASS |
| Final LED and PIEZO State | 정상 | PASS |

#### HW-019 Result Summary

| Category | Observations | PASS | FAIL |
|---|---:|---:|---:|
| Common Verification | 6 | 6 | 0 |
| BUS Switch | 48 | 48 | 0 |
| Button Switch | 78 | 78 | 0 |
| Combined Switch Operation | 36 | 36 | 0 |
| Normal Function Check | 23 | 23 | 0 |
| Total | 191 | 191 | 0 |

개별 미사용 Switch 21개와 복합 Switch 조작 6가지에서 의도하지 않은 Event 실행, RESET 및 PIEZO 알림음이 발생하지 않았다.

BUS Switch 전체 ON 상태에서도 DONE, ERROR 및 Logical RESET 기능이 정상적으로 수행되었다.

Final Result: PASS

---

## 10. FPGA Board Normal Operation Reference

### 10.1 Normal LED State

| Operation | LED1 | LED2 | LED3 | LED4 | LED5 | LED6 | LED7 | LED8 |
|---|---|---|---|---|---|---|---|---|
| Hardware RESET | OFF | OFF | OFF | OFF | OFF | OFF | OFF | OFF |
| IDLE | BLINK | BLINK | OFF | OFF | OFF | OFF | OFF | ON |
| DONE Input | BLINK | BLINK | ON | OFF | ON | OFF | OFF | ON |
| ERROR Input | BLINK | BLINK | OFF | ON | OFF | ON | OFF | ON |
| Logical RESET | BLINK | BLINK | OFF | OFF | OFF | OFF | ON | ON |
| Unused Switch | BLINK | BLINK | OFF | OFF | OFF | OFF | OFF | ON |

DONE 및 ERROR 상태는 Button 입력과 Event 표시 구간이 겹치는 시점을 기준으로 한다.

Logical RESET 상태는 기존 Event 표시가 종료된 이후를 기준으로 한다.

### 10.2 Normal PIEZO State

| Operation | PIEZO Behavior |
|---|---|
| Hardware RESET | 무음 |
| IDLE | 무음 |
| DONE | 약 0.5초 알림음 1회 |
| ERROR | 약 0.2초 알림음 3회 |
| Logical RESET | 현재 알림음 중단 및 무음 |
| RESET Release | 자동 알림음 없음 |
| Unused Switch | 무음 |

### 10.3 Hardware RESET and Logical RESET Comparison

| Item | Hardware RESET | Logical RESET |
|---|---|---|
| Input | Main Board RESET | Button SW3 |
| LED1·LED2 | OFF | BLINK 유지 |
| LED3~LED6 | OFF | 기존 Event 표시 종료 후 OFF |
| LED7 | OFF | ON |
| LED8 | OFF | ON 유지 |
| Active PIEZO Tone | 중단 | 중단 |
| Remaining ERROR Tone | 취소 | 취소 |
| Automatic Restart | 없음 | 없음 |
| New Event After RESET | 정상 | 정상 |

### 10.4 Mandatory Board Configuration

    Clock Select SW : 4D
    System Clock    : 50MHz
    Piezo EN Switch : ON
    BUS SW1~SW8     : OFF (기본 대기 조건)
    Button SW1~16   : 미입력
    RESETN          : Released

Piezo EN Switch는 PIEZO 주변에 위치한 Hardware Enable Switch이다.

DONE 입력에 사용하는 Button SW1과 혼동하지 않도록 한다.

---

## 11. Previous Issues and Corrective Actions

### 11.1 Issue Information

| Item | Description |
|---|---|
| Issue ID | ISSUE-PIEZO-001 |
| Module | FACT_PIEZO_CTRL |
| Issue | PIEZO 알림음 미발생 |
| Detection Test | HW-004, HW-005 |
| Issue Classification | Hardware Configuration Issue |
| Issue Status | RESOLVED |

### 11.2 Initial Symptoms

- DONE Button 입력 정상
- ERROR Button 입력 정상
- DONE Event LED 정상
- ERROR Event LED 정상
- System Clock Heartbeat 정상
- PIEZO Tick Heartbeat 정상
- DONE 알림음 미발생
- ERROR 알림음 미발생

Event 입력 및 LED 표시 기능은 정상적으로 동작하였으나 PIEZO 출력에 의한 실제 알림음이 발생하지 않았다.

### 11.3 Direct Output Diagnostic Test

FACT_TIMER 및 FACT_PIEZO_CTRL을 우회하는 직접 출력 진단용 Top Module을 사용하였다.

Diagnostic Top Level Entity:

    FACT_PIEZO_DIRECT_TEST_TOP

#### HW-D05 — Direct Output V1.0

| Item | Result |
|---|---|
| Diagnostic Frequency | 1,000Hz |
| Compilation | PASS |
| FPGA Programming | PASS |
| Button Input | PASS |
| Diagnostic LED | PASS |
| PIEZO Sound | 무음 |
| Final Result | FAIL |

#### HW-D05A — Direct Output V1.1

| Diagnostic Frequency | PIEZO Sound | Result |
|---|---|---|
| 2,000Hz | 무음 | FAIL |
| 3,000Hz | 무음 | FAIL |
| 4,000Hz | 무음 | FAIL |

직접 출력 진단에서도 PIEZO 알림음이 발생하지 않아 Hardware Configuration 및 Board 출력 경로에 대한 추가 확인을 수행하였다.

### 11.4 Hardware Inspection

실제 HBE-Combo III Board 사진을 분석하여 PIEZO 주변에 별도의 Piezo EN Switch가 존재하는 것을 확인하였다.

초기 사진에서 Piezo EN Switch가 OFF 위치에 있었던 것으로 추정하였다.

다만 최초 OFF 상태에 대한 전기적 계측이나 별도의 직접 확인 기록은 확보하지 않았다.

### 11.5 HW-D04C — Piezo Enable Verification

Corrective Action:

1. FPGA Board 전원 OFF
2. Piezo EN Switch ON 변경
3. FPGA Board 전원 ON
4. 기존 직접 출력 검증용 V1.1 SOF 재다운로드
5. Clock Select SW 4D 확인
6. Hardware RESET 수행
7. Button SW1~SW3 개별 입력
8. PIEZO 연속음 발생 확인

| Input | Design Frequency | Actual Sound | Result |
|---|---|---|---|
| Button SW1 | 2,000Hz | 정상 연속음 | PASS |
| Button SW2 | 3,000Hz | 정상 연속음 | PASS |
| Button SW3 | 4,000Hz | 정상 연속음 | PASS |

각 Button 입력 유지 중 정상적인 연속음이 발생하였으며, Button 해제 후 초기 상태로 복귀하였다.

Final Result: PASS

### 11.6 HW-D06 — Original Test Top Recovery

직접 출력 진단 완료 이후 기존 FACT_PIEZO_CTRL_TEST_TOP을 복원하였다.

| Verification Item | Result |
|---|---|
| Original Top Level Entity | PASS |
| FACT_TIMER Source | PASS |
| FACT_PIEZO_CTRL Source | PASS |
| FACT_PIEZO_CTRL_TEST_TOP Source | PASS |
| Compilation | PASS |
| Pin Assignment | PASS |
| FPGA Programming | PASS |
| Piezo EN ON | PASS |
| Hardware RESET | PASS |
| Initial LED State | PASS |
| Initial PIEZO Silence | PASS |
| Detailed Observations | 17/17 PASS |

Final Result: PASS

### 11.7 Focused Retest Result

| Test ID | Verification Item | Result |
|---|---|---|
| HW-R004 | DONE Tone Retest | PASS after HW-R004A |
| HW-R004A | DONE Additional Sound Check | PASS |
| HW-R005 | ERROR Tone Retest | PASS |

DONE 및 ERROR 알림음의 발생 횟수, 지속 시간, 추가 알림음 방지 및 초기 상태 복귀를 확인하였다.

### 11.8 Root Cause Analysis

직접 출력 검증에서 여러 주파수 조건이 모두 무음이었으나 Piezo EN Switch를 ON으로 변경한 이후 기존 SOF에서 정상적인 알림음이 발생하였다.

또한 기존 FACT_PIEZO_CTRL_TEST_TOP 복원 이후 모든 정규 FPGA Board 검증이 PASS로 완료되었다.

따라서 최초 무음 문제는 Piezo EN 비활성화에 따른 Hardware Configuration 문제였다는 판단을 강하게 뒷받침한다.

### 11.9 Corrective Action Summary

| Item | Result |
|---|---|
| Hardware Configuration | Piezo EN ON |
| Functional RTL Modification Required | No |
| QSF Pin Modification Required | No |
| Direct Output Retest | PASS |
| Original Test Top Recovery | PASS |
| DONE Retest | PASS |
| ERROR Retest | PASS |
| Subsequent FPGA Verification | PASS |
| Issue Status | RESOLVED |

### 11.10 Preventive Action

향후 FACT_PIEZO_CTRL 검증 및 F.A.C.T. 시스템 통합 검증 시작 전 다음 항목을 필수 확인한다.

- Piezo EN Switch ON
- Clock Select SW 4D
- 최신 SOF File 사용
- 정상 Top Level Entity 확인
- PIEZO Pin Assignment 확인
- Hardware RESET 이후 정상 대기 상태 확인
- DONE 및 ERROR 기본 알림음 확인

최초 FAIL 및 진단 FAIL 기록은 삭제하지 않고 검증 이력으로 보존한다.

---

## 12. Verification Evidence

### 12.1 Evidence Directory Structure

    test_results/
    └── developer_b/
        └── FACT_PIEZO_CTRL/
            ├── FACT_PIEZO_CTRL_Verification_Report.md
            ├── hardware/
            │   ├── FACT_PIEZO_CTRL_Pin_Assignment.png
            │   ├── FACT_PIEZO_CTRL_Compilation.png
            │   ├── FACT_PIEZO_CTRL_Programming.png
            │   ├── FACT_PIEZO_CTRL_Board.jpg
            │   ├── FACT_PIEZO_CTRL_Piezo_EN.jpg
            │   ├── FACT_PIEZO_CTRL_RESET.jpg
            │   ├── FACT_PIEZO_CTRL_IDLE.jpg
            │   ├── FACT_PIEZO_CTRL_DONE.jpg
            │   ├── FACT_PIEZO_CTRL_ERROR.jpg
            │   ├── FACT_PIEZO_CTRL_Logical_RESET.jpg
            │   └── FACT_PIEZO_CTRL_HW_Result.md
            └── simulation/
                ├── run_FACT_PIEZO_CTRL_result_log_01.txt
                └── TB_FACT_PIEZO_CTRL_results.png

### 12.2 Hardware Evidence List

| Evidence ID | Recommended File Name | Description |
|---|---|---|
| HW-E01 | FACT_PIEZO_CTRL_Pin_Assignment.png | Pin Planner |
| HW-E02 | FACT_PIEZO_CTRL_Compilation.png | Compilation Result |
| HW-E03 | FACT_PIEZO_CTRL_Programming.png | FPGA Programming |
| HW-E04 | FACT_PIEZO_CTRL_Board.jpg | HBE-Combo III Board |
| HW-E05 | FACT_PIEZO_CTRL_Piezo_EN.jpg | Piezo EN ON 설정 |
| HW-E06 | FACT_PIEZO_CTRL_RESET.jpg | Hardware RESET 상태 |
| HW-E07 | FACT_PIEZO_CTRL_IDLE.jpg | 정상 대기 상태 |
| HW-E08 | FACT_PIEZO_CTRL_DONE.jpg | DONE 입력 상태 |
| HW-E09 | FACT_PIEZO_CTRL_ERROR.jpg | ERROR 입력 상태 |
| HW-E10 | FACT_PIEZO_CTRL_Logical_RESET.jpg | Logical RESET 상태 |
| HW-E11 | FACT_PIEZO_CTRL_HW_Result.md | 상세 Board 검증 기록 |

### 12.3 Simulation Evidence List

| Evidence ID | Recommended File Name | Description |
|---|---|---|
| SIM-E01 | run_FACT_PIEZO_CTRL_result_log_01.txt | ModelSim Transcript |
| SIM-E02 | TB_FACT_PIEZO_CTRL_results.png | Simulation Waveform |

### 12.4 Evidence Registration Status

| Evidence Category | Status |
|---|---|
| FPGA Board Observation Results | 확보 |
| FPGA Pin Planner 확인 | 완료 |
| Board Photo 확인 | 완료 |
| Piezo EN Corrective Action | 확인 완료 |
| Simulation Final Log Review | 확인 필요 |
| Simulation Waveform Review | 확인 필요 |
| Evidence File Registration | 실제 저장 및 등록 상태 확인 필요 |

상기 Evidence File Name은 권장 관리 파일명이다.

실제 파일명, 파일 존재 여부 및 GitHub 등록 여부를 확인한 후 Evidence List를 최종 확정한다.

정지 사진만으로 알림음의 발생 횟수 및 지속 시간을 증명할 수 없으므로 해당 기능은 상세 검증 기록과 함께 관리한다.

---

## 13. Verification Limitations and Pending Items

### 13.1 Verification Limitations

본 FPGA Board 검증은 실제 HBE-Combo III Board에서 Button Switch, LED 및 PIEZO 알림음을 관찰하는 기능 검증 방식으로 수행하였다.

다음 항목은 직접적인 정밀 계측 결과가 아니다.

| Item | Limitation |
|---|---|
| System Clock | 50MHz 설정 및 Heartbeat 확인 |
| PIEZO Tick | 10kHz 설계 설정 및 Heartbeat 확인 |
| DONE Frequency | 1,000Hz 설계 기준 |
| ERROR Frequency | 500Hz 설계 기준 |
| Tone Duration | 실제 Board 관찰에 의한 근사값 |
| RESET Response Time | 정밀 응답 지연 미계측 |
| Internal FSM | 내부 상태 신호 직접 미계측 |
| Internal Counter | 내부 Counter 신호 직접 미계측 |
| Simultaneous Event | 동일 Clock Cycle 입력 여부 미확정 |
| Repeated Operation | 지정된 반복 횟수에 한정 |
| Unused Switch | 지정된 개별 및 복합 조작 조건에 한정 |
| ERROR RESET Timing | 첫 번째 알림음 발생 중 RESET 검증 |
| Long-Term Reliability | 장시간 내구성 시험 미수행 |
| System Integration | 전체 F.A.C.T. 통합 검증 별도 필요 |

### 13.2 Pending Items

| Item ID | Description | Status |
|---|---|---|
| P-001 | ModelSim 최종 Transcript 확인 | PENDING CONFIRMATION |
| P-002 | ModelSim Waveform 확인 | PENDING CONFIRMATION |
| P-003 | Simulation Evidence 등록 상태 확인 | TO BE CONFIRMED |
| P-004 | Hardware Evidence 등록 상태 확인 | TO BE CONFIRMED |
| P-005 | 최종 Verification Report GitHub 등록 | TO BE CONFIRMED |
| P-006 | 최신 RTL 및 공식 Verification Plan 대조 | TO BE CONFIRMED |
| P-007 | F.A.C.T. System Integration Verification | FUTURE WORK |

### 13.3 Optional Additional Verification

정밀한 전기적 특성 검증이 필요한 경우 다음 항목을 별도로 수행할 수 있다.

- Oscilloscope를 이용한 PIEZO 출력 주파수 측정
- DONE 및 ERROR 출력 지속 시간 정밀 측정
- Hardware RESET 응답 지연 측정
- Logical RESET 응답 지연 측정
- SignalTap을 이용한 내부 FSM 및 Counter 관찰
- ERROR 두 번째 및 세 번째 알림음 구간 RESET 검증
- ERROR OFF 구간 RESET 검증
- 장시간 반복 Event 입력 시험

상기 항목은 이번 정규 FPGA Board Test Case 20개의 최종 PASS 판정과 별도로 관리한다.

---

## 14. Final Verification Result

### 14.1 FPGA Board Final Test Case Summary

| Test ID | Verification Item | Final Result |
|---|---|---|
| HW-000 | Verification Environment | PASS |
| HW-001 | Hardware RESET Assert | PASS |
| HW-002 | Hardware RESET Release | PASS |
| HW-003 | Clock and Tick Heartbeat | PASS |
| HW-004 | DONE Tone | RETEST PASS |
| HW-005 | ERROR Tone | RETEST PASS |
| HW-006 | Repeated DONE | PASS |
| HW-007 | Repeated ERROR | PASS |
| HW-008 | DONE Input Hold | PASS |
| HW-009 | ERROR Input Hold | PASS |
| HW-010 | ERROR Priority | PASS |
| HW-011 | DONE During ERROR | PASS |
| HW-012 | Simultaneous Event | PASS |
| HW-013 | Hardware RESET During DONE | PASS |
| HW-014 | Hardware RESET During ERROR | PASS |
| HW-015 | Logical RESET During DONE | PASS |
| HW-016 | Logical RESET During ERROR | PASS |
| HW-017 | Recovery After RESET | PASS |
| HW-018 | Repeated RESET Stability | PASS |
| HW-019 | Unused Switch Effect | PASS |

### 14.2 FPGA Board Verification Statistics

| Item | Result |
|---|---:|
| Total Planned Test Cases | 20 |
| Completed Test Cases | 20 |
| Final PASS | 20 |
| Unresolved FAIL | 0 |
| Pending FPGA Test Cases | 0 |
| Historical Failed Regular Test Cases | 2 |
| Resolved Regular Test Cases | 2 |
| Final Pass Rate | 100% |
| Verification Progress | 100% |

Pass Rate:

    PASS Rate = (20 / 20) x 100
              = 100%

### 14.3 Functional Category Summary

| Verification Category | PASS | Total | Result |
|---|---:|---:|---|
| Environment and Basic Operation | 4 | 4 | PASS |
| DONE and ERROR Tone | 2 | 2 | PASS |
| Repeated Input and Input Hold | 4 | 4 | PASS |
| Event Priority and Conflict | 3 | 3 | PASS |
| Hardware RESET During Operation | 2 | 2 | PASS |
| Logical RESET During Operation | 2 | 2 | PASS |
| Recovery and RESET Stability | 2 | 2 | PASS |
| Unused Switch Effect | 1 | 1 | PASS |
| Total | 20 | 20 | PASS |

### 14.4 RESET Verification Summary

| Test ID | Detailed Observations | Result |
|---|---:|---|
| HW-013 | 58/58 | PASS |
| HW-014 | 67/67 | PASS |
| HW-015 | 68/68 | PASS |
| HW-016 | 77/77 | PASS |
| HW-017 | 121/121 | PASS |
| HW-018 | 118/118 | PASS |
| Total | 509/509 | PASS |

### 14.5 Unused Switch Verification Summary

| Category | Result |
|---|---|
| Individual BUS Switch | 8/8 PASS |
| Individual Button Switch | 13/13 PASS |
| Combined Switch Operation | 6/6 PASS |
| Normal Function Under All BUS ON | PASS |
| Detailed Observations | 191/191 PASS |

### 14.6 Historical Issue Summary

| Item | Result |
|---|---|
| Issue ID | ISSUE-PIEZO-001 |
| Initial Issue | PIEZO Sound Not Generated |
| Identified Cause | Piezo EN Configuration Issue |
| Corrective Action | Piezo EN Switch ON |
| Direct Output Verification | PASS after correction |
| Original RTL Board Verification | PASS |
| Issue Status | RESOLVED |

### 14.7 Developer B Peripheral Verification Summary

| Module | ModelSim | FPGA Board |
|---|---|---|
| FACT_TIMER | 12/12 PASS | 7/7 PASS |
| FACT_STEP_MOTOR | 16/16 PASS | 13/13 PASS |
| FACT_PIEZO_CTRL | Final Result Confirmation Required | 20/20 PASS |
| Confirmed Total | 28/28 PASS | 40/40 PASS |

Developer B Confirmed Verification Result:

    ModelSim Confirmed PASS : 28
    FPGA Board PASS         : 40
    Total Confirmed PASS    : 68

FACT_PIEZO_CTRL의 ModelSim 최종 결과는 확인된 합계에서 제외하였다.

### 14.8 Final Verification Conclusion

FACT_PIEZO_CTRL Module에 대한 실제 HBE-Combo III FPGA Board 기능 검증을 완료하였다.

DONE 및 ERROR 알림음 발생 기능, 반복 입력 처리, Button 입력 유지, ERROR 우선순위, Event 충돌 처리, Hardware RESET, Logical RESET, RESET 이후 기능 복구 및 미사용 Switch 영향 검증에서 모두 정상적인 동작을 확인하였다.

초기 검증 과정에서 발생한 PIEZO 무음 문제는 Piezo EN Switch 활성화 조치를 통해 해결하였으며, 기존 기능 RTL 및 Pin Assignment를 변경하지 않고 정상적인 PIEZO 동작을 확인하였다.

최초 FAIL이 발생한 HW-004 및 HW-005는 집중 재검증을 통해 PASS로 전환되었다.

최종 정규 FPGA Board 검증 결과는 다음과 같다.

    ==================================================
              F.A.C.T. VERIFICATION RESULT
    ==================================================

    Module           : FACT_PIEZO_CTRL
    Developer        : Developer B
    FPGA Board       : HBE-Combo III
    Verification Date: 2026.12.08

    System Clock     : 50MHz
    Clock Select SW  : 4D
    Piezo EN Switch  : ON

    Total Test Cases : 20
    PASS             : 20
    Unresolved FAIL  : 0
    Pending          : 0

    Pass Rate        : 100%

    Hardware Issue   : RESOLVED

    FPGA Result      : FINAL PASS
    FPGA Status      : COMPLETE

    ModelSim Status  : FINAL RESULT CONFIRMATION
                       REQUIRED

    ==================================================

**FINAL FPGA BOARD VERIFICATION RESULT: 20/20 PASS**

**FPGA BOARD VERIFICATION STATUS: COMPLETE**

전체 Module 검증의 최종 종료 판정은 ModelSim 결과 및 검증 증빙 자료 확인 이후 수행한다.

---

## 15. Revision History

| Version | Date | Developer | Description |
|---|---|---|---|
| V1.0 | 2026.12.08 | Developer B | Initial Verification Report |
| V1.0 | 2026.12.08 | Developer B | FPGA Board HW-000~HW-019 Result |
| V1.0 | 2026.12.08 | Developer B | PIEZO Sound Issue Analysis |
| V1.0 | 2026.12.08 | Developer B | Piezo EN Corrective Action |
| V1.0 | 2026.12.08 | Developer B | Final FPGA Board 20/20 PASS |

---

**Project:** F.A.C.T.

**Module:** FACT_PIEZO_CTRL

**Developer:** Developer B

**Document Version:** V1.0

**FPGA Board Verification:** COMPLETE

**Final FPGA Board Result:** 20/20 PASS (100%)

**End of Document**
