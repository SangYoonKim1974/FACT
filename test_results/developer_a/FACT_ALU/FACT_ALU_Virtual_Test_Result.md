# F.A.C.T.
# FACT_ALU_TEST_TOP Virtual Simulator Test Result

---

## 1. Document Information

| Item | Description |
|---|---|
| Project | F.A.C.T. |
| Document | FACT_ALU_TEST_TOP Virtual Simulator Test Result |
| File Name | FACT_ALU_Virtual_Test_Result.md |
| Version | V1.0 |
| Date | 2026.12.08 |
| Developer | Developer A |
| RTL Module | FACT_ALU |
| Test TOP Module | FACT_ALU_TEST_TOP |
| Test Environment | Virtual Simulator |
| Reference FPGA Board | HBE-Combo III |
| HDL | Verilog-2001 |
| Status | COMPLETED |
| Final Result | ALL PASS |

---

## 2. 검증 목적 (Test Objective)

본 문서는 F.A.C.T. 프로젝트의 CORE RTL 모듈인 FACT_ALU에 대하여 FACT_ALU_TEST_TOP 기반 가상 시뮬레이터를 이용한 기능 검증 결과를 기록하기 위해 작성한다.

주요 검증 목적은 다음과 같다.

- BUS Switch 입력 데이터 할당 확인
- 현재 생산 수량 입력 기능 확인
- 목표 생산 수량 입력 기능 확인
- 다음 생산 수량 연산 기능 확인
- 목표 수량 유효성 판단 확인
- 목표 수량 도달 판단 확인
- 다음 수량의 목표 도달 판단 확인
- 최대 수량 및 Overflow 처리 확인
- LED1~8 출력 Mapping 확인
- 정상 입력 및 경계값 검증
- FPGA 실제 보드 검증을 위한 사전 검토

---

## 3. 검증 대상 (Test Target)

### 3.1. RTL Module

| Item | Description |
|---|---|
| Module Name | FACT_ALU |
| Source File | FACT_ALU.v |
| Directory | rtl/core/ |
| Function | 생산 수량 연산 및 목표 수량 비교 |

### 3.2. Hardware Test TOP

| Item | Description |
|---|---|
| Module Name | FACT_ALU_TEST_TOP |
| Source File | FACT_ALU_TEST_TOP.v |
| Version | V1.0 |
| Input | BUS_SW[7:0] |
| Output | LED[7:0] |
| Design Type | Combinational Logic |
| Clock | Not Used |
| Reset | Not Used |

---

## 4. 검증 환경 (Test Environment)

| Item | Configuration |
|---|---|
| Test Platform | ChatGPT Virtual Simulator |
| Reference Board | HBE-Combo III |
| Input Device | Virtual BUS SW1~8 |
| Output Device | Virtual LED1~8 |
| Current Count Width | 4-bit |
| Target Count Width | 4-bit |
| Next Count Width | 4-bit |
| Count Range | 0~15 |
| SW_ACTIVE_LOW | 0 |
| LED_ACTIVE_LOW | 0 |
| Input Polarity | Active High |
| Output Polarity | Active High |
| Verification Method | Manual Scenario Check |
| Total Test Cases | 11 |

본 검증은 실제 FPGA 보드에 Bitstream을 Download하여 수행하는 Hardware Verification과 구분한다.

가상 시뮬레이터는 FACT_ALU_TEST_TOP의 입출력 구조와 ALU 참조 연산 모델을 기반으로 구성하였다.

---

## 5. BUS Switch Input Mapping

| Switch | RTL Signal | Weight |
|---|---|---:|
| SW1 | current_count[0] | 1 |
| SW2 | current_count[1] | 2 |
| SW3 | current_count[2] | 4 |
| SW4 | current_count[3] | 8 |
| SW5 | target_count[0] | 1 |
| SW6 | target_count[1] | 2 |
| SW7 | target_count[2] | 4 |
| SW8 | target_count[3] | 8 |

### 5.1. Current Count

SW1~SW4를 이용하여 현재 생산 수량을 설정한다.

