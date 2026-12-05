# F.A.C.T. V1.0 RTL 검증 계획서

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

---

## 1. 문서 정보

| 항목 | 내용 |
|---|---|
| 프로젝트명 | F.A.C.T. |
| 프로젝트 버전 | V1.0 |
| 문서명 | RTL Verification Plan |
| 파일명 | FACT_11_RTL_Verification_Plan.md |
| 문서 버전 | V1.0 |
| 개발 단계 | DAY 1 — STEP 10 |
| 작성일 | 2026.12.05 |
| 개발 인원 | 2명 |
| FPGA Board | HBE-Combo III 2대 |
| RTL Development Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim |
| Design Language | Verilog-2001 HDL |
| Version Control | GitHub |
| Git Branch | main |
| 문서 상태 | 공동 검토 및 승인 예정 |

---

## 2. 문서 작성 목적

본 문서는 F.A.C.T. V1.0 프로젝트의
RTL 검증 절차, 테스트 시나리오,
검증 결과 관리 및 개발 완료 기준을 정의한다.

개발자 A와 개발자 B는 각각 독립적인
Quartus 개발환경과 HBE-Combo III FPGA 보드를
이용하여 RTL 개발 및 검증을 수행한다.

검증이 완료된 RTL 소스, Testbench,
테스트 결과 및 개발 이력을 GitHub에 등록하고,
최종 FACT_TOP 통합 검증을 공동으로 수행한다.

### 2.1. 주요 목표

- RTL 기능 정확성 확보
- 모듈별 독립 검증
- 개발자별 검증 기준 통일
- 인터페이스 오류 조기 발견
- FPGA 합성 오류 방지
- Clock 및 RESET 동작 검증
- 생산 수량 관리 정확성 확보
- FSM 상태 전이 검증
- Step Motor 제어 검증
- UART 통신 안정성 확보
- 주변장치 정상 동작 확인
- 시스템 통합 오류 최소화
- Regression Test 체계 확보
- GitHub 기반 검증 이력 관리
- 최종 시연 안정성 확보

### 2.2. 검증 범위

본 문서는 다음 검증 범위에 적용한다.

| No. | Verification Scope |
|---:|---|
| 01 | RTL Source Code Review |
| 02 | Module Interface Verification |
| 03 | Quartus Compilation |
| 04 | ModelSim Simulation |
| 05 | Clock Verification |
| 06 | RESET Verification |
| 07 | Timing Verification |
| 08 | FPGA Board Verification |
| 09 | UART Communication Verification |
| 10 | Peripheral Verification |
| 11 | System Integration Verification |
| 12 | Regression Test |
| 13 | Final Acceptance Test |

### 2.3. 검증 제외 범위

F.A.C.T. V1.0에서는 다음 기능을
필수 검증 범위에 포함하지 않는다.

- AI 객체 인식
- AI 생산량 예측
- Transformer 기반 예측
- 외부 카메라 연동
- 실제 산업용 컨베이어 연동
- 외부 산업용 센서 연동
- ARM Core Linux BSP
- RTOS 연동
- AI NPU 구현
- ASIC Physical Design
- DRC / LVS
- GDSII 생성

위 기능은 향후 프로젝트 확장 단계에서
별도로 검토한다.

---

## 3. 전체 RTL 검증 전략

### 3.1. Level 0 — 전체 검증 구성도

```mermaid
flowchart TD

    REQ["System Requirements"]
    IF["RTL Interface Definition"]
    STD["RTL Design Standard"]
    PLAN["RTL Verification Plan"]

    REQ --> IF --> STD --> PLAN

    PLAN --> DEV_A["Developer A"]
    PLAN --> DEV_B["Developer B"]

    DEV_A --> RTL_A["Core and Communication RTL"]
    DEV_B --> RTL_B["Peripheral and I/O RTL"]

    RTL_A --> REVIEW_A["RTL Code Review"]
    RTL_B --> REVIEW_B["RTL Code Review"]

    REVIEW_A --> COMP_A["Quartus Compilation"]
    REVIEW_B --> COMP_B["Quartus Compilation"]

    COMP_A --> SIM_A["ModelSim Simulation"]
    COMP_B --> SIM_B["ModelSim Simulation"]

    SIM_A --> FPGA_A["HBE-Combo III Board A"]
    SIM_B --> FPGA_B["HBE-Combo III Board B"]

    FPGA_A --> PASS_A{"Verification PASS?"}
    FPGA_B --> PASS_B{"Verification PASS?"}

    PASS_A -->|NO| RTL_A
    PASS_B -->|NO| RTL_B

    PASS_A -->|YES| RESULT_A["Test Result A"]
    PASS_B -->|YES| RESULT_B["Test Result B"]

    RESULT_A --> GIT["GitHub main"]
    RESULT_B --> GIT

    GIT --> TOP["FACT_TOP Integration"]

    TOP --> INTEGRATION["Integration Test"]

    INTEGRATION --> FINAL{"Final Test PASS?"}

    FINAL -->|NO| DEBUG["Debug and Regression Test"]

    DEBUG --> TOP

    FINAL -->|YES| RELEASE["FACT V1.0 Release"]
```

### 3.2. Level 1 — 상세 검증 바로가기

