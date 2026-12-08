# FACT_TIMER Verification Report

---

## SECTION 01. Document Information

| Item | Description |
|---|---|
| Project Name | F.A.C.T. |
| Document Name | FACT_TIMER Verification Report |
| File Name | FACT_TIMER_Verification_Report.md |
| Module Name | FACT_TIMER |
| Developer | Developer B |
| Document Version | V1.0 |
| Verification Date | 2026.12.08 |
| Simulation Result | PASS |
| FPGA Functional Test Result | PASS |
| Document Status | Functional Verification Complete |
| Final Design Approval | PENDING |

---

## SECTION 02. Verification Objective

본 문서는 F.A.C.T. 프로젝트의 FACT_TIMER Module에 대한 RTL Simulation 및 실제 FPGA Board 기능 검증 결과를 기록하기 위해 작성한다.

주요 검증 목적은 다음과 같다.

- System Clock 기반 Timer 동작 확인
- Timer Enable Signal 생성 기능 확인
- Hardware RESET 동작 확인
- RESET 해제 이후 정상 동작 확인
- Timer Counter 반복 동작 확인
- FPGA Board LED 출력 확인
- LED 점멸 주기 확인
- 연속 동작 안정성 확인
- 동작 중 Hardware RESET 검증
- 반복 Hardware RESET 검증

---

## SECTION 03. Verification Environment

### 3.1. Software Environment

| Item | Configuration |
|---|---|
| Operating System | Windows |
| HDL | Verilog-2001 |
| FPGA Design Tool | Quartus II 13.0.1 SP1 |
| Simulation Tool | ModelSim ALTERA STARTER EDITION 10.1d |
| Version Control | Git / GitHub |
| Terminal | Git Bash (MINGW64) |

### 3.2. Hardware Environment

| Item | Configuration |
|---|---|
| FPGA Board | HBE-Combo III |
| FPGA Programmer | USB-Blaster |
| System Clock Design Frequency | 50MHz |
| Clock Period (Design Value) | 20ns |
| RESET Signal | RESETN |
| RESET Polarity | Active Low |
| RESET Button | Main Board RESET |
| LED Output | LED1 ~ LED8 |
| Verification Method | LED Observation / Stopwatch |

### 3.3. Verification Source Files

| File Name | Description |
|---|---|
| FACT_TIMER.v | Timer RTL Module |
| FACT_TIMER_README.md | Module Design Description |
| TB_FACT_TIMER.v | Simulation Testbench |
| run_FACT_TIMER.do | ModelSim Execution Script |
| FACT_TIMER_TEST_TOP.v | FPGA Board Test Top |
| Quartus QSF File | FPGA Pin Assignment |

---

## SECTION 04. FACT_TIMER Interface

FACT_TIMER는 단일 System Clock을 기반으로 각 Peripheral Module에서 사용할 Timer Enable Signal을 생성하는 Module이다.

### 4.1. Input Signal

| Signal | Direction | Description |
|---|---|---|
| CLK | Input | System Clock |
| RESETN | Input | Active Low Hardware RESET |

### 4.2. Output Signal

| Signal | Direction | Description |
|---|---|---|
| debounce_en | Output | Debounce Timing Enable |
| scan_en | Output | Scan Timing Enable |
| motor_step_en | Output | Step Motor Timing Enable |
| piezo_tick_en | Output | Piezo Timing Enable |
| lcd_tick_en | Output | LCD Timing Enable |

### 4.3. Functional Block Diagram

```text
                       FACT_TIMER
              +---------------------------+
              |                           |
CLK --------->| System Clock              |
RESETN ------>| Hardware RESET            |
              |                           |
              | Timer Counter             |----> debounce_en
              | Timer Counter             |----> scan_en
              | Timer Counter             |----> motor_step_en
              | Timer Counter             |----> piezo_tick_en
              | Timer Counter             |----> lcd_tick_en
              |                           |
              +---------------------------+
```

본 Interface는 기존 개발 과정에서 논의한 설계 기준이다. 최종 RTL 원문 및 공식 Interface Definition 문서와 대조가 필요하다.

---

## SECTION 05. Timer Parameter Configuration

### 5.1. Hardware Design Configuration

System Clock 설계 기준은 다음과 같다.

```text
CLK_FREQ_HZ = 50000000
```

