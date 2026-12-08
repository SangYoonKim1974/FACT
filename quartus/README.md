# F.A.C.T. - Quartus FPGA Hardware Verification

## 01. Overview (개요)

본 디렉토리는 F.A.C.T. 프로젝트의 Verilog HDL 기반 RTL 모듈을
실제 FPGA Board에서 검증하기 위한 Quartus 프로젝트 및
Hardware Test 환경을 관리한다.

ModelSim을 이용한 RTL Simulation 검증과 실제 FPGA Hardware 검증을
통해 각 모듈의 기능, 동작 안정성 및 시스템 통합 가능성을 확인한다.

### Document Information

| Item | Description |
|---|---|
| Project | F.A.C.T. |
| Directory | quartus/ |
| Document | README.md |
| Version | V1.0 |
| Date | 2026.12.08 |
| Developer | Developer A / Developer B |
| Status | ACTIVE |

---

## 02. Purpose (목적)

본 디렉토리의 주요 목적은 다음과 같다.

- RTL Module 단독 FPGA Hardware 검증
- FPGA Hardware Test Top 설계 및 관리
- Quartus Project 생성 및 관리
- FPGA Pin Assignment 설정 및 관리
- Clock 및 Timing Constraint 설정
- FPGA Synthesis 및 Compilation 검증
- FPGA Programming 및 실제 Board 동작 검증
- RTL Module 간 Interface 검증
- F.A.C.T. 시스템 통합 검증
- Hardware 검증 환경의 재현성 확보

---

## 03. Development Environment (개발 환경)

| Item | Specification |
|---|---|
| FPGA Board | HBE-Combo III |
| FPGA Design Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim ALTERA 10.1d |
| HDL Language | Verilog HDL-2001 |
| System Clock | 50 MHz |
| Clock Period | 20 ns |
| Reset Type | Active Low RESETN |
| Communication | UART |
| UART Baud Rate | 115200 bps |
| UART Format | 8N1 |
| Version Control | Git / GitHub |
| Development OS | Windows |
| Command Environment | Git Bash |

※ Clock, Reset 및 UART 설정은 각 모듈의 설계 사양에 따라
변경될 수 있다.

---

## 04. Directory Structure (디렉토리 구조)

Quartus Hardware 검증 환경은 RTL Module의 기능별 분류를
기준으로 구성한다.

### Target Directory Structure

```text
quartus/
│
├── README.md
│
├── core_test/
│   ├── FACT_ALU_TEST_TOP.v
│   ├── FACT_REG_TEST_TOP.v
│   └── Quartus Project Files
│
├── system_test/
│   ├── FACT_FSM_TEST_TOP.v
│   ├── FACT_CMD_CTRL_TEST_TOP.v
│   └── Quartus Project Files
│
├── communication_test/
│   ├── FACT_UART_RX_TEST_TOP.v
│   ├── FACT_UART_TX_TEST_TOP.v
│   ├── FACT_STATUS_TX_TEST_TOP.v
│   └── Quartus Project Files
│
├── peripheral_test/
│   ├── FACT_INPUT_CTRL_TEST_TOP.v
│   ├── FACT_TIMER_TEST_TOP.v
│   ├── FACT_SEG_CTRL_TEST_TOP.v
│   ├── FACT_STEP_MOTOR_TEST_TOP.v
│   ├── FACT_PIEZO_CTRL_TEST_TOP.v
│   ├── FACT_LCD_CTRL_TEST_TOP.v
│   ├── FACT_LED_CTRL_TEST_TOP.v
│   └── Quartus Project Files
│
└── integration_test/
    └── System Integration Project Files
```

※ 위 구조는 최종 개발 목표 구조이며, 실제 개발 진행 상황에
따라 디렉토리 및 파일이 순차적으로 추가될 수 있다.

---

## 05. Directory Description (디렉토리 설명)

| Directory | Description | Developer |
|---|---|---|
| core_test/ | Core RTL Module Hardware Verification | Developer A |
| system_test/ | System Control RTL Hardware Verification | Developer A |
| communication_test/ | UART Communication Hardware Verification | Developer A |
| peripheral_test/ | Peripheral Device Hardware Verification | Developer B |
| integration_test/ | F.A.C.T. System Integration Verification | Developer A / B |

