# FACT_REG FPGA Hardware Verification Report

## 1. Project Information

- Project: F.A.C.T.
- Developer: Developer A
- Module ID: A-02
- Module Name: FACT_REG
- RTL Version: V1.0
- Test Module: FACT_REG_TEST_TOP
- FPGA Board: HBE-Combo III
- Verification Date: 2026.12.08

## 2. Verification Objective

FACT_REG의 현재 생산 수량, 목표 생산 수량 및 모터 방향 Register의 저장, 유지, 변경, 초기화 기능을 실제 FPGA Board에서 검증한다.

또한 CONFIG 허용 및 차단, 모터 방향 변경 허용 및 차단, LED 표시 모드 전환 기능을 검증한다.

## 3. Verification Summary

| Verification | Total | Match | Mismatch |
|---|---:|---:|---:|
| Motor Direction Verification | 7 | 7 | 0 |
| FPGA Diagnostic Verification | 10 | 9 | 1 |
| HW-D09 Re-Verification | 8 | 8 | 0 |
| Count Register Verification | 7 | 7 | 0 |
| Total | 32 | 31 | 1 |

## 4. Final Count Register Verification

| Test ID | Expected LED | Actual LED | Result |
|---|---|---|---|
| HW-R09 | 0x00 | 0x00 | PASS |
| HW-R10 | 0xF0 | 0xF0 | PASS |
| HW-R11 | 0xFF | 0xFF | PASS |
| HW-R12 | 0xF5 | 0xF5 | PASS |
| HW-R13 | 0x00 | 0x00 | PASS |
| HW-R14 | 0xF5 | 0xF5 | PASS |
| HW-R15 | 0x00 | 0x00 | PASS |

Final Count Register Verification: PASS (7/7)

## 5. Issue History

Issue ID: HW-D09

현상: CONFIG 입력 이후 모터 방향 Register의 예상 LED 출력과 실제 LED 출력이 일치하지 않음.

조치: BUS Switch 설정 안정화, 버튼 입력 및 해제 절차를 적용하여 집중 재검증을 수행함.

재검증 결과: PASS (8/8)

오류 재현 여부: 미재현

Root Cause: 미확정

## 6. Verification Conclusion

현재 생산 수량 Register, 목표 생산 수량 Register 및 모터 방향 Register의 주요 기능이 정상적으로 동작함을 확인하였다.

CONFIG 허용 및 차단, 방향 변경 허용 및 차단, Hardware RESET, 논리 RESET 및 LED 표시 모드 전환 기능이 예상 동작과 일치하였다.

LED 표시 모드 변경 이후에도 기존 생산 수량 데이터가 정상적으로 유지됨을 확인하였다.

최종 생산 수량 검증 7개 항목에서 예상 LED 출력과 실제 FPGA Board 출력이 모두 일치하였다.

현재 검증 범위 내 RTL 수정이 필요한 결함은 발견되지 않았다.

## 7. Final Status

- Motor Direction Verification: PASS
- Count Register Verification: PASS
- HW-D09 Re-Verification: PASS
- Standalone Hardware Functional Verification: PASS
- RTL Revision: V1.0 유지
- Official Verification Plan Coverage: 별도 확인
- System Integration Verification: PENDING

## 8. Remaining Verification Scope

- FACT_ALU와 연계한 생산 수량 증가 연산
- FACT_FSM과 연계한 Register 제어
- FACT_STEP_MOTOR와 연계한 실제 모터 회전 방향
- CONFIG Pulse의 Clock 단위 타이밍 검증
- 공식 RTL Verification Plan의 필수 항목 충족 여부

## 9. Next Action

FACT_REG Hardware Verification 결과를 프로젝트 저장소에 등록하고 FACT_FSM RTL Verification을 진행한다.