| Timer Signal | Target Frequency | Target Period | Divider |
|---|---:|---:|---:|
| debounce_en | 1kHz | 1ms | 50,000 |
| scan_en | 1kHz | 1ms | 50,000 |
| motor_step_en | 100Hz | 10ms | 500,000 |
| piezo_tick_en | 10kHz | 100us | 5,000 |
| lcd_tick_en | 1MHz | 1us | 50 |

### 5.2. Timer Calculation

```text
Clock Period = 1 / System Clock Frequency

Timer Divider = System Clock Frequency / Target Frequency

Timer Period = Timer Divider / System Clock Frequency
```

50MHz System Clock에서 1 Clock Cycle은 다음과 같다.

```text
Clock Period = 20ns
```

Timer Enable Pulse Width의 설계 목표는 1 Clock Cycle이다.

```text
Target Enable Pulse Width = 20ns
```

위 수치는 설계 목표 및 이론적 계산값이며 실제 FPGA 내부 신호의 정밀 측정값은 아니다.

---

## SECTION 06. ModelSim Verification Result

### 6.1. Simulation Configuration

Simulation 수행 시간 단축을 위해 축소된 Clock Frequency 및 Timer Divider 환경을 사용하였다.

| Parameter | Simulation Value |
|---|---:|
| CLK_FREQ_HZ | 10000 |
| Debounce Divider | 10 |
| Scan Divider | 20 |
| Motor Divider | 100 |
| Piezo Divider | 5 |
| LCD Divider | 2 |

### 6.2. Simulation Test Items

| Test No. | Verification Item | Result |
|---|---|---|
| SIM-001 | Hardware RESET | PASS |
| SIM-002 | RESET Release | PASS |
| SIM-003 | Debounce Enable | PASS |
| SIM-004 | Scan Enable | PASS |
| SIM-005 | Motor Step Enable | PASS |
| SIM-006 | Piezo Tick Enable | PASS |
| SIM-007 | LCD Tick Enable | PASS |
| SIM-008 | Enable Pulse Width | PASS |
| SIM-009 | Counter Wrap-Around | PASS |
| SIM-010 | Runtime RESET | PASS |
| SIM-011 | Invalid Parameter Handling | PASS |
| SIM-012 | Repeated Timer Operation | PASS |

상기 Test No. 및 항목명은 기존 검증 진행 내용을 기반으로 정리한 것이다. 원본 Testbench 및 Simulation Log의 실제 Test Case 명칭과 순서는 추가 대조가 필요하다.

### 6.3. Simulation Summary

```text
========================================
FACT_TIMER SIMULATION RESULT
========================================
TOTAL TEST CASES : 12
PASS             : 12
FAIL             : 0
FINAL RESULT     : PASS
========================================
```

| Item | Result |
|---|---|
| RTL Compilation | PASS |
| Testbench Compilation | PASS |
| Simulation Test Cases | 12 |
| PASS | 12 |
| FAIL | 0 |
| Pass Rate | 100% |
| Reported Simulation End Time | 220.450001ms |
| Final Result | PASS |

위 Summary는 기존에 보고된 Simulation 결과를 재정리한 것으로 원본 Transcript를 그대로 복사한 것은 아니다.

### 6.4. ModelSim Script Revision

| Item | Description |
|---|---|
| Script | run_FACT_TIMER.do |
| Revision | V1.1 |
| Previous Issue | Incorrect Project Root Detection |
| Corrective Action | Project Root Search Based on Current Working Directory |
| Git Commit | f842226 |
| Commit Message | Fix and verify FACT_TIMER ModelSim script V1.1 |
| Verification Result | PASS |

---

## SECTION 07. FPGA Pin Assignment

### 7.1. Pin Assignment Configuration

| Signal | Direction | FPGA Pin |
|---|---|---|
| CLK | Input | PIN_N2 |
| RESETN | Input | PIN_C5 |
| LED[0] | Output | PIN_AE11 |
| LED[1] | Output | PIN_AE10 |
| LED[2] | Output | PIN_AF9 |
| LED[3] | Output | PIN_AF8 |
| LED[4] | Output | PIN_AF7 |
| LED[5] | Output | PIN_AF6 |
| LED[6] | Output | PIN_AF5 |
| LED[7] | Output | PIN_B3 |

### 7.2. Pin Assignment Verification