### 05.1. Core Test

생산 수량 연산 및 데이터 저장 기능을 담당하는 Core RTL Module의
Hardware 검증 환경을 관리한다.

### 05.2. System Test

시스템 상태 제어 및 명령 처리 기능을 담당하는 System RTL Module의
Hardware 검증 환경을 관리한다.

### 05.3. Communication Test

UART 데이터 송수신 및 시스템 상태 전송 기능을 담당하는
Communication RTL Module의 Hardware 검증 환경을 관리한다.

### 05.4. Peripheral Test

FPGA Board의 외부 입력 장치 및 출력 장치를 제어하는
Peripheral RTL Module의 Hardware 검증 환경을 관리한다.

### 05.5. Integration Test

Developer A와 Developer B가 개발한 RTL Module을 통합하여
F.A.C.T. 전체 시스템의 Hardware 동작을 검증한다.

---

## 06. Hardware Verification Modules (검증 대상 모듈)

### 06.1. Developer A

| Module ID | RTL Module | Hardware Test Top |
|---|---|---|
| A-01 | FACT_ALU.v | FACT_ALU_TEST_TOP.v |
| A-02 | FACT_REG.v | FACT_REG_TEST_TOP.v |
| A-03 | FACT_FSM.v | FACT_FSM_TEST_TOP.v |
| A-04 | FACT_CMD_CTRL.v | FACT_CMD_CTRL_TEST_TOP.v |
| A-05 | FACT_UART_RX.v | FACT_UART_RX_TEST_TOP.v |
| A-06 | FACT_UART_TX.v | FACT_UART_TX_TEST_TOP.v |
| A-07 | FACT_STATUS_TX.v | FACT_STATUS_TX_TEST_TOP.v |
| A-08 | FACT_TOP.v | System Integration Project |

### 06.2. Developer B

| RTL Module | Hardware Test Top |
|---|---|
| FACT_INPUT_CTRL.v | FACT_INPUT_CTRL_TEST_TOP.v |
| FACT_TIMER.v | FACT_TIMER_TEST_TOP.v |
| FACT_SEG_CTRL.v | FACT_SEG_CTRL_TEST_TOP.v |
| FACT_STEP_MOTOR.v | FACT_STEP_MOTOR_TEST_TOP.v |
| FACT_PIEZO_CTRL.v | FACT_PIEZO_CTRL_TEST_TOP.v |
| FACT_LCD_CTRL.v | FACT_LCD_CTRL_TEST_TOP.v |
| FACT_LED_CTRL.v | FACT_LED_CTRL_TEST_TOP.v |

※ Hardware Test Top 파일명은 모듈별 개발 과정에서
확정 및 변경될 수 있다.

---

## 07. Quartus Project File Management (프로젝트 파일 관리)

### 07.1. File Description

| Extension | File Type | Description |
|---|---|---|
| .v | Verilog HDL | RTL 및 Hardware Test Top |
| .qpf | Quartus Project File | Quartus 프로젝트 정보 |
| .qsf | Quartus Settings File | FPGA Device 및 Pin Assignment 설정 |
| .sdc | Synopsys Design Constraints | Clock 및 Timing Constraint 설정 |
| .sof | SRAM Object File | FPGA Programming File |
| .pof | Programmer Object File | 비휘발성 Configuration Device Programming File |
| .rpt | Report File | Compilation 및 Timing 분석 결과 |
| .md | Markdown Document | 개발 및 검증 관련 문서 |

### 07.2. File Naming Convention

각 RTL Module의 Hardware 검증 파일은 다음 명명 규칙을 적용한다.

```text
RTL Module       : FACT_<MODULE>.v

Hardware Test Top: FACT_<MODULE>_TEST_TOP.v

Quartus Project  : FACT_<MODULE>_TEST.qpf

Quartus Settings : FACT_<MODULE>_TEST.qsf

Timing Constraint: FACT_<MODULE>_TEST.sdc

Programming File : FACT_<MODULE>_TEST.sof
```