입력 범위: 0~15

### 5.2. Target Count

SW5~SW8을 이용하여 목표 생산 수량을 설정한다.

입력 범위: 0~15

---

## 6. LED Output Mapping

| LED | RTL Signal | Description |
|---|---|---|
| LED1 | next_count[0] | 다음 수량 Bit 0 |
| LED2 | next_count[1] | 다음 수량 Bit 1 |
| LED3 | next_count[2] | 다음 수량 Bit 2 |
| LED4 | next_count[3] | 다음 수량 Bit 3 |
| LED5 | target_valid | 목표 수량 유효 |
| LED6 | target_reached | 현재 목표 수량 도달 |
| LED7 | next_reached | 다음 목표 수량 도달 |
| LED8 | overflow | 수량 연산 Overflow |

LED1~4는 다음 생산 수량을 Binary 형태로 표시하며, LED5~8은 ALU 상태 신호를 표시한다.

---

## 7. Reference ALU Operation

가상 시뮬레이터에서 사용한 참조 연산 조건은 다음과 같다.

| Signal | Reference Operation |
|---|---|
| next_count | (current_count + 1) modulo 16 |
| target_valid | target_count != 0 |
| target_reached | target_valid AND current_count >= target_count |
| next_reached | target_valid AND next_count >= target_count |
| overflow | current_count == 15 |

Overflow 발생 시 next_count는 0으로 순환하는 Wrap-around 연산을 적용하였다.

위 연산 조건은 가상 시뮬레이터의 참조 모델이며, 실제 FACT_ALU.v 내부 연산식과의 일치 여부는 별도로 확인해야 한다.

---

## 8. Test Scenario Summary

| Test ID | Test Description | Result |
|---|---|---|
| HW-001 | 초기 입력 검증 | PASS |
| HW-002 | 목표 수량 미설정 검증 | PASS |
| HW-003 | 유효 목표 수량 설정 검증 | PASS |
| HW-004 | 목표 수량 미도달 검증 | PASS |
| HW-005 | 목표 수량 도달 직전 검증 | PASS |
| HW-006 | 목표 수량 도달 검증 | PASS |
| HW-007 | 목표 수량 초과 검증 | PASS |
| HW-008 | 최소 목표 수량 검증 | PASS |
| HW-009 | 최대 목표 수량 도달 직전 검증 | PASS |
| HW-010 | Overflow 검증 | PASS |
| HW-011 | Overflow 및 목표 미설정 복합 검증 | PASS |

※ HW Test ID는 기존 가상 시뮬레이터의 시나리오 ID를 유지하였다. 실제 Hardware Test 완료를 의미하지 않는다.

---

## 9. Detailed Test Results

### 9.1. HW-001 — 초기 입력 검증

**Test Objective**

모든 BUS Switch가 OFF인 상태에서 기본 연산 결과를 확인한다.

| Item | Value |
|---|---|
| Current Count | 0 |
| Target Count | 0 |
| BUS_SW | 0x00 |
| ON Switch | None |
| OFF Switch | SW1~8 |
| Next Count | 1 |
| Target Valid | 0 |
| Target Reached | 0 |
| Next Reached | 0 |
| Overflow | 0 |
| Expected LED | LED1 |
| Expected LED HEX | 0x01 |
| Test Result | PASS |

**Result Analysis**

현재 수량과 목표 수량이 모두 0인 조건에서 다음 수량은 1로 계산된다.

목표 수량이 유효하지 않으므로 목표 도달 관련 신호는 모두 비활성화된다.

---

### 9.2. HW-002 — 목표 수량 미설정 검증

**Test Objective**

현재 생산 수량이 존재하더라도 목표 수량이 0이면 목표 도달 신호가 발생하지 않는지 확인한다.

| Item | Value |
|---|---|
| Current Count | 3 |
| Target Count | 0 |
| BUS_SW | 0x03 |
| ON Switch | SW1, SW2 |
| Next Count | 4 |
| Target Valid | 0 |
| Target Reached | 0 |
| Next Reached | 0 |
| Overflow | 0 |
| Expected LED | LED3 |
| Expected LED HEX | 0x04 |
| Test Result | PASS |