| Verification Item | Result |
|---|---|
| CLK Pin Assignment | PASS |
| RESETN Pin Assignment | PASS |
| LED Pin Assignment | PASS |
| Assigned Location / Fitter Location Match | PASS |

기존 Quartus Pin Planner 확인 결과를 기준으로 총 10개 Signal의 Assigned Location과 Fitter Location이 일치하였다.

최종 QSF 원문 및 Board Pin Map과의 대조는 별도로 수행한다.

---

## SECTION 08. FPGA Board Verification Plan

| Test ID | Verification Item | Result |
|---|---|---|
| HW-000 | FPGA Board Power and Connection | PASS |
| HW-001 | Hardware RESET Assertion | PASS |
| HW-002 | Hardware RESET Release | PASS |
| HW-003 | LED Blinking Period | PASS |
| HW-004 | Continuous Operation | PASS |
| HW-005 | Runtime Hardware RESET | PASS |
| HW-006 | Repeated Hardware RESET | PASS |

---

## SECTION 09. FPGA Board Detailed Verification Result

### 9.1. HW-000 — FPGA Board Power and Connection

#### Objective

FPGA Board 전원 공급 상태 및 FPGA Programming을 위한 연결 상태를 확인한다.

#### Verification Result

| Item | Result |
|---|---|
| FPGA Board Power | PASS |
| USB-Blaster Connection | PASS |
| FPGA Test Top Operation | PASS |

#### Final Result

```text
HW-000 : PASS
```

---

### 9.2. HW-001 — Hardware RESET Assertion

#### Objective

Hardware RESET 인가 시 FPGA Test Top의 LED 출력이 초기화되는지 확인한다.

#### Test Condition

```text
RESET Button : Main Board RESET
RESET State  : Asserted
```

#### Verification Result

| LED | Expected | Actual | Result |
|---|---|---|---|
| LED1 | OFF | OFF | PASS |
| LED2 | OFF | OFF | PASS |
| LED3 | OFF | OFF | PASS |
| LED4 | OFF | OFF | PASS |
| LED5 | OFF | OFF | PASS |
| LED6 | OFF | OFF | PASS |
| LED7 | OFF | OFF | PASS |
| LED8 | OFF | OFF | PASS |

#### Analysis

Hardware RESET 인가 시 LED1부터 LED8까지 모두 OFF 상태로 전환되었다.

외부 출력 기준의 Hardware RESET 초기화 동작이 정상적으로 수행되었다.

#### Final Result

```text
HW-001 : PASS
```

---

### 9.3. HW-002 — Hardware RESET Release

#### Objective

Hardware RESET 해제 이후 FACT_TIMER가 정상 동작 상태로 복귀하는지 확인한다.

#### Verification Result

| LED | Expected | Actual | Result |
|---|---|---|---|
| LED1 | BLINK | BLINK | PASS |
| LED2 | BLINK | BLINK | PASS |
| LED3 | BLINK | BLINK | PASS |
| LED4 | BLINK | BLINK | PASS |
| LED5 | BLINK | BLINK | PASS |
| LED6 | BLINK | BLINK | PASS |
| LED7 | ON | ON | PASS |
| LED8 | ON | ON | PASS |

#### Analysis

RESET 해제 이후 LED1~LED6은 정상적으로 점멸하였으며 LED7과 LED8은 ON 상태로 전환되었다.

이전에 발생한 LED8 미점등 현상은 재현되지 않았다.

#### Final Result

```text
HW-002 : PASS
```

---

### 9.4. HW-003 — LED Blinking Period

#### Objective

LED1~LED6의 반복 점멸 주기 및 LED7~LED8의 점등 유지 상태를 확인한다.

#### Test Condition

```text
Measurement Method : Stopwatch
Measurement Cycles : 10 Cycles per LED
```

#### Verification Result

| LED | 10-Cycle Time | Average Period | Frequency | Result |
|---|---:|---:|---:|---|
| LED1 | 10s | 1.000s | 1Hz | PASS |
| LED2 | 10s | 1.000s | 1Hz | PASS |
| LED3 | 10s | 1.000s | 1Hz | PASS |
| LED4 | 10s | 1.000s | 1Hz | PASS |
| LED5 | 10s | 1.000s | 1Hz | PASS |
| LED6 | 10s | 1.000s | 1Hz | PASS |
| LED7 | ON | N/A | N/A | PASS |
| LED8 | ON | N/A | N/A | PASS |