### 07.3. File Naming Example

```text
FACT_UART_RX.v

FACT_UART_RX_TEST_TOP.v

FACT_UART_RX_TEST.qpf

FACT_UART_RX_TEST.qsf

FACT_UART_RX_TEST.sdc

FACT_UART_RX_TEST.sof
```

### 07.4. Top-Level Entity

Quartus Project의 Top-Level Entity는 Hardware Test Top의
Module Name과 동일하게 설정한다.

Example:

```text
Project Name     : FACT_UART_RX_TEST

Top-Level Entity : FACT_UART_RX_TEST_TOP
```

---

## 08. Hardware Test Top Design Policy (설계 정책)

Hardware Test Top은 실제 FPGA Board에서 RTL Module의
기능을 독립적으로 검증하기 위한 검증 전용 모듈이다.

### 08.1. Design Requirements

- Verilog HDL-2001 문법을 적용한다.
- Synthesizable RTL 구조를 적용한다.
- 실제 FPGA Board의 Clock을 사용한다.
- Reset 동작을 명확하게 정의한다.
- 외부 비동기 입력에 필요한 Synchronizer를 적용한다.
- Mechanical Button 입력에는 필요한 Debounce 기능을 적용한다.
- Button 입력에 대한 Edge Detection을 적용한다.
- LED 및 Peripheral Device를 이용하여 검증 결과를 확인한다.
- 짧은 Event Pulse는 필요에 따라 Register에 저장하여 표시한다.
- Hardware 검증 전용 회로와 실제 기능 RTL을 분리한다.
- 검증 목적 이외의 기능 변경을 DUT에 적용하지 않는다.
- Hardware Test Top을 최종 시스템 RTL과 구분하여 관리한다.

### 08.2. Hardware Verification Architecture

```text
+-----------------------------------------+
|           FPGA Hardware Board           |
|                                         |
|   Clock / Reset / Button / BUS Switch   |
|                    |                    |
|                    v                    |
|   +---------------------------------+   |
|   |        Hardware Test Top        |   |
|   |                                 |   |
|   | Input Synchronization           |   |
|   | Button Debounce                 |   |
|   | Test Data Generation            |   |
|   |                                 |   |
|   |   +-------------------------+   |   |
|   |   |   RTL Module (DUT)      |   |   |
|   |   +-------------------------+   |   |
|   |                                 |   |
|   | Verification Result Display     |   |
|   +---------------------------------+   |
|                    |                    |
|                    v                    |
|      LED / LCD / 7-SEG / Motor          |
+-----------------------------------------+
```

---

## 09. FPGA Hardware Interface (하드웨어 인터페이스)

HBE-Combo III Board의 입출력 장치를 활용하여
RTL Module의 Hardware 동작을 검증한다.

| Hardware Device | Verification Purpose |
|---|---|
| System Clock | FPGA 동기식 회로 동작 |
| Main RESET | Hardware 초기화 |
| BUS Switch | Test Data 및 Configuration 입력 |
| Push Button | Command 및 Event 입력 |
| LED | Data 및 System Status 표시 |
| 7-Segment | 생산 수량 및 숫자 데이터 표시 |
| Text LCD | 시스템 상태 및 문자열 표시 |
| Step Motor | Motor 제어 기능 검증 |
| Piezo | Alarm 및 Sound 출력 검증 |
| UART Interface | 외부 장치와의 Serial Communication 검증 |

각 Hardware Device의 실제 사용 여부는 RTL Module의
검증 목적에 따라 결정한다.

---

## 10. FPGA Pin Assignment Policy (핀 할당 정책)

FPGA Pin Assignment는 각 Quartus Project의
QSF 파일에서 관리한다.

### 10.1. Pin Assignment Requirements

- HBE-Combo III Board의 Pin Map을 기준으로 설정한다.
- FPGA Device의 실제 Pin 정보를 확인한다.
- 동일한 FPGA Pin의 중복 할당을 방지한다.
- Clock 및 Reset Pin을 정확하게 설정한다.
- Hardware Test Top의 Port Name과 Pin Assignment를 일치시킨다.
- I/O Standard 및 외부 장치의 전압 규격을 확인한다.
- Button, Switch 및 LED의 Active High / Active Low 특성을 확인한다.
- 사용하지 않는 이전 프로젝트의 Pin Assignment를 제거한다.
- 확인되지 않은 FPGA Pin은 임의로 할당하지 않는다.