**Result Analysis**

현재 수량이 3인 상태에서 다음 수량은 4로 계산된다.

목표 수량이 0이므로 LED5~7은 모두 OFF 상태이다.

---

### 9.3. HW-003 — 유효 목표 수량 설정 검증

**Test Objective**

목표 수량이 0보다 큰 경우 target_valid가 활성화되는지 확인한다.

| Item | Value |
|---|---|
| Current Count | 0 |
| Target Count | 5 |
| BUS_SW | 0x50 |
| ON Switch | SW5, SW7 |
| Next Count | 1 |
| Target Valid | 1 |
| Target Reached | 0 |
| Next Reached | 0 |
| Overflow | 0 |
| Expected LED | LED1, LED5 |
| Expected LED HEX | 0x11 |
| Test Result | PASS |

**Result Analysis**

목표 수량 5가 유효한 값으로 판단되어 LED5가 활성화된다.

현재 수량 및 다음 수량은 목표 수량에 도달하지 않았다.

---

### 9.4. HW-004 — 목표 수량 미도달 검증

**Test Objective**

현재 수량과 다음 수량이 모두 목표 수량보다 작은 조건을 검증한다.

| Item | Value |
|---|---|
| Current Count | 2 |
| Target Count | 5 |
| BUS_SW | 0x52 |
| ON Switch | SW2, SW5, SW7 |
| Next Count | 3 |
| Target Valid | 1 |
| Target Reached | 0 |
| Next Reached | 0 |
| Overflow | 0 |
| Expected LED | LED1, LED2, LED5 |
| Expected LED HEX | 0x13 |
| Test Result | PASS |

**Result Analysis**

현재 수량 2와 다음 수량 3이 모두 목표 수량 5보다 작으므로 목표 도달 신호는 비활성화된다.

---

### 9.5. HW-005 — 목표 수량 도달 직전 검증

**Test Objective**

다음 생산 수량이 목표 수량과 일치하는 조건에서 next_reached 신호가 활성화되는지 확인한다.

| Item | Value |
|---|---|
| Current Count | 4 |
| Target Count | 5 |
| BUS_SW | 0x54 |
| ON Switch | SW3, SW5, SW7 |
| Next Count | 5 |
| Target Valid | 1 |
| Target Reached | 0 |
| Next Reached | 1 |
| Overflow | 0 |
| Expected LED | LED1, LED3, LED5, LED7 |
| Expected LED HEX | 0x55 |
| Test Result | PASS |

**Result Analysis**

현재 수량은 목표 수량에 도달하지 않았으나 다음 수량은 목표 수량과 일치한다.

따라서 target_reached는 0이고 next_reached는 1이다.

해당 조건은 FACT_FSM의 생산 완료 상태 전이 설계에 활용할 수 있다.

---

### 9.6. HW-006 — 목표 수량 도달 검증

**Test Objective**

현재 생산 수량이 목표 생산 수량에 도달한 경우를 검증한다.

| Item | Value |
|---|---|
| Current Count | 5 |
| Target Count | 5 |
| BUS_SW | 0x55 |
| ON Switch | SW1, SW3, SW5, SW7 |
| Next Count | 6 |
| Target Valid | 1 |
| Target Reached | 1 |
| Next Reached | 1 |
| Overflow | 0 |
| Expected LED | LED2, LED3, LED5, LED6, LED7 |
| Expected LED HEX | 0x76 |
| Test Result | PASS |

**Result Analysis**

현재 수량이 목표 수량과 일치하므로 target_reached가 활성화된다.

LED5~7이 모두 ON인 상태이다.

---

### 9.7. HW-007 — 목표 수량 초과 검증

**Test Objective**

현재 생산 수량이 목표 수량을 초과한 경우에도 목표 도달 상태가 유지되는지 확인한다.