#### Calculation

```text
Average Period = 10-Cycle Time / 10

Average Period = 10s / 10

Average Period = 1s

Blinking Frequency = 1 / Average Period

Blinking Frequency = 1Hz
```

#### Analysis

LED1~LED6의 평균 점멸 주기는 측정값 기준으로 모두 약 1초이다.

LED7과 LED8은 ON 상태를 유지하였다.

측정 결과상 LED 간 점멸 주기 차이는 발견되지 않았다.

단, Stopwatch 측정 오차보다 작은 주기 편차와 Duty Cycle은 확인하지 않았다.

최신 Test Top의 Counter 설정값과 비교하는 정밀 검증은 별도로 수행한다.

#### Final Result

```text
HW-003 : PASS
```

---

### 9.5. HW-004 — Continuous Operation

#### Objective

FACT_TIMER가 연속 동작 중 비정상적인 LED 출력 또는 동작 정지 현상을 발생시키는지 확인한다.

#### Test Condition

```text
Continuous Operation Time : 60 Seconds
Observation Points        : 10s, 30s, 60s
```

#### Verification Result

| Observation Time | LED1~LED6 | LED7 | LED8 | Result |
|---|---|---|---|---|
| 10 Seconds | Normal Blinking | ON | ON | PASS |
| 30 Seconds | Normal Blinking | ON | ON | PASS |
| 60 Seconds | Normal Blinking | ON | ON | PASS |

#### Additional Result

```text
Abnormal Operation : NONE
Special Notes      : NONE
```

#### Analysis

60초 연속 동작 시험에서 LED1~LED6은 정상 점멸 상태를 유지하였으며 LED7과 LED8은 ON 상태를 유지하였다.

시험 범위 내에서 Counter 정지로 의심되는 외부 출력 이상이나 비정상 동작이 보고되지 않았다.

본 시험은 단시간 연속 기능 검증이며 장기 신뢰성 검증을 의미하지 않는다.

#### Final Result

```text
HW-004 : PASS
```

---

### 9.6. HW-005 — Runtime Hardware RESET

#### Objective

FACT_TIMER 정상 동작 중 Hardware RESET을 인가하여 초기화 및 재동작 기능을 확인한다.

#### Test Condition

```text
RESET Button : Main Board RESET
Test Method  : RESET During Normal Operation
```

#### Verification Result

| LED | Before RESET | During RESET | After RESET | Result |
|---|---|---|---|---|
| LED1 | BLINK | OFF | BLINK | PASS |
| LED2 | BLINK | OFF | BLINK | PASS |
| LED3 | BLINK | OFF | BLINK | PASS |
| LED4 | BLINK | OFF | BLINK | PASS |
| LED5 | BLINK | OFF | BLINK | PASS |
| LED6 | BLINK | OFF | BLINK | PASS |
| LED7 | ON | OFF | ON | PASS |
| LED8 | ON | OFF | ON | PASS |

#### Additional Result

```text
Total LED State Checks : 24
Expected State Matches : 24
State Mismatches       : 0
Abnormal Operation     : NONE
Special Notes          : NONE
```

#### Analysis

정상 동작 중 Hardware RESET 인가 시 LED1~LED8이 모두 OFF 상태로 전환되었다.

RESET 해제 이후 LED1~LED6의 정상 점멸 및 LED7~LED8의 정상 점등 상태가 복구되었다.

외부 출력 기준의 Runtime RESET 기능이 정상적으로 동작하였다.

#### Final Result

```text
HW-005 : PASS
```

---

### 9.7. HW-006 — Repeated Hardware RESET

#### Objective

Hardware RESET 반복 인가 및 해제 시 정상 초기화와 재동작이 유지되는지 확인한다.

#### Test Condition

| Item | Configuration |
|---|---|
| RESET Button | Main Board RESET |
| RESET Hold Time | 3 Seconds |
| Observation Time After RESET | 5 Seconds |
| Repeat Count | 5 |
| Expected Result | All Cycles PASS |

#### Verification Result

| Cycle | RESET Assertion | RESET Release | Result |
|---|---|---|---|
| Cycle 01 | PASS | PASS | PASS |
| Cycle 02 | PASS | PASS | PASS |
| Cycle 03 | PASS | PASS | PASS |
| Cycle 04 | PASS | PASS | PASS |
| Cycle 05 | PASS | PASS | PASS |