### 10.2. Pin Assignment Example

```tcl
set_location_assignment PIN_N2 -to CLK

set_location_assignment PIN_C5 -to RESETN
```

위 설정은 기존 Developer A의 Hardware 검증 환경에서
사용한 Clock 및 Reset Pin 설정 예시이다.

실제 프로젝트 적용 전 Board 및 Device 정보를 확인한다.

---

## 11. Timing Constraint Policy (타이밍 제약 정책)

FPGA의 안정적인 동작을 위해 각 Quartus Project에
Timing Constraint를 적용한다.

### 11.1. System Clock

| Item | Value |
|---|---|
| Clock Name | CLK |
| Clock Frequency | 50 MHz |
| Clock Period | 20 ns |
| Duty Cycle | 50% (Nominal) |

### 11.2. SDC Example

```tcl
create_clock -name CLK -period 20.000 [get_ports {CLK}]
```

### 11.3. Timing Verification

- Clock Constraint 설정 확인
- Setup Timing 확인
- Hold Timing 확인
- Unconstrained Path 확인
- Clock Domain Crossing 구조 확인
- Reset Synchronization 구조 확인
- Timing Violation 발생 여부 확인

Timing Constraint는 각 RTL Module의 실제 Clock 구조와
외부 Interface 요구사항에 따라 추가하거나 변경한다.

---

## 12. Hardware Verification Process (하드웨어 검증 절차)

RTL Module의 Hardware 검증은 다음 절차를 기준으로 진행한다.

```text
01. RTL Module Design
          |
          v
02. RTL Source Code Review
          |
          v
03. TestBench Development
          |
          v
04. ModelSim Simulation
          |
          v
05. Simulation Result Review
          |
          v
06. Hardware Test Top Development
          |
          v
07. Quartus Project Creation
          |
          v
08. FPGA Device Configuration
          |
          v
09. Pin Assignment
          |
          v
10. Timing Constraint
          |
          v
11. Quartus Compilation
          |
          v
12. Compilation / Timing Result Review
          |
          v
13. FPGA Programming
          |
          v
14. Hardware Functional Verification
          |
          v
15. Hardware Result Analysis
          |
          v
16. Verification Report
          |
          v
17. GitHub Commit / Push
```

Hardware Test Top 및 Quartus Project의 사전 작성은
RTL Simulation 검증과 병행하여 진행할 수 있다.

단, 최종 Hardware 검증 완료 판정은 Simulation 및
실제 FPGA 검증 결과를 종합하여 결정한다.

---

## 13. Quartus Compilation (컴파일 검증)

Quartus Compilation을 통해 다음 항목을 확인한다.

| Verification Item | Acceptance Criteria |
|---|---|
| Analysis & Synthesis | Error 없음 |
| Fitter | 정상 완료 |
| Assembler | 정상 완료 |
| Timing Analyzer | 정상 완료 |
| Pin Assignment | 충돌 및 필수 Pin 누락 없음 |
| Resource Utilization | FPGA Device 허용 범위 이내 |
| Timing Violation | 적용된 필수 Timing 요구사항 충족 |
| Critical Warning | 원인 분석 및 조치 완료 |
| Programming File | 정상 생성 |

Warning이 발생한 경우 해당 Warning의 원인 및
Hardware 동작에 대한 영향도를 분석한다.

Compilation 성공만으로 RTL Module의 기능 검증이
완료된 것으로 판단하지 않는다.

---

## 14. FPGA Programming (FPGA 다운로드)

Quartus Programmer를 이용하여 FPGA에 Programming File을
다운로드한다.

### Programming Procedure