| Item | Value |
|---|---|
| Current Count | 6 |
| Target Count | 5 |
| BUS_SW | 0x56 |
| ON Switch | SW2, SW3, SW5, SW7 |
| Next Count | 7 |
| Target Valid | 1 |
| Target Reached | 1 |
| Next Reached | 1 |
| Overflow | 0 |
| Expected LED | LED1, LED2, LED3, LED5, LED6, LED7 |
| Expected LED HEX | 0x77 |
| Test Result | PASS |

**Result Analysis**

참조 모델은 Greater Than or Equal 비교 연산을 적용하므로 현재 수량이 목표 수량을 초과하더라도 목표 도달 신호가 유지된다.

---

### 9.8. HW-008 — 최소 목표 수량 검증

**Test Objective**

최소 유효 목표 수량인 1에 대한 경계값을 검증한다.

| Item | Value |
|---|---|
| Current Count | 0 |
| Target Count | 1 |
| BUS_SW | 0x10 |
| ON Switch | SW5 |
| Next Count | 1 |
| Target Valid | 1 |
| Target Reached | 0 |
| Next Reached | 1 |
| Overflow | 0 |
| Expected LED | LED1, LED5, LED7 |
| Expected LED HEX | 0x51 |
| Test Result | PASS |

**Result Analysis**

최소 목표 수량이 정상적으로 유효한 값으로 처리되며 다음 수량 도달 신호가 활성화된다.

---

### 9.9. HW-009 — 최대 목표 수량 도달 직전 검증

**Test Objective**

4-bit 최대 수량인 15에 도달하기 직전의 연산 결과를 검증한다.

| Item | Value |
|---|---|
| Current Count | 14 |
| Target Count | 15 |
| BUS_SW | 0xFE |
| ON Switch | SW2~8 |
| Next Count | 15 |
| Target Valid | 1 |
| Target Reached | 0 |
| Next Reached | 1 |
| Overflow | 0 |
| Expected LED | LED1, LED2, LED3, LED4, LED5, LED7 |
| Expected LED HEX | 0x5F |
| Test Result | PASS |

**Result Analysis**

다음 수량이 4-bit 최대값인 15로 표현되며 Overflow는 발생하지 않는다.

---

### 9.10. HW-010 — Overflow 검증

**Test Objective**

현재 생산 수량이 4-bit 최대값인 15인 경우 Overflow 처리 동작을 검증한다.

| Item | Value |
|---|---|
| Current Count | 15 |
| Target Count | 15 |
| BUS_SW | 0xFF |
| ON Switch | SW1~8 |
| Next Count | 0 |
| Target Valid | 1 |
| Target Reached | 1 |
| Next Reached | 0 |
| Overflow | 1 |
| Expected LED | LED5, LED6, LED8 |
| Expected LED HEX | 0xB0 |
| Test Result | PASS |

**Result Analysis**

Wrap-around 참조 연산 모델에 따라 다음 수량은 0으로 순환하고 Overflow 신호가 활성화된다.

현재 수량은 목표 수량과 일치하므로 target_reached는 활성화 상태를 유지한다.

실제 FACT_ALU의 Overflow 처리 방식과 next_reached 비교 기준은 추가 확인이 필요하다.

---

### 9.11. HW-011 — Overflow 및 목표 미설정 복합 검증

**Test Objective**

Overflow 발생 조건과 목표 수량 미설정 조건이 동시에 존재하는 경우를 검증한다.

| Item | Value |
|---|---|
| Current Count | 15 |
| Target Count | 0 |
| BUS_SW | 0x0F |
| ON Switch | SW1~4 |
| Next Count | 0 |
| Target Valid | 0 |
| Target Reached | 0 |
| Next Reached | 0 |
| Overflow | 1 |
| Expected LED | LED8 |
| Expected LED HEX | 0x80 |
| Test Result | PASS |

**Result Analysis**

참조 모델에서 Overflow 신호만 활성화되며 목표 수량 관련 상태 신호는 모두 비활성화된다.

---

## 10. Integrated Test Result Table