#### Test Summary

```text
========================================
HW-006 REPEATED RESET TEST RESULT
========================================
TOTAL CYCLES       : 5
RESET ASSERT PASS  : 5
RESET RELEASE PASS : 5
PASS               : 5
FAIL               : 0
ABNORMAL OPERATION : NONE
SPECIAL NOTES      : NONE
FINAL RESULT       : PASS
========================================
```

#### Analysis

총 5회의 Hardware RESET 반복 시험에서 정상 초기화 및 정상 동작 복귀가 확인되었다.

RESET 해제 이후 LED8 미점등 문제는 재현되지 않았다.

반복 RESET 시험 범위 내에서 비정상 동작이 발견되지 않았다.

#### Final Result

```text
HW-006 : PASS
```

---

## SECTION 10. FPGA Board Normal Operation Reference

| LED | RESET Assertion | RESET Release | Blinking Period |
|---|---|---|---|
| LED1 | OFF | BLINK | Approx. 1s |
| LED2 | OFF | BLINK | Approx. 1s |
| LED3 | OFF | BLINK | Approx. 1s |
| LED4 | OFF | BLINK | Approx. 1s |
| LED5 | OFF | BLINK | Approx. 1s |
| LED6 | OFF | BLINK | Approx. 1s |
| LED7 | OFF | ON | N/A |
| LED8 | OFF | ON | N/A |

향후 FPGA Board 재검증 및 Regression Test 수행 시 상기 LED 상태를 비교 기준으로 사용한다.

---

## SECTION 11. Previous Issues and Corrective Actions

### 11.1. ModelSim Project Root Detection Issue

| Item | Description |
|---|---|
| Issue | Incorrect Project Root Detection |
| Symptom | RTL / Testbench File Path Error |
| Corrective Action | Project Root Search Logic Modification |
| Script Revision | V1.1 |
| Git Commit | f842226 |
| Retest Result | PASS |
| Status | RESOLVED |

### 11.2. LED8 RESET Release Issue

| Item | Description |
|---|---|
| Issue | LED8 Not Turned ON After RESET Release |
| Expected Result | LED8 ON |
| Previous Result | LED8 OFF |
| Current Result | LED8 ON |
| HW-002 Retest | PASS |
| HW-005 Retest | PASS |
| HW-006 Retest | PASS |
| Reproduction | NOT REPRODUCED |
| Root Cause | NOT CONFIRMED |

현재 FPGA Board 검증에서는 LED8 미점등 현상이 재현되지 않았다.

다만 이전 RTL과 현재 RTL의 변경 사항을 직접 비교하지 않았으므로 정확한 오류 원인 및 수정 사항은 확정하지 않는다.

---

## SECTION 12. Verification Evidence

### 12.1. Simulation Evidence

| Evidence File | Description | Registration Status |
|---|---|---|
| run_FACT_TIMER_result_log_01.txt | ModelSim Execution Log | TO BE CONFIRMED |
| TB_FACT_TIMER_results.png | ModelSim Waveform Capture | TO BE CONFIRMED |

### 12.2. Hardware Evidence

| Evidence File | Description | Registration Status |
|---|---|---|
| FACT_TIMER_001.jpg | FPGA Board Operation Photo | TO BE CONFIRMED |
| FACT_TIMER_Pin_Assignment.png | Quartus Pin Planner Capture | TO BE REGISTERED |

### 12.3. Evidence Directory

```text
test_results/developer_b/FACT_TIMER/
|
|-- FACT_TIMER_Verification_Report.md
|
|-- simulation/
|   |-- run_FACT_TIMER_result_log_01.txt
|   `-- TB_FACT_TIMER_results.png
|
`-- hardware/
    |-- FACT_TIMER_001.jpg
    `-- FACT_TIMER_Pin_Assignment.png