1. HBE-Combo III Board 전원을 확인한다.
2. FPGA Programming Cable을 연결한다.
3. Quartus Programmer를 실행한다.
4. Hardware Setup을 확인한다.
5. FPGA Device를 확인한다.
6. 대상 SOF 파일을 추가한다.
7. Program/Configure 항목을 선택한다.
8. Start 버튼을 실행한다.
9. Programming Progress 100%를 확인한다.
10. Hardware RESET을 인가한다.
11. Hardware Test Case를 수행한다.

Programming 성공 여부와 Hardware 기능 검증 성공 여부는
구분하여 관리한다.

---

## 15. Hardware Verification Criteria (검증 판정 기준)

### 15.1. PASS

- 예상 결과와 실제 FPGA 동작 결과가 일치한다.
- Hardware RESET이 정상적으로 동작한다.
- 입력 데이터 및 Command가 정상적으로 처리된다.
- 출력 데이터 및 상태 표시가 설계 사양과 일치한다.
- 필수 Hardware Test Case를 모두 통과한다.
- 미해결 기능 오류가 존재하지 않는다.

### 15.2. FAIL

- 예상 결과와 실제 FPGA 동작 결과가 일치하지 않는다.
- Reset 또는 Clock 관련 오류가 발생한다.
- 입력 Command가 정상적으로 처리되지 않는다.
- 출력 데이터 또는 상태 표시 오류가 발생한다.
- 필수 Test Case 중 하나 이상이 실패한다.

### 15.3. RETEST

- 일시적인 Hardware 동작 불일치가 발생한다.
- Button 또는 Switch 입력 상태의 재확인이 필요하다.
- Pin Assignment 및 Signal Polarity 확인이 필요하다.
- RTL 또는 Hardware Test Top 수정 이후 재검증이 필요하다.

재검증에서 PASS가 확인되더라도 최초 FAIL 결과 및
재검증 이력은 삭제하지 않고 함께 관리한다.

---

## 16. Verification Result Management (검증 결과 관리)

Hardware 및 Simulation 검증 결과는 quartus 디렉토리와
분리하여 test_results 디렉토리에서 관리한다.

```text
test_results/
│
├── developer_a/
│   ├── FACT_ALU/
│   ├── FACT_REG/
│   ├── FACT_FSM/
│   ├── FACT_CMD_CTRL/
│   ├── FACT_UART_RX/
│   ├── FACT_UART_TX/
│   └── FACT_STATUS_TX/
│
└── developer_b/
    ├── FACT_INPUT_CTRL/
    ├── FACT_TIMER/
    ├── FACT_SEG_CTRL/
    ├── FACT_STEP_MOTOR/
    ├── FACT_PIEZO_CTRL/
    ├── FACT_LCD_CTRL/
    └── FACT_LED_CTRL/
```

### 16.1. Module Verification Result Structure

Example:

```text
test_results/
└── developer_a/
    └── FACT_UART_RX/
        │
        ├── hardware/
        │   ├── README.md
        │   └── Hardware Verification Evidence
        │
        ├── simulation/
        │   ├── README.md
        │   └── Simulation Verification Evidence
        │
        └── FACT_UART_RX_Verification_Report.md
```

### 16.2. Verification Evidence

- ModelSim Transcript
- ModelSim Waveform
- Quartus Compilation Result
- Quartus Timing Analysis Result
- FPGA Pin Assignment
- FPGA Programming Result
- FPGA Board Test Image
- Hardware Test Case Result
- Error Analysis
- Retest Result
- Final Verification Report

---

## 17. GitHub File Management (GitHub 파일 관리)

### 17.1. Recommended Tracking Files

다음 파일은 프로젝트 재현 및 형상 관리를 위해
GitHub에 등록하는 것을 원칙으로 한다.

| File Type | Tracking Policy |
|---|---|
| Verilog HDL Source (.v) | Required |
| Quartus Project (.qpf) | Required |
| Quartus Settings (.qsf) | Required |
| Timing Constraints (.sdc) | Required |
| README.md | Required |
| Verification Report (.md) | Required |
| Verification Evidence (.png) | Recommended |
| Compilation Report (.rpt) | Optional |
| Programming File (.sof) | Optional |
| Programming File (.pof) | Optional |

### 17.2. Generated File Management