| Test ID | Current | Target | Next | Valid | Reached | Next Reached | Overflow | LED HEX | Result |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| HW-001 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0x01 | PASS |
| HW-002 | 3 | 0 | 4 | 0 | 0 | 0 | 0 | 0x04 | PASS |
| HW-003 | 0 | 5 | 1 | 1 | 0 | 0 | 0 | 0x11 | PASS |
| HW-004 | 2 | 5 | 3 | 1 | 0 | 0 | 0 | 0x13 | PASS |
| HW-005 | 4 | 5 | 5 | 1 | 0 | 1 | 0 | 0x55 | PASS |
| HW-006 | 5 | 5 | 6 | 1 | 1 | 1 | 0 | 0x76 | PASS |
| HW-007 | 6 | 5 | 7 | 1 | 1 | 1 | 0 | 0x77 | PASS |
| HW-008 | 0 | 1 | 1 | 1 | 0 | 1 | 0 | 0x51 | PASS |
| HW-009 | 14 | 15 | 15 | 1 | 0 | 1 | 0 | 0x5F | PASS |
| HW-010 | 15 | 15 | 0 | 1 | 1 | 0 | 1 | 0xB0 | PASS |
| HW-011 | 15 | 0 | 0 | 0 | 0 | 0 | 1 | 0x80 | PASS |

표의 수치 및 LED HEX는 가상 시뮬레이터의 참조 모델 예상값이다. PASS 상태는 사용자가 기록한 검증 체크리스트 결과이다.

---

## 11. LED Verification Result

| Test ID | LED1 | LED2 | LED3 | LED4 | LED5 | LED6 | LED7 | LED8 | Result |
|---|---|---|---|---|---|---|---|---|---|
| HW-001 | ON | OFF | OFF | OFF | OFF | OFF | OFF | OFF | PASS |
| HW-002 | OFF | OFF | ON | OFF | OFF | OFF | OFF | OFF | PASS |
| HW-003 | ON | OFF | OFF | OFF | ON | OFF | OFF | OFF | PASS |
| HW-004 | ON | ON | OFF | OFF | ON | OFF | OFF | OFF | PASS |
| HW-005 | ON | OFF | ON | OFF | ON | OFF | ON | OFF | PASS |
| HW-006 | OFF | ON | ON | OFF | ON | ON | ON | OFF | PASS |
| HW-007 | ON | ON | ON | OFF | ON | ON | ON | OFF | PASS |
| HW-008 | ON | OFF | OFF | OFF | ON | OFF | ON | OFF | PASS |
| HW-009 | ON | ON | ON | ON | ON | OFF | ON | OFF | PASS |
| HW-010 | OFF | OFF | OFF | OFF | ON | ON | OFF | ON | PASS |
| HW-011 | OFF | OFF | OFF | OFF | OFF | OFF | OFF | ON | PASS |

※ LED 상태는 참조 모델에 따른 예상 점등 상태이다.

---

## 12. Test Result Statistics

| Item | Result |
|---|---:|
| Total Test Cases | 11 |
| Executed Test Cases | 11 |
| PASS | 11 |
| FAIL | 0 |
| PENDING | 0 |
| Completion Rate | 100% |
| Pass Rate | 100% |
| Fail Rate | 0% |

### Final Result

**ALL PASS — VIRTUAL SIMULATOR**

---

## 13. Functional Verification Summary

| Verification Item | Result |
|---|---|
| Initial Input | PASS |
| Current Count Input | PASS |
| Target Count Input | PASS |
| Next Count Operation | PASS |
| Target Valid Detection | PASS |
| Target Reached Detection | PASS |
| Next Reached Detection | PASS |
| Minimum Target Boundary | PASS |
| Maximum Count Boundary | PASS |
| Overflow Reference Operation | PASS |
| LED Output Mapping | PASS |

상기 결과는 11개 가상 시뮬레이터 시나리오의 사용자 판정 결과를 기능별로 정리한 것이다.

---

## 14. Defect and Issue Report