```

상기 파일명 및 Directory는 검증 증빙 자료의 권장 관리 구조이다.

실제 파일명, 파일 존재 여부 및 GitHub 등록 여부를 확인한 후 본 Section을 갱신한다.

---

## SECTION 13. Verification Limitations and Pending Items

### 13.1. Completed Verification

- RTL Simulation 기능 검증
- Timer Enable 반복 동작 Simulation
- Hardware RESET 인가 검증
- Hardware RESET 해제 검증
- FPGA Board LED 점멸 주기 검증
- FPGA Board 60초 연속 동작 검증
- Runtime Hardware RESET 검증
- Hardware RESET 5회 반복 검증

### 13.2. Pending Verification

| Item | Verification Status |
|---|---|
| Actual 50MHz Clock Frequency Measurement | PENDING |
| Debounce Enable Frequency Measurement | PENDING |
| Scan Enable Frequency Measurement | PENDING |
| Motor Step Enable Frequency Measurement | PENDING |
| Piezo Tick Enable Frequency Measurement | PENDING |
| LCD Tick Enable Frequency Measurement | PENDING |
| Actual 20ns Enable Pulse Width Measurement | PENDING |
| Latest RTL / Test Top Source Review | PENDING |
| Original Simulation Log Cross-Check | PENDING |
| Peripheral Integration Test | PENDING |
| System Integration Test | PENDING |
| Long-Term Reliability Test | PENDING |

### 13.3. Verification Limitations

ModelSim 검증은 축소된 Parameter 환경에서 수행되었다.

FPGA Board 검증은 LED 출력 관찰 및 Stopwatch 측정을 기반으로 수행되었다.

따라서 실제 FPGA 내부 Timer Enable Signal의 정확한 주파수 및 Pulse Width는 본 검증 결과만으로 확정할 수 없다.

60초 연속 동작 시험 및 5회 반복 RESET 시험은 추가 기능 검증 조건이며 장기 신뢰성 시험을 대체하지 않는다.

본 문서는 기존에 보고된 검증 결과를 기반으로 작성되었으며 최신 RTL, Testbench, Test Top, QSF 및 원본 Simulation Log와의 최종 대조가 필요하다.

---

## SECTION 14. Final Verification Result

### 14.1. Simulation Summary

| Item | Result |
|---|---|
| Total Test Cases | 12 |
| PASS | 12 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | PASS |

### 14.2. FPGA Board Summary

| Item | Result |
|---|---|
| Total Test Cases | 7 |
| PASS | 7 |
| FAIL | 0 |
| Pass Rate | 100% |
| Final Result | PASS |

### 14.3. Overall Functional Verification Summary

| Verification Type | Total | PASS | FAIL |
|---|---:|---:|---:|
| ModelSim Simulation | 12 | 12 | 0 |
| FPGA Board Functional Test | 7 | 7 | 0 |
| TOTAL | 19 | 19 | 0 |

```text
========================================
FACT_TIMER VERIFICATION SUMMARY
========================================
SIMULATION RESULT     : PASS
FPGA FUNCTIONAL TEST  : PASS

TOTAL TEST CASES      : 19
TOTAL PASS            : 19
TOTAL FAIL            : 0

FUNCTIONAL RESULT     : PASS
FUNCTIONAL STATUS     : COMPLETE

PRECISION VERIFICATION: PENDING
INTEGRATION TEST      : PENDING
FINAL DESIGN APPROVAL : PENDING
========================================
```

### 14.4. Final Conclusion

FACT_TIMER Module에 대한 ModelSim Simulation 및 FPGA Board LED 기반 기능 검증 결과, 수행된 총 19개 검증 항목에서 모두 PASS 결과를 확보하였다.

Hardware RESET 인가 및 해제, LED 점멸 주기, 연속 동작, 동작 중 RESET 및 반복 RESET 기능에서 비정상 동작이 발견되지 않았다.

이전 FPGA Board 검증에서 발생한 LED8 미점등 문제는 현재 검증에서 재현되지 않았다.

현재 수행된 기능 검증 범위에서는 RTL 수정이 필요한 오류가 발견되지 않았다.

실제 Timer Enable Signal의 정밀 측정과 Peripheral 및 System Integration Test는 후속 검증 단계에서 수행한다.

**FINAL FUNCTIONAL VERIFICATION RESULT: PASS**

---

## SECTION 15. Revision History

| Version | Date | Author | Description |
|---|---|---|---|
| V1.0 | 2026.12.08 | Developer B | Initial Verification Report. ModelSim 12/12 PASS and FPGA Board HW-000~HW-006 7/7 PASS. |

---

**F.A.C.T. Project**

**FACT_TIMER Module Verification Report**

**End of Document**