| No. | Verification Item | Detail |
|---:|---|---|
| 01 | 개발환경 검증 | [상세 보기](#vp-01) |
| 02 | 개발자별 검증 업무 | [상세 보기](#vp-02) |
| 03 | 검증 절차 | [상세 보기](#vp-03) |
| 04 | Test Case ID 관리 | [상세 보기](#vp-04) |
| 05 | RTL Code Review | [상세 보기](#vp-05) |
| 06 | Quartus Compilation | [상세 보기](#vp-06) |
| 07 | ModelSim Simulation | [상세 보기](#vp-07) |
| 08 | FPGA Board Test | [상세 보기](#vp-08) |
| 09 | Clock 및 RESET | [상세 보기](#vp-09) |
| 10 | FACT_ALU | [상세 보기](#vp-10) |
| 11 | FACT_REG | [상세 보기](#vp-11) |
| 12 | FACT_FSM | [상세 보기](#vp-12) |
| 13 | FACT_CMD_CTRL | [상세 보기](#vp-13) |
| 14 | FACT_UART_RX | [상세 보기](#vp-14) |
| 15 | FACT_UART_TX | [상세 보기](#vp-15) |
| 16 | FACT_STATUS_TX | [상세 보기](#vp-16) |
| 17 | FACT_INPUT_CTRL | [상세 보기](#vp-17) |
| 18 | FACT_TIMER | [상세 보기](#vp-18) |
| 19 | FACT_SEG_CTRL | [상세 보기](#vp-19) |
| 20 | FACT_STEP_MOTOR | [상세 보기](#vp-20) |
| 21 | FACT_PIEZO_CTRL | [상세 보기](#vp-21) |
| 22 | FACT_LCD_CTRL | [상세 보기](#vp-22) |
| 23 | FACT_LED_CTRL | [상세 보기](#vp-23) |
| 24 | FACT_TOP Integration | [상세 보기](#vp-24) |
| 25 | Regression Test | [상세 보기](#vp-25) |
| 26 | Error Management | [상세 보기](#vp-26) |
| 27 | Test Result Template | [상세 보기](#vp-27) |
| 28 | GitHub 결과 관리 | [상세 보기](#vp-28) |
| 29 | 개발 완료 기준 | [상세 보기](#vp-29) |
| 30 | 최종 시연 검증 | [상세 보기](#vp-30) |

---

<a name="vp-01"></a>

## 4. 개발환경 검증

<details>
<summary><b>개발환경 검증 상세 보기</b></summary>

### 4.1. 공통 개발환경

| Item | Standard |
|---|---|
| FPGA Board | HBE-Combo III |
| Board Quantity | 2 |
| RTL Tool | Quartus II 13.0.1 SP1 |
| Simulation | ModelSim |
| HDL | Verilog-2001 |
| Repository | FACT |
| Branch | main |
| Development | Independent |
| Integration | Shared |

### 4.2. 개발자별 환경 점검

| Check Item | Developer A | Developer B |
|---|---|---|
| Quartus 실행 | PENDING | PENDING |
| ModelSim 실행 | PENDING | PENDING |
| FPGA Device 확인 | PENDING | PENDING |
| USB-Blaster 연결 | PENDING | PENDING |
| FPGA Download | PENDING | PENDING |
| Clock 설정 | PENDING | PENDING |
| RESET 동작 | PENDING | PENDING |
| Pin Assignment | PENDING | PENDING |
| GitHub 접근 | PENDING | PENDING |
| GitHub Pull | PENDING | PENDING |
| GitHub Push | PENDING | PENDING |

### 4.3. 개발환경 검증 기준

FACT_07_Development_Environment_Checklist.md를
기준으로 실제 개발환경을 확인한다.

각 개발자는 자신의 FPGA 보드에서
기본 RTL Compilation 및 Download를
수행할 수 있어야 한다.

### 4.4. 실제 보드 설정 기록

| Item | Board A | Board B |
|---|---|---|
| FPGA Device | TBD | TBD |
| Clock Frequency | TBD | TBD |
| Clock Select SW | TBD | TBD |
| RESET Active Level | 확인 예정 | 확인 예정 |
| Programmer | TBD | TBD |
| I/O Standard | TBD | TBD |
| UART Baud Rate | TBD | TBD |

두 보드의 설정 차이가 있는 경우
RTL Parameter 및 Pin Assignment에 반영한다.

</details>

---

<a name="vp-02"></a>

## 5. 개발자별 검증 업무

<details>
<summary><b>개발자별 검증 업무 상세 보기</b></summary>

### 5.1. Developer A

System Core and Communication 담당

| ID | RTL Module | Verification |
|---|---|---|
| A-01 | FACT_ALU | 생산 수량 연산 및 비교 |
| A-02 | FACT_REG | 생산 정보 저장 |
| A-03 | FACT_FSM | 시스템 상태 제어 |
| A-04 | FACT_CMD_CTRL | 명령 처리 |
| A-05 | FACT_UART_RX | UART 데이터 수신 |
| A-06 | FACT_UART_TX | UART 데이터 송신 |
| A-07 | FACT_STATUS_TX | 시스템 상태 전송 |
| A-08 | FACT_TOP | 전체 RTL 통합 |

### 5.2. Developer B

Peripheral and I/O Control 담당

| ID | RTL Module | Verification |
|---|---|---|
| B-01 | FACT_INPUT_CTRL | 버튼 및 스위치 입력 |
| B-02 | FACT_TIMER | Clock Enable 생성 |
| B-03 | FACT_SEG_CTRL | 7-Segment 표시 |
| B-04 | FACT_STEP_MOTOR | Step Motor 제어 |
| B-05 | FACT_PIEZO_CTRL | 완료 및 오류 알림 |
| B-06 | FACT_LCD_CTRL | 시스템 상태 표시 |
| B-07 | FACT_LED_CTRL | LED 상태 표시 |
| B-08 | TB_FACT_TOP | 통합 Simulation |

FACT_LED_CTRL은 선택 기능으로 관리한다.

### 5.3. 공통 검증 업무

| Item | Developer A | Developer B |
|---|---|---|
| 담당 RTL 개발 | 수행 | 수행 |
| 담당 Testbench 작성 | 수행 | 수행 |
| Quartus Compilation | 수행 | 수행 |
| ModelSim Simulation | 수행 | 수행 |
| FPGA Board Test | 수행 | 수행 |
| 테스트 결과 작성 | 수행 | 수행 |
| GitHub 등록 | 수행 | 수행 |
| 상대 개발자 코드 검토 | 수행 | 수행 |
| FACT_TOP 통합 검증 | 공동 | 공동 |
| 최종 시연 | 공동 | 공동 |

### 5.4. 업무 관리 원칙

- FACT_08의 최종 승인된 업무 분장을 따른다.
- 담당 RTL은 해당 개발자가 수정한다.
- 상대 개발자의 RTL을 임의로 수정하지 않는다.
- 인터페이스 변경은 사전에 협의한다.
- 오류 발견 시 담당 개발자에게 전달한다.
- 최종 통합 검증은 두 개발자가 함께 수행한다.

</details>

---

<a name="vp-03"></a>

## 6. RTL 검증 절차

<details>
<summary><b>RTL 검증 절차 상세 보기</b></summary>

### 6.1. 모듈별 검증 절차

```mermaid
flowchart TD

    A["Interface Review"]
    B["RTL Implementation"]
    C["Code Review"]
    D["Quartus Compilation"]
    E{"Compilation PASS?"}
    F["ModelSim Simulation"]
    G{"Simulation PASS?"}
    H["FPGA Download"]
    I["Board Test"]
    J{"Board Test PASS?"}
    K["Test Result Documentation"]
    L["GitHub Registration"]
    M["Module Complete"]
    N["Debug and Modify"]

    A --> B --> C --> D --> E

    E -->|YES| F --> G

    G -->|YES| H --> I --> J

    J -->|YES| K --> L --> M

    E -->|NO| N
    G -->|NO| N
    J -->|NO| N

    N --> B
```

### 6.2. 검증 단계 정의

| Level | Verification | Description |
|---:|---|---|
| 1 | Code Review | RTL 설계 표준 확인 |
| 2 | Compilation | 합성 및 구현 확인 |
| 3 | Simulation | 논리 기능 확인 |
| 4 | FPGA Test | 실제 보드 동작 확인 |
| 5 | Integration | 전체 시스템 동작 확인 |

### 6.3. 검증 상태 정의

| Status | Description |
|---|---|
| PENDING | 검증 대기 |
| IN_PROGRESS | 검증 진행 |
| PASS | 검증 성공 |
| FAIL | 검증 실패 |
| BLOCKED | 선행 조건 미충족 |
| N/A | 해당 없음 |
| RETEST | 재검증 필요 |
| OPTIONAL | 선택 검증 항목 |

### 6.4. 검증 결과 판정 원칙

PASS는 실제 검증 결과가
예상 결과와 일치한 경우에만 사용한다.

아직 실행하지 않은 테스트는
PENDING으로 기록한다.

검증을 수행할 수 없는 경우
BLOCKED와 사유를 기록한다.

해당 모듈에 적용되지 않는 검증은
N/A와 근거를 기록한다.

FAIL을 임의로 PASS로 변경하지 않는다.

</details>

---

<a name="vp-04"></a>

## 7. Test Case ID 관리

<details>
<summary><b>Test Case ID 관리 상세 보기</b></summary>

### 7.1. Test Case ID 형식

```text
TC-<MODULE>-<NUMBER>
```

### 7.2. Module Prefix

| Module | Prefix |
|---|---|
| Clock | CLK |
| RESET | RST |
| FACT_ALU | ALU |
| FACT_REG | REG |
| FACT_FSM | FSM |
| FACT_CMD_CTRL | CMD |
| FACT_UART_RX | RX |
| FACT_UART_TX | TX |
| FACT_STATUS_TX | STATUS |
| FACT_INPUT_CTRL | INPUT |
| FACT_TIMER | TIMER |
| FACT_SEG_CTRL | SEG |
| FACT_STEP_MOTOR | MOTOR |
| FACT_PIEZO_CTRL | PIEZO |
| FACT_LCD_CTRL | LCD |
| FACT_LED_CTRL | LED |
| FACT_TOP | TOP |
| Regression | REGRESSION |
| Final Acceptance | FINAL |

### 7.3. Test Case ID 예시

```text
TC-ALU-001
TC-ALU-002
TC-FSM-001
TC-MOTOR-001
TC-TOP-001
TC-FINAL-001
```

### 7.4. Test Case 기본 구성

| Field | Description |
|---|---|
| Test Case ID | 테스트 식별번호 |
| Module | 대상 RTL |
| Test Name | 테스트 이름 |
| Precondition | 사전 조건 |
| Input | 입력값 |
| Expected Result | 예상 결과 |
| Actual Result | 실제 결과 |
| Status | PASS / FAIL / PENDING |
| Evidence | Waveform / Image / Log |
| Owner | 담당 개발자 |
| Remark | 특이사항 |

### 7.5. Test Priority

| Priority | Description |
|---|---|
| P0 | 필수 핵심 기능 |
| P1 | 필수 안정성 검증 |
| P2 | 추가 검증 |
| P3 | 선택 기능 |

P0 및 P1 테스트는
최종 완료 전에 반드시 수행한다.

P2는 일정과 위험도를 고려하여 수행한다.

P3는 선택 기능을 구현한 경우 수행한다.

</details>

---

<a name="vp-05"></a>

## 8. RTL Code Review

<details>
<summary><b>RTL Code Review 상세 보기</b></summary>

### 8.1. 기본 검토 기준

FACT_09_RTL_Interface_Definition.md 및
FACT_10_RTL_Design_Standard.md를 기준으로 한다.

### 8.2. Interface Review

- [ ] Module 이름 일치
- [ ] 파일 이름 일치
- [ ] Port 이름 일치
- [ ] Input / Output 방향 일치
- [ ] Data Width 일치
- [ ] Active Level 일치
- [ ] Parameter 정의 확인
- [ ] Pulse 및 Handshake 조건 확인

### 8.3. RTL Logic Review

- [ ] Verilog-2001 호환성
- [ ] 조합논리 Blocking Assignment
- [ ] 순차논리 Non-blocking Assignment
- [ ] RESET 초기값 정의
- [ ] Clock Enable 적용
- [ ] Latch 발생 방지
- [ ] Multiple Driver 방지
- [ ] Overflow 방지
- [ ] Counter 범위 확인
- [ ] FSM Default State 확인
- [ ] 비동기 입력 동기화
- [ ] Named Port Mapping 적용

### 8.4. 문서 검토

- [ ] RTL Header 작성
- [ ] Version 기록
- [ ] 담당 개발자 기록
- [ ] 주요 기능 설명
- [ ] 수정 이력 기록
- [ ] Testbench 작성
- [ ] 기존 실습 소스 출처 확인

### 8.5. 완료 기준

필수 검토 항목을 모두 충족해야 한다.

설계 표준과 다른 구현이 필요한 경우
변경 사유를 기록하고 공동 검토한다.

</details>

---

<a name="vp-06"></a>

## 9. Quartus Compilation 검증

<details>
<summary><b>Quartus Compilation 검증 상세 보기</b></summary>

### 9.1. 검증 절차

```text
01. Quartus Project Open
02. FPGA Device 확인
03. Top-Level Entity 확인
04. RTL Source 등록
05. Pin Assignment 확인
06. Timing Constraint 확인
07. Start Compilation
08. Compilation Report 확인
09. Warning 분석
10. Resource Usage 확인
11. Timing Analysis 확인
12. 결과 저장
```

### 9.2. Compilation Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-COMP-001 | Project Open | 정상 |
| TC-COMP-002 | RTL Analysis | 성공 |
| TC-COMP-003 | Analysis & Synthesis | 성공 |
| TC-COMP-004 | Fitter | 성공 |
| TC-COMP-005 | Assembler | 성공 |
| TC-COMP-006 | Compilation Error | 0 |
| TC-COMP-007 | Multiple Driver | 0 |
| TC-COMP-008 | Unintended Latch | 0 |
| TC-COMP-009 | Pin Conflict | 0 |
| TC-COMP-010 | Timing Requirement | 충족 |

### 9.3. Compilation Report

| Item | Result |
|---|---|
| Compilation Status | PENDING |
| Error Count | TBD |
| Warning Count | TBD |
| Critical Warning Count | TBD |
| Logic Elements | TBD |
| Registers | TBD |
| Memory Bits | TBD |
| I/O Pins | TBD |
| Setup Slack | TBD |
| Hold Slack | TBD |

### 9.4. Warning 처리

Warning은 개수뿐 아니라
발생 원인과 기능 영향을 검토한다.

다음 항목은 반드시 확인한다.

- Width Mismatch
- Truncated Value
- Inferred Latch
- Multiple Driver
- Missing Clock Constraint
- Unconnected Required Port
- Timing Requirement Not Met
- Pin Assignment Warning

허용 가능한 Warning은
허용 사유를 테스트 결과에 기록한다.

### 9.5. PASS 기준

- Compilation Error 0
- 필수 합성 단계 성공
- 기능에 영향을 주는 Warning 해결
- 의도하지 않은 Latch 없음
- Multiple Driver 없음
- Pin Conflict 없음
- 적용 대상 Timing Requirement 충족

</details>

---

<a name="vp-07"></a>

## 10. ModelSim Simulation 검증

<details>
<summary><b>ModelSim Simulation 검증 상세 보기</b></summary>

### 10.1. 검증 절차

```text
01. ModelSim 실행
02. Working Library 생성
03. RTL Source Compile
04. Testbench Compile
05. Testbench Simulation
06. Waveform 등록
07. Simulation 실행
08. Expected / Actual 비교
09. PASS / FAIL 확인
10. 결과 저장
```

### 10.2. ModelSim 기본 명령 예시

```tcl
vlib work

vlog FACT_ALU.v

vlog TB_FACT_ALU.v

vsim work.TB_FACT_ALU

add wave -r sim:/TB_FACT_ALU/*

run -all
```

위 명령은 RTL 및 Testbench 파일이
현재 작업 폴더에 있는 경우의 예시이다.

실제 프로젝트 폴더에 맞게
파일 경로를 지정한다.

### 10.3. 공통 Simulation 검증 항목

| ID | Test Item | Expected Result |
|---|---|---|
| TC-SIM-001 | RTL Compile | 성공 |
| TC-SIM-002 | Testbench Compile | 성공 |
| TC-SIM-003 | Simulation Start | 성공 |
| TC-SIM-004 | RESET | 정상 |
| TC-SIM-005 | Normal Operation | 정상 |
| TC-SIM-006 | Boundary Condition | 정상 |
| TC-SIM-007 | Invalid Input | 정의된 동작 |
| TC-SIM-008 | Repeated Input | 정상 |
| TC-SIM-009 | Simultaneous Input | 우선순위 준수 |
| TC-SIM-010 | Expected / Actual | 일치 |
| TC-SIM-011 | Unexpected X / Z | 없음 |
| TC-SIM-012 | Mandatory Test FAIL | 0 |

모듈 특성상 해당하지 않는 항목은
N/A로 기록한다.

### 10.4. Self-checking Testbench

```verilog
if (actual_value === expected_value)
begin
    pass_count = pass_count + 1;

    $display("[PASS] Expected=%d Actual=%d",
             expected_value, actual_value);
end
else
begin
    fail_count = fail_count + 1;

    $display("[FAIL] Expected=%d Actual=%d",
             expected_value, actual_value);
end
```

### 10.5. Simulation 결과 출력

```text
================================
FACT RTL VERIFICATION RESULT
================================

TOTAL : 10
PASS  : 10
FAIL  : 0

FINAL RESULT : PASS

================================
```

위 결과는 출력 형식 예시이며
실제 검증 결과를 의미하지 않는다.

### 10.6. 결과 저장 대상

- Testbench Source
- Simulation Transcript
- PASS / FAIL 결과
- 주요 Waveform Image
- 테스트 조건
- 발생 오류 및 수정 이력

### 10.7. PASS 기준

- RTL Compile 성공
- Testbench Compile 성공
- 필수 Test Case 실행 완료
- 필수 Test Case FAIL 0
- 예상 결과와 실제 결과 일치
- 비정상적인 X 또는 Z 없음
- Simulation Timeout 없음

</details>

---

<a name="vp-08"></a>

## 11. HBE-Combo III 실제 보드 검증

<details>
<summary><b>FPGA Board Test 상세 보기</b></summary>

### 11.1. 검증 구성

```mermaid
flowchart LR

    PC["Development PC"]

    Q["Quartus II"]

    USB["USB-Blaster"]

    FPGA["HBE-Combo III"]

    INPUT["Board Input"]

    OUTPUT["Board Output"]

    PC --> Q --> USB --> FPGA

    INPUT --> FPGA

    FPGA --> OUTPUT
```

### 11.2. 보드 검증 절차

```text
01. FPGA Board 연결
02. Board Power 확인
03. FPGA Device 확인
04. Clock Select SW 확인
05. Pin Assignment 확인
06. Quartus Programmer 실행
07. Hardware Setup 확인
08. SOF 파일 선택
09. FPGA Download
10. RESET 입력
11. 초기 상태 확인
12. 기능별 입력 테스트
13. 출력 상태 확인
14. 반복 동작 테스트
15. 결과 기록
```

### 11.3. 공통 FPGA Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-FPGA-001 | USB-Blaster 연결 | 정상 |
| TC-FPGA-002 | FPGA Device 확인 | 정상 |
| TC-FPGA-003 | FPGA Download | 성공 |
| TC-FPGA-004 | RESET | 정상 |
| TC-FPGA-005 | Initial State | 정상 |
| TC-FPGA-006 | Input Operation | 정상 |
| TC-FPGA-007 | Output Operation | 정상 |
| TC-FPGA-008 | Repeated Operation | 정상 |
| TC-FPGA-009 | Long Input | 정의된 동작 |
| TC-FPGA-010 | Abnormal Input | 정의된 동작 |

### 11.4. 테스트용 TOP 활용

단독 RTL 검증을 위해
테스트용 TOP Module을 작성할 수 있다.

```text
FACT_ALU_TEST_TOP.v
FACT_REG_TEST_TOP.v
FACT_FSM_TEST_TOP.v
FACT_UART_TEST_TOP.v
FACT_INPUT_TEST_TOP.v
FACT_TIMER_TEST_TOP.v
FACT_SEG_TEST_TOP.v
FACT_MOTOR_TEST_TOP.v
FACT_PIEZO_TEST_TOP.v
FACT_LCD_TEST_TOP.v
```

테스트용 TOP은 최종 FACT_TOP과
구분하여 관리한다.

### 11.5. 실제 보드 검증 원칙

- 각 개발자는 자신의 FPGA 보드를 사용한다.
- 확인되지 않은 Pin을 임의로 할당하지 않는다.
- Clock 주파수를 기록한다.
- Clock Select SW 설정을 기록한다.
- 실제 입력 및 출력 상태를 기록한다.
- 모터 정지 동작을 우선 확인한다.
- 비정상 동작 발생 시 테스트를 중단한다.
- 필요하면 SignalTap을 활용한다.

### 11.6. PASS 기준

- FPGA Download 성공
- RESET 정상
- 입력 처리 정상
- 출력 처리 정상
- 필수 기능 정상
- 반복 동작 정상
- 정의되지 않은 위험한 출력 없음

</details>

---

<a name="vp-09"></a>

## 12. Clock 및 RESET 검증

<details>
<summary><b>Clock 및 RESET 검증 상세 보기</b></summary>

### 12.1. Clock Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-CLK-001 | System Clock 입력 | 정상 |
| TC-CLK-002 | Clock Frequency | 설정값 일치 |
| TC-CLK-003 | Clock Select SW | 설정값 일치 |
| TC-CLK-004 | Clock Enable | 정상 생성 |
| TC-CLK-005 | Clock Enable Period | 계산값 일치 |
| TC-CLK-006 | Timing Constraint | 실제 Clock 일치 |

### 12.2. RESET Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-RST-001 | Hardware RESET | 전체 초기화 |
| TC-RST-002 | RESET Release | 정상 동작 시작 |
| TC-RST-003 | Logical RESET | 생산 작업 초기화 |
| TC-RST-004 | RUN 중 RESET | IDLE 복귀 |
| TC-RST-005 | STOP 중 RESET | IDLE 복귀 |
| TC-RST-006 | DONE 중 RESET | IDLE 복귀 |
| TC-RST-007 | ERROR 중 RESET | IDLE 복귀 |
| TC-RST-008 | RESET 반복 입력 | 정상 |
| TC-RST-009 | RESET 중 모터 | 안전 정지 |
| TC-RST-010 | RESET 중 PIEZO | 무음 |

### 12.3. Hardware RESET 예상값

| Signal | Expected |
|---|---|
| system_state | IDLE |
| current_count | 0 |
| target_count | FACT_09 정의값 |
| motor_enable | 0 |
| done_pulse | 0 |
| error_pulse | 0 |
| TXD | High |
| Step Motor | 안전 정지 |
| PIEZO | 무음 |

Logical RESET 이후 목표 수량 유지 또는
초기화 여부는 FACT_09의 정의를 따른다.

### 12.4. RESET 검증 원칙

외부 RESET의 Active Level 및
동기화 구조를 확인한다.

RESET 해제 시 의도하지 않은 START,
제품 감지 및 모터 구동이 발생하지 않아야 한다.

</details>

---

<a name="vp-10"></a>

## 13. FACT_ALU 검증

<details>
<summary><b>FACT_ALU 검증 상세 보기</b></summary>

### 13.1. 담당 개발자

Developer A

### 13.2. 주요 검증 기능

- 생산 수량 증가값 계산
- 목표 수량 유효성 확인
- 현재 수량과 목표 수량 비교
- 다음 생산 수량 비교
- 최대 수량 초과 방지

### 13.3. 검증 데이터 범위

```text
Current Count : 0 ~ 15
Target Count  : 1 ~ 15
Data Width    : 4-bit
```

목표 수량 0은 유효하지 않은
생산 목표값으로 처리한다.

### 13.4. ALU Test Case

| ID | Current | Target | Expected Next | Expected Function |
|---|---:|---:|---:|---|
| TC-ALU-001 | 0 | 5 | 1 | 목표 미도달 |
| TC-ALU-002 | 1 | 5 | 2 | 목표 미도달 |
| TC-ALU-003 | 4 | 5 | 5 | 다음 수량 목표 도달 |
| TC-ALU-004 | 5 | 5 | 6 | 현재 목표 도달 |
| TC-ALU-005 | 6 | 5 | 7 | 목표 이상 |
| TC-ALU-006 | 14 | 15 | 15 | 다음 수량 최대값 |
| TC-ALU-007 | 15 | 15 | 15 | 포화 연산 |
| TC-ALU-008 | 0 | 0 | 1 | 목표값 무효 |
| TC-ALU-009 | 0 | 1 | 1 | 최소 목표값 |
| TC-ALU-010 | 15 | 1 | 15 | Overflow 방지 |

위 표의 next_count는 조합논리 계산값이다.

실제 current_count 갱신 여부는
FACT_REG 및 FACT_FSM에서 제어한다.

### 13.5. 전체 입력 조합 검증

4-bit Current Count와
4-bit Target Count의 전체 조합을 검증한다.

```text
Current Count : 16 combinations
Target Count  : 16 combinations

Total = 16 × 16 = 256 combinations
```

ModelSim에서 전체 256개 입력 조합을
자동 검증하는 Testbench를 권장한다.

검증 대상:

- next_count
- target_valid
- target_reached
- next_reached
- overflow

각 Flag의 정확한 의미와
Overflow 발생 조건은 FACT_09를 따른다.

### 13.6. 실제 보드 테스트

BUS Switch 및 버튼을 이용하여
Current Count와 Target Count를 입력하고
LED 또는 7-Segment로 결과를 확인한다.

### 13.7. 검증 산출물

```text
FACT_ALU.v
TB_FACT_ALU.v
FACT_ALU_TEST_TOP.v
FACT_ALU_Test_Result.md
FACT_ALU_ModelSim.png
FACT_ALU_Board_Test.png
```

### 13.8. PASS 기준

- 필수 ALU Test Case PASS
- 전체 입력 조합 검증 PASS
- 목표값 비교 정상
- 최대값 15 유지
- Overflow 처리 정상
- 실제 보드 결과 일치

</details>

---

<a name="vp-11"></a>

## 14. FACT_REG 검증

<details>
<summary><b>FACT_REG 검증 상세 보기</b></summary>

### 14.1. 담당 개발자

Developer A

### 14.2. 주요 검증 기능

- 현재 생산 수량 저장
- 목표 생산 수량 저장
- 설정값 갱신
- 생산 수량 갱신
- 데이터 유지
- RESET 처리

### 14.3. REG Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-REG-001 | Hardware RESET | 초기값 |
| TC-REG-002 | Target Write | 목표값 저장 |
| TC-REG-003 | Target Write Disable | 기존값 유지 |
| TC-REG-004 | Current Count Update | 수량 갱신 |
| TC-REG-005 | Count Update Disable | 기존값 유지 |
| TC-REG-006 | Minimum Count | 0 |
| TC-REG-007 | Maximum Count | 15 |
| TC-REG-008 | Logical RESET | 정의된 초기화 |
| TC-REG-009 | RESET과 Update 동시 | RESET 우선 |
| TC-REG-010 | 연속 Update | 정상 |
| TC-REG-011 | STOP 중 Count Update 차단 | 기존값 유지 |
| TC-REG-012 | RUN 중 Target 변경 차단 | 기존값 유지 |

TC-REG-011 및 TC-REG-012는
FSM에서 생성한 Enable을 포함하여 검증한다.

### 14.4. PASS 기준

- 저장값 정확
- Enable 동작 정상
- Hold 동작 정상
- RESET 우선순위 정상
- 최대 및 최소 범위 정상

</details>

---

<a name="vp-12"></a>

## 15. FACT_FSM 검증

<details>
<summary><b>FACT_FSM 검증 상세 보기</b></summary>

### 15.1. 담당 개발자

Developer A

### 15.2. 시스템 상태

| State | Description |
|---|---|
| IDLE | 생산 대기 |
| RUN | 생산 진행 |
| STOP | 일시 정지 |
| DONE | 생산 완료 |
| ERROR | 오류 상태 |

### 15.3. 상태 전이 구성도

```mermaid
stateDiagram-v2

    [*] --> IDLE

    IDLE --> RUN : START and Valid Target

    RUN --> STOP : STOP

    STOP --> RUN : START

    RUN --> DONE : Target Reached

    IDLE --> ERROR : ERROR

    RUN --> ERROR : ERROR

    STOP --> ERROR : ERROR

    DONE --> ERROR : ERROR

    RUN --> IDLE : RESET

    STOP --> IDLE : RESET

    DONE --> IDLE : RESET

    ERROR --> IDLE : RESET
```

상태 전이 구성도는 기본 검증 모델이다.

최종 상태 전이 및 예외 조건은
FACT_09의 승인된 정의를 우선 적용한다.

### 15.4. FSM Test Case

| ID | Initial State | Input | Expected State |
|---|---|---|---|
| TC-FSM-001 | Any | Hardware RESET | IDLE |
| TC-FSM-002 | IDLE | START, Valid Target | RUN |
| TC-FSM-003 | IDLE | START, Invalid Target | IDLE |
| TC-FSM-004 | IDLE | STOP | IDLE |
| TC-FSM-005 | RUN | STOP | STOP |
| TC-FSM-006 | STOP | START | RUN |
| TC-FSM-007 | RUN | Product, Target Not Reached | RUN |
| TC-FSM-008 | RUN | Final Product | DONE |
| TC-FSM-009 | DONE | START | DONE |
| TC-FSM-010 | RUN | ERROR | ERROR |
| TC-FSM-011 | ERROR | START | ERROR |
| TC-FSM-012 | ERROR | RESET | IDLE |
| TC-FSM-013 | DONE | RESET | IDLE |
| TC-FSM-014 | STOP | RESET | IDLE |
| TC-FSM-015 | RUN | RESET | IDLE |
| TC-FSM-016 | Invalid State | Clock | ERROR |

### 15.5. 동시 명령 검증

| ID | Input Condition | Expected Result |
|---|---|---|
| TC-FSM-017 | RESET + START | RESET 우선 |
| TC-FSM-018 | RESET + ERROR | RESET 우선 |
| TC-FSM-019 | ERROR + STOP | ERROR 우선 |
| TC-FSM-020 | ERROR + Product | ERROR 우선 |
| TC-FSM-021 | STOP + Product | STOP 우선 |
| TC-FSM-022 | START + STOP | START 차단 |
| TC-FSM-023 | STOP + Final Product | STOP 우선 |

동시 명령 우선순위는
FACT_10의 설계 표준을 기준으로 하며
FACT_09와 공동 검토하여 확정한다.

### 15.6. FSM Output Verification

| State | Motor Enable | Count Update |
|---|---|---|
| IDLE | 0 | 차단 |
| RUN | 1 | 유효한 Product 입력 시 |
| STOP | 0 | 차단 |
| DONE | 0 | 차단 |
| ERROR | 0 | 차단 |

### 15.7. Event Pulse Verification

| ID | Test Item | Expected Result |
|---|---|---|
| TC-FSM-024 | DONE 진입 | done_pulse 1 Clock |
| TC-FSM-025 | DONE 유지 | 추가 Pulse 없음 |
| TC-FSM-026 | ERROR 진입 | error_pulse 1 Clock |
| TC-FSM-027 | ERROR 유지 | 추가 Pulse 없음 |

### 15.8. PASS 기준

- 모든 필수 상태 전이 정상
- 명령 우선순위 정상
- RUN 상태에서만 생산 수량 증가 허용
- DONE 상태에서 모터 정지
- ERROR 상태에서 모터 정지
- ERROR 상태에서 START 차단
- RESET 이후 IDLE 복귀
- 완료 및 오류 Pulse 정상

</details>

---

<a name="vp-13"></a>

## 16. FACT_CMD_CTRL 검증

<details>
<summary><b>FACT_CMD_CTRL 검증 상세 보기</b></summary>

### 16.1. 담당 개발자

Developer A

### 16.2. 주요 기능

- Board Command 처리
- UART Command 처리
- 명령 Decode
- 명령 Pulse 생성
- 동시 명령 처리

### 16.3. UART Command 제안

| Command | ASCII HEX | Function |
|---|---|---|
| S | 53 | START |
| P | 50 | STOP |
| R | 52 | RESET |
| C | 43 | Product Count Event |
| F | 46 | Forward |
| B | 42 | Backward |
| Q | 51 | Status Request |

최종 명령 문자는
FACT_09의 승인된 정의를 따른다.

### 16.4. Command Test Case

| ID | Input | Expected Result |
|---|---|---|
| TC-CMD-001 | Board START | START Pulse |
| TC-CMD-002 | Board STOP | STOP Pulse |
| TC-CMD-003 | Board RESET | RESET Pulse |
| TC-CMD-004 | Board Product | Product Pulse |
| TC-CMD-005 | Board ERROR | ERROR Pulse |
| TC-CMD-006 | UART S | START Pulse |
| TC-CMD-007 | UART P | STOP Pulse |
| TC-CMD-008 | UART R | RESET Pulse |
| TC-CMD-009 | UART C | Product Pulse |
| TC-CMD-010 | UART F | Forward Command |
| TC-CMD-011 | UART B | Backward Command |
| TC-CMD-012 | UART Q | Status Request |
| TC-CMD-013 | Undefined Command | 제어 명령 미발생 |
| TC-CMD-014 | rx_valid = 0 | UART 명령 미발생 |
| TC-CMD-015 | Board/UART 동시 명령 | 정의된 우선순위 |
| TC-CMD-016 | 동일 Product 명령 동시 입력 | 중복 처리 정책 준수 |

### 16.5. PASS 기준

- 정의된 명령 정상 Decode
- 유효하지 않은 명령 차단
- 명령 Pulse 정상
- Board 및 UART 명령 처리 정상
- 동시 명령 정책 준수

</details>

---

<a name="vp-14"></a>

## 17. FACT_UART_RX 검증

<details>
<summary><b>FACT_UART_RX 검증 상세 보기</b></summary>

### 17.1. 담당 개발자

Developer A

### 17.2. UART 기본 설정

| Item | Proposed Value |
|---|---|
| Baud Rate | 9600 bps |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1 |
| Flow Control | None |
| Bit Order | LSB First |
| Idle Level | High |

실제 설정값은 FACT_09 및
보드 검증 결과에 따라 확정한다.

### 17.3. UART Frame

```text
Idle | Start | D0 D1 D2 D3 D4 D5 D6 D7 | Stop

  1  |   0   |       8-bit Data        |  1
```

### 17.4. RX Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-RX-001 | RESET | Idle |
| TC-RX-002 | Receive 8'h00 | 8'h00 |
| TC-RX-003 | Receive 8'hFF | 8'hFF |
| TC-RX-004 | Receive 8'h55 | 8'h55 |
| TC-RX-005 | Receive 8'hAA | 8'hAA |
| TC-RX-006 | Receive ASCII S | 8'h53 |
| TC-RX-007 | Receive ASCII P | 8'h50 |
| TC-RX-008 | Receive ASCII R | 8'h52 |
| TC-RX-009 | Consecutive Frames | 정상 수신 |
| TC-RX-010 | Invalid Start Bit | 정상 데이터 미발생 |
| TC-RX-011 | Invalid Stop Bit | rx_error 발생 |
| TC-RX-012 | RESET during RX | 수신 초기화 |
| TC-RX-013 | rx_valid Pulse | 1 Clock |
| TC-RX-014 | Idle RXD High | 정상 대기 |
| TC-RX-015 | Baud Timing | 허용 범위 충족 |

### 17.5. 실제 보드 테스트

PC의 Serial Terminal과
HBE-Combo III RS-232 포트를 이용한다.

수신 데이터는 테스트용 LED,
7-Segment 또는 SignalTap으로 확인한다.

### 17.6. PASS 기준

- 정상 UART Frame 수신
- 수신 데이터 정확
- rx_valid 정상
- 잘못된 Frame 처리 정상
- 연속 수신 정상
- 실제 PC 통신 정상

</details>

---

<a name="vp-15"></a>

## 18. FACT_UART_TX 검증

<details>
<summary><b>FACT_UART_TX 검증 상세 보기</b></summary>

### 18.1. 담당 개발자

Developer A

### 18.2. TX Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-TX-001 | RESET | TXD High |
| TC-TX-002 | Send 8'h00 | 정상 Frame |
| TC-TX-003 | Send 8'hFF | 정상 Frame |
| TC-TX-004 | Send 8'h55 | 정상 Frame |
| TC-TX-005 | Send 8'hAA | 정상 Frame |
| TC-TX-006 | Send ASCII S | 8'h53 |
| TC-TX-007 | Start Bit | Low |
| TC-TX-008 | Stop Bit | High |
| TC-TX-009 | LSB First | 정상 |
| TC-TX-010 | tx_busy | 전송 중 활성 |
| TC-TX-011 | tx_done | 완료 Pulse |
| TC-TX-012 | Request during Busy | 정의된 처리 |
| TC-TX-013 | Consecutive Transmission | 정상 |
| TC-TX-014 | RESET during TX | Idle 복귀 |
| TC-TX-015 | Baud Timing | 허용 범위 충족 |

### 18.3. 실제 보드 테스트

```mermaid
flowchart LR

    FPGA["HBE-Combo III"]

    TX["UART TX"]

    RS232["RS-232 Transceiver"]

    PC["PC Serial Terminal"]

    FPGA --> TX --> RS232 --> PC
```

### 18.4. PASS 기준

- Start Bit 정상
- Data Bit 정확
- Stop Bit 정상
- Baud Timing 정상
- Busy 및 Done 정상
- 실제 PC 수신 데이터 일치

</details>

---

<a name="vp-16"></a>

## 19. FACT_STATUS_TX 검증

<details>
<summary><b>FACT_STATUS_TX 검증 상세 보기</b></summary>

### 19.1. 담당 개발자

Developer A

### 19.2. 주요 기능

- 시스템 상태 전송
- 현재 생산 수량 전송
- 목표 생산 수량 전송
- UART TX Handshake 처리
- 상태 데이터 Snapshot

### 19.3. 상태 메시지 예시

```text
STATE=IDLE,CURRENT=0,TARGET=5

STATE=RUN,CURRENT=2,TARGET=5

STATE=STOP,CURRENT=2,TARGET=5

STATE=DONE,CURRENT=5,TARGET=5

STATE=ERROR,CURRENT=2,TARGET=5
```

위 문자열은 통신 메시지 제안 형식이다.

최종 문자열 구성, 구분 문자,
줄바꿈 및 전송 시점은 공동 협의한다.

### 19.4. Status TX Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-STATUS-001 | IDLE Status Request | IDLE 정보 |
| TC-STATUS-002 | RUN Status Request | RUN 정보 |
| TC-STATUS-003 | STOP Status Request | STOP 정보 |
| TC-STATUS-004 | DONE Status Request | DONE 정보 |
| TC-STATUS-005 | ERROR Status Request | ERROR 정보 |
| TC-STATUS-006 | Current Count 0 | 정상 변환 |
| TC-STATUS-007 | Current Count 15 | 정상 변환 |
| TC-STATUS-008 | Target Count 15 | 정상 변환 |
| TC-STATUS-009 | TX Busy | Handshake 준수 |
| TC-STATUS-010 | 상태 변경 중 전송 | Snapshot 일관성 |
| TC-STATUS-011 | 연속 Status Request | 정의된 처리 |
| TC-STATUS-012 | RESET | 정상 초기화 |

### 19.5. PASS 기준

- 상태 정보 정확
- 생산 수량 정확
- 목표 수량 정확
- UART Handshake 정상
- 메시지 전송 중 데이터 일관성 유지
- PC Terminal 출력 정상

</details>

---

<a name="vp-17"></a>

## 20. FACT_INPUT_CTRL 검증

<details>
<summary><b>FACT_INPUT_CTRL 검증 상세 보기</b></summary>

### 20.1. 담당 개발자

Developer B

### 20.2. 주요 기능

- Push Button 입력 처리
- BUS Switch 입력 처리
- Synchronizer
- Debounce
- Edge Detection
- Command Pulse 생성

### 20.3. Board Input 제안

| Input | Function |
|---|---|
| Button 1 | START |
| Button 2 | STOP |
| Button 3 | Product Detection |
| Button 4 | ERROR |
| Button D | Logical RESET |
| BUS SW1~4 | Target Count |
| BUS SW5 | Motor Direction |

실제 버튼 및 스위치 할당은
FACT_09와 보드 회로를 확인하여 확정한다.

### 20.4. Input Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-INPUT-001 | RESET | 초기 상태 |
| TC-INPUT-002 | START Button | 1 Pulse |
| TC-INPUT-003 | STOP Button | 1 Pulse |
| TC-INPUT-004 | Product Button | 1 Pulse |
| TC-INPUT-005 | ERROR Button | 1 Pulse |
| TC-INPUT-006 | Logical RESET Button | 1 Pulse |
| TC-INPUT-007 | Long Button Press | 반복 Pulse 없음 |
| TC-INPUT-008 | Release and Repress | 새로운 Pulse |
| TC-INPUT-009 | Button Chattering | 불필요한 Pulse 제거 |
| TC-INPUT-010 | Simultaneous Buttons | 정의된 입력 처리 |
| TC-INPUT-011 | BUS Switch 0 | 0 |
| TC-INPUT-012 | BUS Switch 1 | 1 |
| TC-INPUT-013 | BUS Switch 5 | 5 |
| TC-INPUT-014 | BUS Switch 10 | 10 |
| TC-INPUT-015 | BUS Switch 15 | 15 |
| TC-INPUT-016 | Motor Direction Switch | 방향값 변경 |
| TC-INPUT-017 | RESET 중 Button Hold | 의도하지 않은 Pulse 없음 |
| TC-INPUT-018 | BUS Switch 변경 | 안정화 이후 반영 |

### 20.5. Debounce 검증

```mermaid
flowchart LR

    A["Physical Button"]

    B["Synchronizer"]

    C["Debounce"]

    D["Edge Detection"]

    E["Command Pulse"]

    A --> B --> C --> D --> E
```

### 20.6. 실제 보드 검증

각 버튼을 다음 조건에서 확인한다.

- 짧게 누르기
- 길게 누르기
- 해제 후 다시 누르기
- 반복 입력
- 두 버튼 동시 입력
- RESET 이후 입력

### 20.7. PASS 기준

- 버튼 1회 입력당 Pulse 1회
- 장시간 입력 시 반복 Pulse 없음
- BUS Switch 값 정확
- Debounce 정상
- RESET 해제 시 오동작 없음

</details>

---

<a name="vp-18"></a>

## 21. FACT_TIMER 검증

<details>
<summary><b>FACT_TIMER 검증 상세 보기</b></summary>

### 21.1. 담당 개발자

Developer B

### 21.2. 주요 기능

- Debounce Enable 생성
- 7-Segment Scan Enable 생성
- Motor Step Enable 생성
- PIEZO Timing Enable 생성
- LCD Timing Enable 생성

### 21.3. Timer Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-TIMER-001 | RESET | Counter 초기화 |
| TC-TIMER-002 | Debounce Enable | 설정 주기 일치 |
| TC-TIMER-003 | Scan Enable | 설정 주기 일치 |
| TC-TIMER-004 | Motor Step Enable | 설정 주기 일치 |
| TC-TIMER-005 | PIEZO Enable | 설정 주기 일치 |
| TC-TIMER-006 | LCD Enable | 설정 주기 일치 |
| TC-TIMER-007 | Enable Width | 정의된 Clock 길이 |
| TC-TIMER-008 | Counter Maximum | 정상 |
| TC-TIMER-009 | Counter Wrap | 정상 |
| TC-TIMER-010 | Multiple Enables | 독립 정상 동작 |
| TC-TIMER-011 | RESET during Count | 초기화 |
| TC-TIMER-012 | Minimum Divider | 정상 |

### 21.4. Enable 검증 공식

```text
DIV_COUNT = CLK_FREQ_HZ / TICK_FREQ_HZ

Actual Tick Frequency =
    CLK_FREQ_HZ / DIV_COUNT
```

실제 Clock 주파수 및
정수 분주 오차를 확인한다.

### 21.5. Simulation 가속 검증

긴 Timer 주기를 검증할 경우
Simulation용 Parameter를 사용할 수 있다.

다만 실제 FPGA용 Parameter와
Simulation용 Parameter를 구분하여 기록한다.

실제 시간 관련 기능은
최종 보드에서도 확인한다.

### 21.6. PASS 기준

- Clock Enable 주기 정확
- Counter 범위 정상
- RESET 정상
- 각 Enable 독립 동작
- 실제 Clock 기준 타이밍 충족

</details>

---

<a name="vp-19"></a>

## 22. FACT_SEG_CTRL 검증

<details>
<summary><b>FACT_SEG_CTRL 검증 상세 보기</b></summary>

### 22.1. 담당 개발자

Developer B

### 22.2. 표시 구성

```text
+----------------+----------------+
| Current Count  | Target Count   |
+----------------+----------------+
| 0  0  0  3     | 0  0  1  0    |
+----------------+----------------+
```

현재 수량 4자리와
목표 수량 4자리로 구성한다.

### 22.3. 7-Segment Test Case

| ID | Current | Target | Expected Display |
|---|---:|---:|---|
| TC-SEG-001 | 0 | 0 | 0000 0000 |
| TC-SEG-002 | 0 | 5 | 0000 0005 |
| TC-SEG-003 | 1 | 5 | 0001 0005 |
| TC-SEG-004 | 5 | 5 | 0005 0005 |
| TC-SEG-005 | 9 | 10 | 0009 0010 |
| TC-SEG-006 | 10 | 15 | 0010 0015 |
| TC-SEG-007 | 14 | 15 | 0014 0015 |
| TC-SEG-008 | 15 | 15 | 0015 0015 |

### 22.4. Scan Verification

| ID | Test Item | Expected Result |
|---|---|---|
| TC-SEG-009 | SEG_COM Scan | 8자리 정상 |
| TC-SEG-010 | SEG_DATA Decode | 숫자 일치 |
| TC-SEG-011 | Scan Direction | 자리 순서 일치 |
| TC-SEG-012 | Active Level | 보드 규격 일치 |
| TC-SEG-013 | Ghosting | 없음 |
| TC-SEG-014 | Visible Flicker | 없음 |
| TC-SEG-015 | RESET | 정의된 초기 표시 |
| TC-SEG-016 | Count Update | 표시값 갱신 |

### 22.5. 추가 검증

숫자 0부터 9까지
모든 Segment Decoder 값을 검증한다.

### 22.6. PASS 기준

- 현재 수량 정확
- 목표 수량 정확
- 10진수 변환 정확
- 8자리 Scan 정상
- 자리 순서 정상
- 불필요한 Segment 점등 없음
- 실제 보드 가독성 확보

</details>

---

<a name="vp-20"></a>

## 23. FACT_STEP_MOTOR 검증

<details>
<summary><b>FACT_STEP_MOTOR 검증 상세 보기</b></summary>

### 23.1. 담당 개발자

Developer B

### 23.2. 주요 기능

- Motor START
- Motor STOP
- Forward Rotation
- Backward Rotation
- Half-Step Sequence
- RESET 안전 정지
- DONE 안전 정지
- ERROR 안전 정지

### 23.3. Half-Step Sequence

| Index | MOTOR_DATA |
|---:|---|
| 0 | 1100 |
| 1 | 0100 |
| 2 | 0110 |
| 3 | 0010 |
| 4 | 0011 |
| 5 | 0001 |
| 6 | 1001 |
| 7 | 1000 |

위 Sequence는 기존 HBE-Combo III
실습 결과를 참고한 검증 기준이다.

실제 코일 연결 순서와
회전 방향은 보드에서 확인한다.

### 23.4. Motor Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-MOTOR-001 | Hardware RESET | 안전 정지 |
| TC-MOTOR-002 | Motor Enable = 0 | 정지 |
| TC-MOTOR-003 | Motor Enable = 1 | 회전 |
| TC-MOTOR-004 | Forward Sequence | 정상 순환 |
| TC-MOTOR-005 | Backward Sequence | 역순 순환 |
| TC-MOTOR-006 | Sequence Index 7 | 정상 Wrap |
| TC-MOTOR-007 | Sequence Index 0 | 정상 역방향 Wrap |
| TC-MOTOR-008 | Step Enable | Step 1회 진행 |
| TC-MOTOR-009 | Step Enable 없음 | Sequence 유지 |
| TC-MOTOR-010 | STOP | 안전 정지 |
| TC-MOTOR-011 | Restart | 정상 회전 |
| TC-MOTOR-012 | DONE | 안전 정지 |
| TC-MOTOR-013 | ERROR | 안전 정지 |
| TC-MOTOR-014 | RESET during Rotation | 안전 정지 |
| TC-MOTOR-015 | Direction Change | 정의된 방향 정책 |
| TC-MOTOR-016 | Repeated START/STOP | 정상 |

### 23.5. Motor 안전 정지 검증

motor_enable이 비활성화되면
다음 Motor Step Enable까지 기다리지 않고
정의된 안전 정지 출력으로 전환한다.

RTL 제어 지연과 실제 기계적 정지 시간은
구분하여 확인한다.

### 23.6. 실제 보드 테스트

| Test Item | Expected |
|---|---|
| Forward Rotation | 정상 |
| Backward Rotation | 정상 |
| STOP | 정상 |
| Restart | 정상 |
| RESET | 정상 |
| Abnormal Vibration | 없음 |
| Abnormal Noise | 없음 |
| Abnormal Heating | 없음 |

### 23.7. 방향 변경 검증

RUN 중 방향 변경 허용 여부는
FACT_09의 정의를 따른다.

V1.0에서는 정지 상태에서 방향을
변경한 후 재시작하는 방식을 우선 권장한다.

### 23.8. PASS 기준

- Half-Step Sequence 정확
- 정방향 및 역방향 회전 정상
- START 및 STOP 정상
- RESET 시 안전 정지
- DONE 및 ERROR 시 안전 정지
- 비정상 진동 및 소음 없음

</details>

---

<a name="vp-21"></a>

## 24. FACT_PIEZO_CTRL 검증

<details>
<summary><b>FACT_PIEZO_CTRL 검증 상세 보기</b></summary>

### 24.1. 담당 개발자

Developer B

### 24.2. 주요 기능

- 생산 완료 알림
- 오류 발생 알림
- 알림음 지속 시간 제어
- 오류 알림 우선 처리
- RESET 무음 처리

### 24.3. 알림음 정책

| Event | Expected |
|---|---|
| IDLE | 무음 |
| RUN | 무음 |
| STOP | 무음 |
| DONE Event | 완료 알림음 |
| ERROR Event | 오류 알림음 |
| RESET | 무음 |

### 24.4. PIEZO Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-PIEZO-001 | RESET | 무음 |
| TC-PIEZO-002 | IDLE | 무음 |
| TC-PIEZO-003 | RUN | 무음 |
| TC-PIEZO-004 | STOP | 무음 |
| TC-PIEZO-005 | done_pulse | 완료 알림음 |
| TC-PIEZO-006 | error_pulse | 오류 알림음 |
| TC-PIEZO-007 | DONE 유지 | 불필요한 재시작 없음 |
| TC-PIEZO-008 | ERROR 유지 | 정의된 알림 정책 |
| TC-PIEZO-009 | DONE + ERROR Event | ERROR 우선 |
| TC-PIEZO-010 | RESET during Sound | 무음 |
| TC-PIEZO-011 | Sound Duration | 설정값 일치 |
| TC-PIEZO-012 | Sound Frequency | 설정값 일치 |

### 24.5. 실제 보드 검증

완료 알림음과 오류 알림음이
사용자에게 구분 가능해야 한다.

정확한 주파수와 지속 시간은
공통 설계 검토 후 확정한다.

### 24.6. PASS 기준

- 완료 알림 정상
- 오류 알림 정상
- 두 알림음 구분 가능
- 알림 시간 정상
- RESET 시 무음

</details>

---

<a name="vp-22"></a>

## 25. FACT_LCD_CTRL 검증

<details>
<summary><b>FACT_LCD_CTRL 검증 상세 보기</b></summary>

### 25.1. 담당 개발자

Developer B

### 25.2. 주요 기능

- LCD 초기화
- 시스템 상태 표시
- 현재 생산 수량 표시
- 목표 생산 수량 표시
- 상태 변경 시 화면 갱신

### 25.3. LCD 표시 예시

IDLE:

```text
STATE: IDLE
CNT:00 TGT:05
```

RUN:

```text
STATE: RUN
CNT:03 TGT:05
```

STOP:

```text
STATE: STOP
CNT:03 TGT:05
```

DONE:

```text
STATE: DONE
CNT:05 TGT:05
```

ERROR:

```text
STATE: ERROR
CNT:03 TGT:05
```

위 문자열은 표시 형식 제안이다.

실제 LCD 또는 VFD의 표시 가능 문자 수,
주소 및 화면 구성에 맞게 확정한다.

### 25.4. LCD Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-LCD-001 | Hardware RESET | 정상 초기화 |
| TC-LCD-002 | IDLE State | IDLE 표시 |
| TC-LCD-003 | RUN State | RUN 표시 |
| TC-LCD-004 | STOP State | STOP 표시 |
| TC-LCD-005 | DONE State | DONE 표시 |
| TC-LCD-006 | ERROR State | ERROR 표시 |
| TC-LCD-007 | Current Count 0 | 정상 표시 |
| TC-LCD-008 | Current Count 15 | 정상 표시 |
| TC-LCD-009 | Target Count 15 | 정상 표시 |
| TC-LCD-010 | State Change | 화면 갱신 |
| TC-LCD-011 | Count Change | 수량 갱신 |
| TC-LCD-012 | Repeated Update | 정상 |
| TC-LCD-013 | Character Position | 정상 |
| TC-LCD-014 | Enable Timing | 규격 충족 |
| TC-LCD-015 | RESET during Update | 정상 복구 |

### 25.5. LCD Interface 검증

- LCD_E
- LCD_RS
- LCD_RW
- LCD_DATA

각 신호의 Setup Time,
Hold Time 및 Enable Pulse Width를 확인한다.

### 25.6. PASS 기준

- 초기화 정상
- 문자 표시 정상
- 상태 표시 정확
- 생산 수량 정확
- 목표 수량 정확
- 문자 위치 정상
- 화면 갱신 정상
- 불필요한 화면 깜빡임 없음

</details>

---

<a name="vp-23"></a>

## 26. FACT_LED_CTRL 검증

<details>
<summary><b>FACT_LED_CTRL 검증 상세 보기</b></summary>

### 26.1. 담당 개발자

Developer B

### 26.2. 기능 구분

FACT_LED_CTRL은 V1.0 선택 기능이다.

### 26.3. LED 표시 제안

| LED | Function |
|---|---|
| LED0 | IDLE |
| LED1 | RUN |
| LED2 | STOP |
| LED3 | DONE |
| LED4 | ERROR |
| LED5 | Motor Enable |
| LED6 | Motor Direction |
| LED7 | UART Activity |

### 26.4. LED Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-LED-001 | IDLE | 해당 LED 점등 |
| TC-LED-002 | RUN | 해당 LED 점등 |
| TC-LED-003 | STOP | 해당 LED 점등 |
| TC-LED-004 | DONE | 해당 LED 점등 |
| TC-LED-005 | ERROR | 해당 LED 점등 |
| TC-LED-006 | Motor Enable | 상태 일치 |
| TC-LED-007 | Motor Direction | 방향 일치 |
| TC-LED-008 | UART Activity | 정의된 표시 |
| TC-LED-009 | RESET | 초기 상태 표시 |

### 26.5. PASS 기준

- 시스템 상태 표시 정확
- Motor 상태 표시 정확
- Active Level 정상
- 불필요한 LED 점등 없음

선택 기능을 구현하지 않은 경우
검증 상태는 N/A로 기록한다.

</details>

---

<a name="vp-24"></a>

## 27. FACT_TOP 통합 검증

<details>
<summary><b>FACT_TOP Integration 상세 보기</b></summary>

### 27.1. 담당 개발자

| Item | Owner |
|---|---|
| FACT_TOP RTL | Developer A |
| Integration Testbench | Developer B |
| Integration QSF | Developer A |
| Integration SDC | Developer A |
| Integration Review | Developer A/B |
| FPGA Integration Test | Developer A/B |

### 27.2. 통합 검증 구성도

```mermaid
flowchart TD

    BOARD["Board Input"]

    UART_RX["FACT_UART_RX"]

    INPUT["FACT_INPUT_CTRL"]

    CMD["FACT_CMD_CTRL"]

    ALU["FACT_ALU"]

    REG["FACT_REG"]

    FSM["FACT_FSM"]

    TIMER["FACT_TIMER"]

    SEG["FACT_SEG_CTRL"]

    MOTOR["FACT_STEP_MOTOR"]

    PIEZO["FACT_PIEZO_CTRL"]

    LCD["FACT_LCD_CTRL"]

    LED["FACT_LED_CTRL"]

    STATUS["FACT_STATUS_TX"]

    UART_TX["FACT_UART_TX"]

    BOARD --> INPUT --> CMD

    UART_RX --> CMD

    CMD --> FSM

    REG --> ALU

    ALU --> FSM

    ALU --> REG

    FSM --> REG

    FSM --> MOTOR

    FSM --> PIEZO

    FSM --> LCD

    FSM --> LED

    REG --> SEG

    REG --> LCD

    FSM --> STATUS

    REG --> STATUS

    STATUS --> UART_TX

    TIMER --> INPUT

    TIMER --> SEG

    TIMER --> MOTOR

    TIMER --> PIEZO

    TIMER --> LCD
```

위 구성도는 기능적 검증 관계를 나타낸다.

실제 RTL 연결은 FACT_05 및
FACT_09의 최종 정의를 따른다.

### 27.3. 통합 검증 사전 조건

- [ ] 필수 RTL 모듈 작성 완료
- [ ] Interface Review 완료
- [ ] Module Compilation 완료
- [ ] Module Simulation 완료
- [ ] Module FPGA 검증 완료 또는 통합 검증 대상으로 지정
- [ ] GitHub 최신 소스 확보
- [ ] FACT_TOP 작성 완료
- [ ] TB_FACT_TOP 작성 완료
- [ ] Pin Assignment 확인
- [ ] Timing Constraint 확인

### 27.4. 통합 Test Case

| ID | Test Item | Expected Result |
|---|---|---|
| TC-TOP-001 | Hardware RESET | IDLE |
| TC-TOP-002 | Target Count Setting | 목표값 저장 |
| TC-TOP-003 | Invalid Target START | RUN 차단 |
| TC-TOP-004 | Valid Target START | RUN |
| TC-TOP-005 | Motor START | 정상 회전 |
| TC-TOP-006 | Product Detection | Count + 1 |
| TC-TOP-007 | 7-Segment Update | 수량 일치 |
| TC-TOP-008 | LCD Update | 상태 및 수량 일치 |
| TC-TOP-009 | STOP | 모터 정지 |
| TC-TOP-010 | Product during STOP | 수량 유지 |
| TC-TOP-011 | Restart | RUN 복귀 |
| TC-TOP-012 | Target Reached | DONE |
| TC-TOP-013 | Motor Stop at DONE | 정지 |
| TC-TOP-014 | PIEZO at DONE | 완료 알림 |
| TC-TOP-015 | Product after DONE | 수량 유지 |
| TC-TOP-016 | ERROR during RUN | ERROR |
| TC-TOP-017 | Motor Stop at ERROR | 정지 |
| TC-TOP-018 | PIEZO at ERROR | 오류 알림 |
| TC-TOP-019 | START during ERROR | 차단 |
| TC-TOP-020 | RESET after ERROR | IDLE |
| TC-TOP-021 | UART START | RUN |
| TC-TOP-022 | UART STOP | STOP |
| TC-TOP-023 | UART RESET | IDLE |
| TC-TOP-024 | UART Product | 수량 증가 |
| TC-TOP-025 | UART Status Request | 상태 전송 |
| TC-TOP-026 | Minimum Target 1 | 정상 완료 |
| TC-TOP-027 | Maximum Target 15 | 정상 완료 |
| TC-TOP-028 | Count Overflow | 발생하지 않음 |
| TC-TOP-029 | Repeated Production | 정상 |
| TC-TOP-030 | RESET during RUN | 안전 초기화 |
| TC-TOP-031 | Board/UART 동시 입력 | 우선순위 준수 |
| TC-TOP-032 | RUN 중 목표값 변경 | 설정값 보호 |
| TC-TOP-033 | 장시간 Product Button | 수량 1회 증가 |
| TC-TOP-034 | STOP + Product | 수량 증가 차단 |
| TC-TOP-035 | ERROR + Product | 수량 증가 차단 |

### 27.5. 통합 시나리오 A — 정상 생산

```mermaid
sequenceDiagram

    participant USER as User

    participant CTRL as FACT Controller

    participant MOTOR as Step Motor

    participant DISP as Display

    participant PIEZO as PIEZO

    USER->>CTRL: RESET

    CTRL->>DISP: IDLE

    USER->>CTRL: Target = 5

    USER->>CTRL: START

    CTRL->>MOTOR: Motor ON

    CTRL->>DISP: RUN

    loop Product Detection 1 to 4

        USER->>CTRL: Product Event

        CTRL->>DISP: Current Count Update

    end

    USER->>CTRL: Final Product Event

    CTRL->>MOTOR: Motor OFF

    CTRL->>DISP: DONE / Count 5

    CTRL->>PIEZO: Completion Sound
```

### 27.6. 정상 생산 예상 결과

| Step | Input | State | Count | Motor |
|---:|---|---|---:|---|
| 1 | RESET | IDLE | 0 | OFF |
| 2 | Target = 5 | IDLE | 0 | OFF |
| 3 | START | RUN | 0 | ON |
| 4 | Product | RUN | 1 | ON |
| 5 | Product | RUN | 2 | ON |
| 6 | Product | RUN | 3 | ON |
| 7 | Product | RUN | 4 | ON |
| 8 | Product | DONE | 5 | OFF |
| 9 | Product | DONE | 5 | OFF |

### 27.7. 통합 시나리오 B — STOP 및 재시작

| Step | Input | State | Count | Motor |
|---:|---|---|---:|---|
| 1 | RESET | IDLE | 0 | OFF |
| 2 | Target = 5 | IDLE | 0 | OFF |
| 3 | START | RUN | 0 | ON |
| 4 | Product | RUN | 1 | ON |
| 5 | Product | RUN | 2 | ON |
| 6 | STOP | STOP | 2 | OFF |
| 7 | Product | STOP | 2 | OFF |
| 8 | START | RUN | 2 | ON |
| 9 | Product | RUN | 3 | ON |
| 10 | Product | RUN | 4 | ON |
| 11 | Product | DONE | 5 | OFF |

### 27.8. 통합 시나리오 C — ERROR 처리

| Step | Input | State | Count | Motor |
|---:|---|---|---:|---|
| 1 | RESET | IDLE | 0 | OFF |
| 2 | Target = 5 | IDLE | 0 | OFF |
| 3 | START | RUN | 0 | ON |
| 4 | Product | RUN | 1 | ON |
| 5 | Product | RUN | 2 | ON |
| 6 | ERROR | ERROR | 2 | OFF |
| 7 | START | ERROR | 2 | OFF |
| 8 | Product | ERROR | 2 | OFF |
| 9 | RESET | IDLE | 0 | OFF |

ERROR 진입 시 현재 생산 수량 유지 정책은
FACT_09와 일치하는지 최종 확인한다.

### 27.9. 통합 시나리오 D — UART 제어

| Step | Input | Expected |
|---:|---|---|
| 1 | RESET | IDLE |
| 2 | Target Setting | 유효 목표값 저장 |
| 3 | UART S | RUN |
| 4 | UART C | Count + 1 |
| 5 | UART Q | 상태 메시지 |
| 6 | UART P | STOP |
| 7 | UART S | RUN |
| 8 | UART R | IDLE |

### 27.10. 통합 PASS 기준

- 모든 필수 통합 Test Case PASS
- 시스템 상태 정상
- 생산 수량 정확
- 목표 수량 정확
- Step Motor 제어 정상
- 7-Segment 표시 정상
- LCD 표시 정상
- PIEZO 알림 정상
- UART 통신 정상
- RESET 및 ERROR 복구 정상
- 필수 Test Case FAIL 0

</details>

---

<a name="vp-25"></a>

## 28. Regression Test

<details>
<summary><b>Regression Test 상세 보기</b></summary>

### 28.1. Regression Test 목적

RTL 수정 이후 기존에 정상 동작하던
기능이 영향을 받지 않았는지 검증한다.

### 28.2. Regression Test 절차

```mermaid
flowchart TD

    A["RTL Modification"]

    B["Affected Module Analysis"]

    C["Module Recompilation"]

    D["Module Simulation"]

    E["Related Module Test"]

    F["Integration Simulation"]

    G["FPGA Retest"]

    H{"All Tests PASS?"}

    I["GitHub Update"]

    J["Debug"]

    A --> B --> C --> D --> E --> F --> G --> H

    H -->|YES| I

    H -->|NO| J --> A
```

### 28.3. 수정 영향도 검토

| Modified Module | Related Verification |
|---|---|
| FACT_ALU | REG, FSM, TOP |
| FACT_REG | ALU, FSM, SEG, LCD, STATUS |
| FACT_FSM | REG, MOTOR, PIEZO, LCD, TOP |
| FACT_CMD_CTRL | FSM, UART, INPUT, TOP |
| FACT_UART_RX | CMD, TOP |
| FACT_UART_TX | STATUS, TOP |
| FACT_STATUS_TX | UART_TX, TOP |
| FACT_INPUT_CTRL | CMD, FSM, TOP |
| FACT_TIMER | INPUT, SEG, MOTOR, PIEZO, LCD |
| FACT_SEG_CTRL | TOP Display |
| FACT_STEP_MOTOR | FSM, TOP Motor |
| FACT_PIEZO_CTRL | FSM, TOP Event |
| FACT_LCD_CTRL | FSM, REG, TOP Display |
| FACT_TOP | 전체 통합 검증 |

### 28.4. 필수 Regression Test

| ID | Test Item |
|---|---|
| TC-REGRESSION-001 | RESET |
| TC-REGRESSION-002 | 정상 START |
| TC-REGRESSION-003 | 정상 Product Count |
| TC-REGRESSION-004 | STOP |
| TC-REGRESSION-005 | Restart |
| TC-REGRESSION-006 | DONE |
| TC-REGRESSION-007 | ERROR |
| TC-REGRESSION-008 | UART Command |
| TC-REGRESSION-009 | Display Update |
| TC-REGRESSION-010 | Motor Safety Stop |

### 28.5. Regression Test 기준

- 수정 모듈의 기존 Test Case 재실행
- 관련 모듈의 영향도 검증
- 핵심 통합 시나리오 재실행
- 실제 보드 영향 기능 재검증
- 이전 PASS 기능의 FAIL 발생 여부 확인

</details>

---

<a name="vp-26"></a>

## 29. Error Management

<details>
<summary><b>Error Management 상세 보기</b></summary>

### 29.1. 오류 식별번호

```text
BUG-<MODULE>-<NUMBER>
```

예시:

```text
BUG-ALU-001
BUG-FSM-001
BUG-MOTOR-001
BUG-TOP-001
```

### 29.2. 오류 심각도

| Severity | Description |
|---|---|
| Critical | 안전 정지 실패 또는 핵심 시스템 사용 불가 |
| High | 필수 기능 동작 실패 |
| Medium | 일부 기능 오류 |
| Low | 표시, 문서 또는 경미한 오류 |

### 29.3. 오류 관리 상태

| Status | Description |
|---|---|
| OPEN | 오류 발견 |
| ANALYSIS | 원인 분석 |
| FIXING | 수정 진행 |
| RETEST | 재검증 |
| CLOSED | 해결 완료 |
| DEFERRED | 후속 버전 처리 |

### 29.4. 오류 처리 절차

```mermaid
flowchart TD

    A["Test FAIL"]

    B["Create Bug ID"]

    C["Root Cause Analysis"]

    D["Assign Owner"]

    E["RTL Modification"]

    F["Module Retest"]

    G["Regression Test"]

    H{"PASS?"}

    I["Close Bug"]

    J["GitHub Update"]

    A --> B --> C --> D --> E --> F --> G --> H

    H -->|NO| C

    H -->|YES| I --> J
```

### 29.5. 오류 기록 Template

| Item | Value |
|---|---|
| Bug ID | |
| Module | |
| Test Case ID | |
| Date | |
| Owner | |
| Severity | |
| Expected Result | |
| Actual Result | |
| Reproduction Steps | |
| Root Cause | |
| Modification | |
| Retest Result | |
| Commit ID | |
| Status | |

### 29.6. 오류 관리 원칙

Critical 및 High 오류가 남아 있는 상태에서는
최종 V1.0 완료로 판정하지 않는다.

Medium 및 Low 오류는 기능 영향과
일정을 고려하여 공동 검토한다.

필수 요구사항을 위반하는 오류는
심각도와 관계없이 해결해야 한다.

</details>

---

<a name="vp-27"></a>

## 30. Test Result Template

<details>
<summary><b>테스트 결과 보고서 Template 상세 보기</b></summary>

### 30.1. 파일 명명 규칙

```text
FACT_<MODULE>_Test_Result.md
```

예시:

```text
FACT_ALU_Test_Result.md
FACT_FSM_Test_Result.md
FACT_STEP_MOTOR_Test_Result.md
FACT_TOP_Test_Result.md
```

### 30.2. 테스트 결과 보고서 기본 정보

| Item | Value |
|---|---|
| Project | F.A.C.T. |
| Module | |
| RTL Version | |
| Developer | |
| Test Date | |
| FPGA Board | HBE-Combo III |
| FPGA Device | |
| Clock Frequency | |
| Clock Select SW | |
| Quartus Version | |
| ModelSim Version | |
| Git Commit ID | |

### 30.3. Compilation Result

| Item | Result |
|---|---|
| Compilation | PENDING |
| Error Count | TBD |
| Warning Count | TBD |
| Critical Warning | TBD |
| Logic Elements | TBD |
| Registers | TBD |
| Timing Result | PENDING |

### 30.4. Simulation Result

| Test Case ID | Expected | Actual | Status |
|---|---|---|---|
| TC-XXX-001 | | | PENDING |
| TC-XXX-002 | | | PENDING |
| TC-XXX-003 | | | PENDING |

### 30.5. FPGA Board Result

| Test Item | Expected | Actual | Status |
|---|---|---|---|
| FPGA Download | 성공 | | PENDING |
| RESET | 정상 | | PENDING |
| Input | 정상 | | PENDING |
| Output | 정상 | | PENDING |
| Repeated Operation | 정상 | | PENDING |

### 30.6. Simulation Evidence

```text
ModelSim Waveform:

<Insert Image or Relative Path>
```

### 30.7. FPGA Evidence

```text
FPGA Board Test:

<Insert Image or Relative Path>
```

### 30.8. Test Summary

| Item | Count |
|---|---:|
| Total Test Cases | TBD |
| PASS | TBD |
| FAIL | TBD |
| PENDING | TBD |
| BLOCKED | TBD |
| N/A | TBD |

### 30.9. PASS Rate

```text
Executed Test Cases = PASS + FAIL

PASS Rate (%) =
    PASS / Executed Test Cases × 100
```

실행된 테스트가 0개인 경우
PASS Rate는 N/A로 기록한다.

PASS Rate가 100%이더라도
필수 테스트가 PENDING 또는 BLOCKED이면
최종 검증 완료로 판정하지 않는다.

### 30.10. 발생 오류

| Bug ID | Description | Status |
|---|---|---|
| | | |

### 30.11. 최종 검증 결과

| Verification | Status |
|---|---|
| Code Review | PENDING |
| Quartus Compilation | PENDING |
| ModelSim Simulation | PENDING |
| FPGA Board Test | PENDING |
| Regression Test | PENDING |
| Final Result | PENDING |

### 30.12. 검증 승인

| Item | Value |
|---|---|
| Developer | |
| Reviewer | |
| Review Date | |
| Approval Status | PENDING |
| Remark | |

</details>

---

<a name="vp-28"></a>

## 31. GitHub 테스트 결과 관리

<details>
<summary><b>GitHub 테스트 결과 관리 상세 보기</b></summary>

### 31.1. 테스트 결과 폴더 구조 제안

```text
FACT/
│
├── rtl/
│   ├── core/
│   ├── communication/
│   ├── peripheral/
│   └── top/
│
├── simulation/
│   ├── core/
│   ├── communication/
│   ├── peripheral/
│   └── integration/
│
├── test_results/
│   │
│   ├── developer_a/
│   │   ├── FACT_ALU_Test_Result.md
│   │   ├── FACT_REG_Test_Result.md
│   │   ├── FACT_FSM_Test_Result.md
│   │   ├── FACT_CMD_CTRL_Test_Result.md
│   │   ├── FACT_UART_RX_Test_Result.md
│   │   ├── FACT_UART_TX_Test_Result.md
│   │   └── FACT_STATUS_TX_Test_Result.md
│   │
│   ├── developer_b/
│   │   ├── FACT_INPUT_CTRL_Test_Result.md
│   │   ├── FACT_TIMER_Test_Result.md
│   │   ├── FACT_SEG_CTRL_Test_Result.md
│   │   ├── FACT_STEP_MOTOR_Test_Result.md
│   │   ├── FACT_PIEZO_CTRL_Test_Result.md
│   │   ├── FACT_LCD_CTRL_Test_Result.md
│   │   └── FACT_LED_CTRL_Test_Result.md
│   │
│   └── integration/
│       ├── FACT_TOP_Test_Result.md
│       ├── FACT_Regression_Test_Result.md
│       └── FACT_Final_Test_Result.md
│
└── development_log/
    ├── developer_a/
    ├── developer_b/
    └── integration/
```

실제 폴더 구조는 FACT_10의
최종 승인된 구조를 적용한다.

### 31.2. GitHub 등록 대상

| Artifact | Required |
|---|---|
| RTL Source | Yes |
| Testbench | Yes |
| Test Result Markdown | Yes |
| ModelSim Script | Recommended |
| Simulation Transcript | Recommended |
| Waveform Image | Recommended |
| FPGA Test Image | Recommended |
| Development Log | Recommended |
| Integration Test Result | Yes |
| Final Test Result | Yes |

### 31.3. 개발자 A 등록 예시

```bash
git status

git add rtl/core/FACT_ALU.v

git add simulation/core/TB_FACT_ALU.v

git add test_results/developer_a/FACT_ALU_Test_Result.md

git diff --cached

git commit -m "feat: Implement and verify FACT ALU V1.0"

git pull --rebase origin main

git push origin main
```

### 31.4. 개발자 B 등록 예시

```bash
git status

git add rtl/peripheral/FACT_STEP_MOTOR.v

git add simulation/peripheral/TB_FACT_STEP_MOTOR.v

git add test_results/developer_b/FACT_STEP_MOTOR_Test_Result.md

git diff --cached

git commit -m "feat: Implement and verify FACT step motor V1.0"

git pull --rebase origin main

git push origin main
```

### 31.5. 검증 결과 관리 원칙

- 담당 개발자가 자신의 결과를 등록한다.
- 실제 검증 결과만 기록한다.
- 예상 결과와 실제 결과를 구분한다.
- RTL Version 및 Commit ID를 기록한다.
- 수정된 RTL은 재검증한다.
- 기존 검증 결과의 이력을 유지한다.
- 검증되지 않은 RTL은 완료로 표시하지 않는다.
- 공개가 허용되지 않은 자료는 등록하지 않는다.

테스트 결과에는 실제 검증한 RTL의
Commit ID를 기록한다.

RTL과 결과를 같은 Commit으로 처음 등록하는 경우
RTL의 파일 버전 또는 해시를 우선 기록하고,
필요하면 후속 문서 Commit에서
해당 RTL Commit ID를 추가한다.

</details>

---

<a name="vp-29"></a>

## 32. RTL 개발 완료 기준

<details>
<summary><b>Definition of Done 상세 보기</b></summary>

### 32.1. Module Completion Checklist

- [ ] FACT_09 인터페이스 준수
- [ ] FACT_10 설계 표준 준수
- [ ] RTL Source 작성 완료
- [ ] Testbench 작성 완료
- [ ] RTL Code Review 완료
- [ ] Quartus Compilation 성공
- [ ] Compilation Error 0
- [ ] 주요 Warning 검토 완료
- [ ] ModelSim Simulation 완료
- [ ] 필수 Test Case FAIL 0
- [ ] FPGA Download 성공
- [ ] 실제 보드 기능 검증 완료
- [ ] RESET 검증 완료
- [ ] 테스트 결과 작성 완료
- [ ] GitHub RTL 등록 완료
- [ ] GitHub Testbench 등록 완료
- [ ] GitHub Test Result 등록 완료
- [ ] 상대 개발자 검토 완료

단독 FPGA 검증이 어려운 내부 모듈은
테스트용 TOP 또는 통합 보드 검증으로 대체한다.

실제 보드 검증 전에는
최종 완료로 판정하지 않는다.

Testbench 자체는 FPGA 합성 및
Download 대상에서 제외한다.

### 32.2. Developer A 검증 현황

| ID | Module | Compile | Simulation | FPGA | GitHub | Final |
|---|---|---|---|---|---|---|
| A-01 | FACT_ALU | PENDING | PENDING | PENDING | PENDING | PENDING |
| A-02 | FACT_REG | PENDING | PENDING | PENDING | PENDING | PENDING |
| A-03 | FACT_FSM | PENDING | PENDING | PENDING | PENDING | PENDING |
| A-04 | FACT_CMD_CTRL | PENDING | PENDING | PENDING | PENDING | PENDING |
| A-05 | FACT_UART_RX | PENDING | PENDING | PENDING | PENDING | PENDING |
| A-06 | FACT_UART_TX | PENDING | PENDING | PENDING | PENDING | PENDING |
| A-07 | FACT_STATUS_TX | PENDING | PENDING | PENDING | PENDING | PENDING |
| A-08 | FACT_TOP | PENDING | PENDING | PENDING | PENDING | PENDING |

### 32.3. Developer B 검증 현황

| ID | Module | Compile | Simulation | FPGA | GitHub | Final |
|---|---|---|---|---|---|---|
| B-01 | FACT_INPUT_CTRL | PENDING | PENDING | PENDING | PENDING | PENDING |
| B-02 | FACT_TIMER | PENDING | PENDING | PENDING | PENDING | PENDING |
| B-03 | FACT_SEG_CTRL | PENDING | PENDING | PENDING | PENDING | PENDING |
| B-04 | FACT_STEP_MOTOR | PENDING | PENDING | PENDING | PENDING | PENDING |
| B-05 | FACT_PIEZO_CTRL | PENDING | PENDING | PENDING | PENDING | PENDING |
| B-06 | FACT_LCD_CTRL | PENDING | PENDING | PENDING | PENDING | PENDING |
| B-07 | FACT_LED_CTRL | OPTIONAL | OPTIONAL | OPTIONAL | OPTIONAL | OPTIONAL |
| B-08 | TB_FACT_TOP | PENDING | PENDING | N/A | PENDING | PENDING |

TB_FACT_TOP의 Compile은
ModelSim Testbench Compile을 의미한다.

### 32.4. System Completion Checklist

- [ ] 모든 필수 RTL 모듈 검증 완료
- [ ] FACT_TOP Compilation 완료
- [ ] TB_FACT_TOP Simulation 완료
- [ ] 통합 Timing 검증 완료
- [ ] 통합 FPGA Download 성공
- [ ] 정상 생산 시나리오 PASS
- [ ] STOP 및 재시작 시나리오 PASS
- [ ] ERROR 시나리오 PASS
- [ ] UART 시나리오 PASS
- [ ] 최대 생산 수량 검증 PASS
- [ ] Regression Test PASS
- [ ] Critical Error 0
- [ ] High Error 0
- [ ] 필수 요구사항 미충족 0
- [ ] GitHub 최종 소스 등록
- [ ] 최종 테스트 결과 등록
- [ ] 개발자 A/B 공동 승인

</details>

---

<a name="vp-30"></a>

## 33. 최종 시연 검증

<details>
<summary><b>Final Acceptance Test 상세 보기</b></summary>

### 33.1. 최종 시연 목적

F.A.C.T. V1.0의 주요 기능이
하나의 FPGA 시스템에서 정상적으로
연동되는 것을 확인한다.

### 33.2. 최종 시연 구성

```mermaid
flowchart LR

    USER["User"]

    PC["PC Serial Terminal"]

    FPGA["F.A.C.T. FPGA System"]

    MOTOR["Step Motor"]

    SEG["7-Segment"]

    LCD["LCD / VFD"]

    PIEZO["PIEZO"]

    USER --> FPGA

    PC <--> FPGA

    FPGA --> MOTOR

    FPGA --> SEG

    FPGA --> LCD

    FPGA --> PIEZO
```

### 33.3. Final Acceptance Test Case

| ID | Test Item | Priority |
|---|---|---|
| TC-FINAL-001 | FPGA Download | P0 |
| TC-FINAL-002 | Hardware RESET | P0 |
| TC-FINAL-003 | Target Count Setting | P0 |
| TC-FINAL-004 | Production START | P0 |
| TC-FINAL-005 | Step Motor Rotation | P0 |
| TC-FINAL-006 | Product Detection | P0 |
| TC-FINAL-007 | Production Count Update | P0 |
| TC-FINAL-008 | 7-Segment Display | P0 |
| TC-FINAL-009 | LCD Status Display | P0 |
| TC-FINAL-010 | Production STOP | P0 |
| TC-FINAL-011 | Production Restart | P0 |
| TC-FINAL-012 | Target Completion | P0 |
| TC-FINAL-013 | Completion Sound | P0 |
| TC-FINAL-014 | ERROR Detection | P0 |
| TC-FINAL-015 | Error Motor Stop | P0 |
| TC-FINAL-016 | Error Sound | P0 |
| TC-FINAL-017 | Error Recovery RESET | P0 |
| TC-FINAL-018 | UART START | P0 |
| TC-FINAL-019 | UART STOP | P0 |
| TC-FINAL-020 | UART RESET | P0 |
| TC-FINAL-021 | UART Status Request | P0 |
| TC-FINAL-022 | Reverse Motor Rotation | P1 |
| TC-FINAL-023 | Maximum Target Count | P1 |
| TC-FINAL-024 | Repeated Production | P1 |
| TC-FINAL-025 | Continuous Operation | P1 |
| TC-FINAL-026 | LED Status Display | P3 |

### 33.4. 최종 시연 시나리오

```text
STEP 01. FPGA Download

STEP 02. Hardware RESET

STEP 03. Target Count = 5

STEP 04. START

STEP 05. Step Motor Forward Rotation

STEP 06. Product Detection 2회

STEP 07. Current Count = 2 확인

STEP 08. STOP

STEP 09. Motor 정지 확인

STEP 10. Product 입력 시 Count 유지 확인

STEP 11. START

STEP 12. Motor 재시작 확인

STEP 13. Product Detection 3회

STEP 14. Current Count = 5 확인

STEP 15. DONE 상태 확인

STEP 16. Motor 자동 정지 확인

STEP 17. PIEZO 완료 알림 확인

STEP 18. RESET

STEP 19. 새로운 Target Count 설정

STEP 20. START

STEP 21. ERROR 입력

STEP 22. Motor 정지 확인

STEP 23. ERROR 알림 확인

STEP 24. START 차단 확인

STEP 25. RESET 복구 확인

STEP 26. 유효 Target Count 설정

STEP 27. UART START

STEP 28. UART Status Request

STEP 29. UART STOP

STEP 30. UART RESET
```

### 33.5. 반복 검증 제안

| Test Item | Proposed Criterion |
|---|---|
| 정상 생산 반복 | 10회 |
| STOP / Restart 반복 | 10회 |
| ERROR / RESET 반복 | 5회 |
| 최대 목표 수량 15 | 3회 |
| 연속 동작 | 10분 |

위 수치는 V1.0 일정에 맞춘
권장 검증 횟수 및 시간이다.

실제 모터의 허용 운전 조건을 확인하고
연속 동작 시험을 수행한다.

### 33.6. 최종 완료 판정

다음 조건을 모두 충족해야 한다.

- P0 Test Case 전체 PASS
- P1 Test Case 전체 PASS
- 필수 요구사항 충족
- Critical Error 0
- High Error 0
- 모터 안전 정지 정상
- 전체 시스템 통합 검증 정상
- 개발자 A/B 공동 승인

P3 선택 기능은 미구현 시
N/A로 기록할 수 있다.

</details>

---

## 34. 10일 개발 일정과 검증 계획

### 34.1. 개발 및 검증 일정

| Day | Developer A | Developer B | Verification Goal |
|---|---|---|---|
| DAY 1 | 설계 및 환경 점검 | 설계 및 환경 점검 | 공통 개발 기준 확정 |
| DAY 2 | ALU / REG | Step Motor | 초기 RTL 단독 검증 |
| DAY 3 | Core RTL / FSM 기초 | 7-Segment / PIEZO | 기능별 검증 |
| DAY 4 | UART TX | LCD | 통신 및 표시 검증 |
| DAY 5 | UART RX | INPUT / TIMER | 입력 및 타이밍 검증 |
| DAY 6 | FSM / CMD / STATUS | Peripheral Integration | 개별 영역 통합 |
| DAY 7 | FACT_TOP | TB_FACT_TOP | 전체 Simulation |
| DAY 8 | FPGA Integration | FPGA Integration | 실제 보드 통합 |
| DAY 9 | Debug / Regression | Debug / Regression | 오류 수정 및 재검증 |
| DAY 10 | Final Acceptance | Final Acceptance | 최종 시연 및 완료 |

위 일정은 검증 계획에 따른
업무 배치 제안이다.

실제 일정 및 업무 분장은
FACT_03 및 FACT_08의 승인 내용을 따른다.

### 34.2. 검증 일정 관리 원칙

- RTL 작성 당일 단위 검증을 시작한다.
- 검증을 프로젝트 마지막 날에 집중하지 않는다.
- 모듈 개발과 Testbench 작성을 병행한다.
- 개별 보드 검증을 우선 수행한다.
- DAY 7부터 전체 통합 검증을 진행한다.
- DAY 9는 오류 수정 및 Regression에 활용한다.
- DAY 10은 최종 시연 및 결과 정리에 활용한다.

---

## 35. 검증 현황 관리

### 35.1. 전체 검증 현황

| Verification Level | Developer A | Developer B | Integration |
|---|---|---|---|
| Environment | PENDING | PENDING | N/A |
| Code Review | PENDING | PENDING | PENDING |
| Compilation | PENDING | PENDING | PENDING |
| Simulation | PENDING | PENDING | PENDING |
| FPGA Test | PENDING | PENDING | PENDING |
| Regression | PENDING | PENDING | PENDING |
| GitHub Registration | PENDING | PENDING | PENDING |
| Final Approval | PENDING | PENDING | PENDING |

### 35.2. 검증 진행률

```text
Verification Progress (%) =

Completed Mandatory Test Cases
-------------------------------- × 100
Total Mandatory Test Cases
```

Completed는 실제 검증을 수행하여
PASS 또는 FAIL이 기록된 상태를 의미한다.

검증 진행률과 PASS Rate는
별도로 관리한다.

---

## 36. 미확정 사항 관리

| ID | Item | Owner | Status |
|---|---|---|---|
| VP-TBD-001 | FPGA Device 모델 | A/B | PENDING |
| VP-TBD-002 | 실제 시스템 Clock | A/B | PENDING |
| VP-TBD-003 | Clock Select SW | A/B | PENDING |
| VP-TBD-004 | 최종 Pin Assignment | A/B | PENDING |
| VP-TBD-005 | RESET 초기값 | A/B | PENDING |
| VP-TBD-006 | UART Baud Rate | A | PENDING |
| VP-TBD-007 | UART Command 정의 | A | PENDING |
| VP-TBD-008 | UART Status Format | A | PENDING |
| VP-TBD-009 | 동시 명령 우선순위 | A/B | PENDING |
| VP-TBD-010 | Debounce Time | B | PENDING |
| VP-TBD-011 | Motor Step Rate | B | PENDING |
| VP-TBD-012 | Motor Direction Policy | A/B | PENDING |
| VP-TBD-013 | Motor Safe Output | B | PENDING |
| VP-TBD-014 | PIEZO Sound Pattern | B | PENDING |
| VP-TBD-015 | LCD/VFD 표시 형식 | B | PENDING |
| VP-TBD-016 | 실제 RTL 폴더 구조 | A/B | PENDING |
| VP-TBD-017 | 최종 반복 검증 횟수 | A/B | PENDING |

미확정 사항은 RTL 개발 착수 전 또는
해당 기능 구현 전에 공동 검토하여 확정한다.

확정되지 않은 조건에 대한 검증은
PENDING 또는 BLOCKED로 관리한다.

---

## 37. 공동 개발 승인 체크리스트

### 37.1. 개발자 A

- [ ] 개발환경 확인
- [ ] FACT_08 업무 분장 확인
- [ ] FACT_09 인터페이스 확인
- [ ] FACT_10 설계 표준 확인
- [ ] FACT_11 검증 계획 확인
- [ ] 담당 RTL 목록 확인
- [ ] 담당 Test Case 확인
- [ ] Quartus 프로젝트 생성 준비
- [ ] ModelSim 검증 준비
- [ ] FPGA 테스트 준비
- [ ] GitHub 등록 절차 확인

### 37.2. 개발자 B

- [ ] 개발환경 확인
- [ ] FACT_08 업무 분장 확인
- [ ] FACT_09 인터페이스 확인
- [ ] FACT_10 설계 표준 확인
- [ ] FACT_11 검증 계획 확인
- [ ] 담당 RTL 목록 확인
- [ ] 담당 Test Case 확인
- [ ] Quartus 프로젝트 생성 준비
- [ ] ModelSim 검증 준비
- [ ] FPGA 테스트 준비
- [ ] GitHub 등록 절차 확인

### 37.3. 공통 승인

| Item | Developer A | Developer B |
|---|---|---|
| Environment Review | PENDING | PENDING |
| Work Assignment Review | PENDING | PENDING |
| Interface Review | PENDING | PENDING |
| Design Standard Review | PENDING | PENDING |
| Verification Plan Review | PENDING | PENDING |
| RTL Development Approval | PENDING | PENDING |
| Approval Date | TBD | TBD |

---

## 38. RTL 개발 착수 절차

```mermaid
flowchart TD

    A["FACT_07 Environment Checklist"]

    B["FACT_08 Work Assignment"]

    C["FACT_09 Interface Definition"]

    D["FACT_10 Design Standard"]

    E["FACT_11 Verification Plan"]

    F["Developer A/B Final Review"]

    G{"Development Approved?"}

    H["Resolve Pending Items"]

    I["Developer A Quartus Project"]

    J["Developer B Quartus Project"]

    K["Independent RTL Development"]

    L["Independent Verification"]

    M["GitHub Registration"]

    N["FACT_TOP Integration"]

    O["Final Verification"]

    A --> B --> C --> D --> E --> F --> G

    G -->|NO| H --> F

    G -->|YES| I

    G -->|YES| J

    I --> K

    J --> K

    K --> L --> M --> N --> O
```

---

## 39. 관련 문서

- [프로젝트 README](../README.md)
- [프로젝트 추진 방향](FACT_01_Project_Direction.md)
- [프로젝트 개발 계획서](FACT_02_Project_Plan.md)
- [개발 일정표](FACT_03_Development_WBS.md)
- [시스템 요구사항 정의서](FACT_04_System_Requirements.md)
- [시스템 테스트 시나리오](FACT_04_System_Test_Scenarios.md)
- [시스템 구성도](FACT_05_System_Architecture.md)
- [초안 발표 자료](../presentation/FACT_06_Initial_Presentation.pptx)
- [개발환경 최종 점검표](FACT_07_Development_Environment_Checklist.md)
- [RTL 업무 분장 정의서](FACT_08_RTL_Work_Assignment.md)
- [RTL 인터페이스 정의서](FACT_09_RTL_Interface_Definition.md)
- [RTL 설계 표준 정의서](FACT_10_RTL_Design_Standard.md)

---

## 40. 문서 변경 이력

| Version | Date | Description | Author |
|---|---|---|---|
| V1.0 | 2026.12.05 | RTL 검증 계획서 최초 작성 | FACT Team |

---

**F.A.C.T. Development Team**

FPGA-based Automation Control Technology

F.A.C.T. V1.0