| Item | Description |
|---|---|
| Recorded FAIL | 0 |
| Reported Defects | None |
| Critical Issues Reported | None |
| RTL Modification | Not Determined |
| Virtual Test Retest | Not Requested |

가상 시뮬레이터 체크리스트에 기록된 FAIL 항목은 없다.

단, 실제 RTL 소스의 결함이 없음을 보증하는 결과는 아니다.

---

## 15. Verification Coverage and Limitations

현재 수량과 목표 수량은 각각 4-bit이므로 가능한 전체 입력 조합은 256개이다.

| Item | Result |
|---|---:|
| Total Possible Input Combinations | 256 |
| Selected Test Combinations | 11 |
| Input Combination Coverage | 4.30% |
| Selected Scenario Completion | 100% |

본 검증은 대표 기능 및 경계값을 중심으로 선정한 시나리오 검증이다.

다음 항목은 본 테스트 결과서의 검증 범위에 포함되지 않는다.

- 256개 입력 조합 전수 검증
- 실제 FACT_ALU.v 연산식과 참조 모델의 완전한 일치 여부
- ModelSim RTL Compile 및 Simulation
- Quartus Analysis & Synthesis
- FPGA Pin Assignment 검증
- FPGA Timing Analysis
- 실제 HBE-Combo III Board 동작 검증
- 입출력 극성 변경 조건의 별도 검증
- FACT_REG 및 FACT_FSM 통합 검증

---

## 16. Verification Status

| Verification Stage | Status |
|---|---|
| Virtual Simulator Scenario Verification | PASS |
| Virtual Simulator Result Documentation | COMPLETED |
| RTL Reference Model Equivalence | NOT VERIFIED |
| ModelSim RTL Verification | NOT ASSESSED |
| Quartus Compilation | NOT ASSESSED |
| FPGA Hardware Verification | NOT ASSESSED |
| System Integration Verification | NOT ASSESSED |
| GitHub Result Registration | PENDING |

NOT ASSESSED는 기존 검증 이력의 실패 또는 미완료를 의미하지 않으며, 본 결과서에서 해당 검증 증빙을 평가하지 않았음을 의미한다.

---

## 17. Conclusion

FACT_ALU_TEST_TOP 기반 가상 시뮬레이터를 이용하여 총 11개의 대표 기능 및 경계값 테스트 시나리오를 검토하였다.

사용자가 기록한 테스트 체크리스트 결과는 다음과 같다.

- Total Test Cases: 11
- PASS: 11
- FAIL: 0
- PENDING: 0
- Pass Rate: 100%

가상 시뮬레이터의 모든 선정 테스트 시나리오가 PASS로 기록되었다.

본 검증 결과는 FACT_ALU_TEST_TOP의 입력 설정, 출력 Mapping 및 참조 ALU 연산 동작을 이해하고 실제 FPGA Board 검증을 준비하기 위한 자료로 활용한다.

실제 FACT_ALU RTL의 최종 검증 완료 판정은 ModelSim 검증 결과, Quartus 검증 결과 및 FPGA Hardware 검증 증빙을 별도로 확인한 후 수행한다.

**FINAL RESULT: ALL PASS (VIRTUAL SIMULATOR)**

---

## 18. Next Action

| No. | Action Item |
|---|---|
| 1 | 가상 시뮬레이터 테스트 결과서 GitHub 등록 |
| 2 | FACT_ALU.v와 참조 연산 모델 일치 여부 확인 |
| 3 | 기존 ModelSim 검증 결과 확인 |
| 4 | 기존 FPGA Hardware 검증 결과 확인 |
| 5 | FACT_ALU 통합 검증 결과 정리 |
| 6 | FACT_REG 및 FACT_FSM 연동 검증 시 활용 |

---

## 19. Revision History

| Version | Date | Developer | Description |
|---|---|---|---|
| V1.0 | 2026.12.08 | Developer A | Initial Virtual Simulator Test Result |

---

F.A.C.T. Project

Developer A

FACT_ALU_TEST_TOP Virtual Simulator Verification

**END OF DOCUMENT**