Quartus에서 자동 생성되는 임시 파일 및 Database는
GitHub 등록 대상에서 제외하는 것을 원칙으로 한다.

```text
db/
incremental_db/
output_files/
simulation/modelsim/
*.qws
*.bak
*.tmp
```

단, Programming File 또는 Compilation Report를
공식 검증 증빙으로 관리해야 하는 경우에는 별도로 보관한다.

### 17.3. Recommended .gitignore Configuration

```gitignore
# Quartus Generated Database

/quartus/**/db/
/quartus/**/incremental_db/
/quartus/**/output_files/

# Quartus Workspace

/quartus/**/*.qws

# Temporary Files

/quartus/**/*.bak
/quartus/**/*.tmp
```

기존 프로젝트 Root의 .gitignore 정책을 확인한 후
필요한 항목만 추가한다.

### 17.4. GitHub Synchronization

```bash
git status

git fetch origin

git add <target_file>

git diff --cached --stat

git commit -m "Update FPGA hardware verification project"

git pull --ff-only origin main

git push origin main

git status
```

Developer A와 Developer B는 자신의 개발 대상 파일을
중심으로 Commit을 수행한다.

다른 개발자의 작업 파일 및 자동 생성 파일이 의도하지 않게
등록되지 않도록 Commit 대상을 사전에 확인한다.

Git Pull 과정에서 충돌 또는 Branch Divergence가 발생한 경우
강제 Push를 수행하지 않고 원인을 확인한다.

---

## 18. Version Management (버전 관리)

### 18.1. Version Naming

| Version | Description |
|---|---|
| V1.0 | Initial Development |
| V1.1 | Minor Revision |
| V1.2 | Additional Minor Revision |
| V2.0 | Major Design Revision |

### 18.2. Development Status

| Status | Description |
|---|---|
| DRAFT | 초기 설계 및 개발 단계 |
| REVISION | 설계 수정 및 개선 단계 |
| SIMULATION PASS | ModelSim 검증 완료 |
| HARDWARE PASS | FPGA Hardware 검증 완료 |
| VERIFIED | 정의된 필수 검증 완료 |
| RELEASE | 승인된 배포 버전 |
| FAIL | 검증 실패 |
| RETEST | 재검증 필요 |

각 소스 코드의 Header에는 다음 정보를 기록한다.

- Project Name
- Module ID
- File Name
- Version
- Date
- Developer
- Development Tool
- HDL Language
- Development Status
- Function Description

---

## 19. Developer Responsibility (개발자 역할)

### 19.1. Developer A

- Core RTL Module Development
- System Control RTL Development
- UART Communication RTL Development
- Core Hardware Verification
- System Hardware Verification
- Communication Hardware Verification
- System Integration Development

### 19.2. Developer B

- Peripheral RTL Module Development
- Hardware Input Device Control
- Hardware Output Device Control
- Timer Module Development
- Peripheral Hardware Verification

### 19.3. Common Responsibility

- RTL Interface Review
- FPGA Pin Assignment Review
- Hardware Verification
- Error Analysis and Debugging
- Verification Result Management
- GitHub Configuration Management
- F.A.C.T. System Integration Verification

---

## 20. Development Principles (개발 원칙)

F.A.C.T. 프로젝트는 다음 개발 원칙을 적용한다.

1. 기능별 RTL Module 분리
2. Module 단위 독립 검증
3. RTL Simulation 기반 기능 검증
4. FPGA Hardware 기반 실제 동작 검증
5. 검증 결과의 객관적인 기록
6. 오류 발생 원인 분석 및 재검증
7. Developer A / B 간 Interface 일관성 유지
8. GitHub 기반 소스 코드 형상 관리
9. Hardware 검증 환경의 재현성 확보
10. 단계별 시스템 통합 검증

---

## 21. Revision History (개정 이력)

| Version | Date | Developer | Description |
|---|---|---|---|
| V1.0 | 2026.12.08 | Developer A | Initial Quartus FPGA Hardware Verification README |

---

**F.A.C.T. Project**

**RTL Design / Simulation / FPGA Hardware Verification / System Integration**
