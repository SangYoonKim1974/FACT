# F.A.C.T. - System RTL

> System RTL Design, Simulation and FPGA Verification

---

## 1. Overview

F.A.C.T. 프로젝트의 System RTL 개발 및 관리를 위한
디렉터리입니다.

System RTL은 시스템 전체의 동작 상태 관리,
명령 처리, 제어 신호 생성 및 모듈 간 동작 제어를
담당합니다.

Core RTL, Communication RTL 및 Peripheral RTL과
연동하여 시스템의 전체 동작을 제어합니다.

각 RTL 모듈은 독립적인 설계, 시뮬레이션 및
FPGA 하드웨어 검증이 가능하도록 구성합니다.

---

## 2. Development Environment

| Item | Description |
| :--- | :--- |
| Project | F.A.C.T. |
| Category | System RTL |
| Developer | Developer A |
| HDL | Verilog HDL |
| Simulation Tool | ModelSim |
| FPGA Tool | Intel Quartus Prime |
| Version Control | Git / GitHub |
| Branch | main |
| Document Version | V1.0 |

---

## 3. System RTL Module List

| No. | Module | File Name | Description | Requirement | Status |
| :---: | :--- | :--- | :--- | :---: | :--- |
| 01 | FACT_FSM | FACT_FSM.v | Finite State Machine | Required | Planned |
| 02 | FACT_CMD_CTRL | FACT_CMD_CTRL.v | Command Controller | Required | Pending |

### 3.1. RTL File Quantity

| Category | Required RTL | Optional RTL | Total |
| :--- | :---: | :---: | :---: |
| SYSTEM | 2 | 0 | 2 |

---

## 4. Directory Structure

System RTL 개발 완료 후의 목표 디렉터리 구조입니다.

```text
FACT/
|
+-- rtl/
|   +-- system/
|       +-- README.md
|       +-- FACT_FSM.v
|       +-- FACT_CMD_CTRL.v
|
+-- simulation/
|   +-- system/
|       +-- TB_FACT_FSM.v
|       +-- TB_FACT_CMD_CTRL.v
|       +-- run_FACT_FSM.do
|       +-- run_FACT_CMD_CTRL.do
|
+-- quartus/
    +-- system_test/
        +-- FACT_FSM_TEST_TOP.v
        +-- FACT_CMD_CTRL_TEST_TOP.v
```

---

## 5. Module Description

### 5.1. FACT_FSM

Finite State Machine 모듈입니다.

F.A.C.T. 시스템의 전체 동작 상태 및
상태 전이를 관리하는 System RTL 모듈입니다.

#### Main Functions

- System State Management
- State Transition Control
- System Initialization Control
- Operation Sequence Control
- System Control Signal Generation
- Reset State Management
- System Status Management

#### Development Files

| Category | File Name |
| :--- | :--- |
| RTL | FACT_FSM.v |
| Testbench | TB_FACT_FSM.v |
| Simulation Script | run_FACT_FSM.do |
| FPGA Test Top | FACT_FSM_TEST_TOP.v |

#### Development Status

- [ ] Requirement Analysis
- [ ] RTL Specification
- [ ] Interface Definition
- [ ] FSM State Definition
- [ ] State Transition Table
- [ ] State Transition Diagram
- [ ] RTL Design
- [ ] Testbench Design
- [ ] Simulation Script
- [ ] Simulation Verification
- [ ] FPGA Test Top Design
- [ ] Quartus Compilation
- [ ] FPGA Hardware Verification
- [ ] Verification Result Review
- [ ] GitHub Release

### 5.2. FACT_CMD_CTRL

Command Controller 모듈입니다.

시스템에 입력되는 명령을 처리하고
해당 명령에 필요한 제어 신호를 생성하는
System RTL 모듈입니다.

#### Main Functions

- Command Reception
- Command Decoding
- Command Validation
- Command Execution Control
- Control Signal Generation
- Command Status Management
- Interface Control with FACT_FSM

#### Development Files

| Category | File Name |
| :--- | :--- |
| RTL | FACT_CMD_CTRL.v |
| Testbench | TB_FACT_CMD_CTRL.v |
| Simulation Script | run_FACT_CMD_CTRL.do |
| FPGA Test Top | FACT_CMD_CTRL_TEST_TOP.v |

#### Development Status

- [ ] Requirement Analysis
- [ ] RTL Specification
- [ ] Interface Definition
- [ ] Command Definition
- [ ] Command Processing Logic
- [ ] RTL Design
- [ ] Testbench Design
- [ ] Simulation Script
- [ ] Simulation Verification
- [ ] FPGA Test Top Design
- [ ] Quartus Compilation
- [ ] FPGA Hardware Verification
- [ ] Verification Result Review
- [ ] GitHub Release

---

## 6. System RTL Architecture

### 6.1. Functional Architecture

System RTL과 각 RTL 영역 간의 개념적인
기능 연동 구조입니다.

```text
             Communication RTL
                     |
                     V
              FACT_CMD_CTRL
                     |
                     V
                 FACT_FSM
                     |
          +----------+----------+
          |                     |
          V                     V
       Core RTL           Peripheral RTL
          |                     |
          +----------+----------+
                     |
                     V
              System Status
```

위 구조는 기능 연동을 설명하기 위한 개념도입니다.

실제 모듈 간 연결 신호, 데이터 방향 및 제어 방식은
상세 RTL 설계 사양과 Interface 정의에 따라 결정합니다.

### 6.2. Related RTL Categories

| Category | Description |
| :--- | :--- |
| CORE | Arithmetic Logic and Register Control |
| SYSTEM | System State and Command Control |
| COMMUNICATION | UART and Status Communication |
| PERIPHERAL | External Device and Peripheral Control |
| TOP | System RTL Integration |

### 6.3. System RTL Responsibilities

| Module | Responsibility |
| :--- | :--- |
| FACT_FSM | System State and Operation Sequence |
| FACT_CMD_CTRL | Command Processing and Control |

---

## 7. RTL Development Flow

```text
Requirement Analysis
        |
RTL Specification
        |
Interface Definition
        |
Functional Design
        |
RTL Coding
        |
Testbench Coding
        |
ModelSim Simulation
        |
FPGA Test Top Design
        |
Quartus Compilation
        |
FPGA Hardware Verification
        |
Verification Result Review
        |
GitHub Source Management
```

---

## 8. Simulation

System RTL의 기능 검증은 ModelSim을 사용합니다.

### 8.1. Simulation Directory

```text
simulation/system/
```

### 8.2. FACT_FSM Simulation

Simulation Script 작성 완료 후
FACT 프로젝트 최상위 경로에서
ModelSim Transcript를 통해 실행합니다.

```tcl
cd simulation/system
do run_FACT_FSM.do
```

### 8.3. FACT_CMD_CTRL Simulation

Simulation Script 작성 완료 후
FACT 프로젝트 최상위 경로에서
ModelSim Transcript를 통해 실행합니다.

```tcl
cd simulation/system
do run_FACT_CMD_CTRL.do
```

### 8.4. FACT_FSM Verification Items

| Test ID | Verification Item |
| :--- | :--- |
| FSM-TC-001 | RTL Compilation |
| FSM-TC-002 | Reset Operation |
| FSM-TC-003 | Initial State Verification |
| FSM-TC-004 | Normal State Transition |
| FSM-TC-005 | State Hold Operation |
| FSM-TC-006 | State Transition Condition |
| FSM-TC-007 | Control Signal Verification |
| FSM-TC-008 | Invalid State Recovery |
| FSM-TC-009 | Continuous Operation |
| FSM-TC-010 | PASS / FAIL Result |

### 8.5. FACT_CMD_CTRL Verification Items

| Test ID | Verification Item |
| :--- | :--- |
| CMD-TC-001 | RTL Compilation |
| CMD-TC-002 | Reset Operation |
| CMD-TC-003 | Valid Command Processing |
| CMD-TC-004 | Invalid Command Processing |
| CMD-TC-005 | Command Decoding |
| CMD-TC-006 | Control Signal Verification |
| CMD-TC-007 | Command Timing Verification |
| CMD-TC-008 | Continuous Command Processing |
| CMD-TC-009 | FSM Interface Verification |
| CMD-TC-010 | PASS / FAIL Result |

상세 Test Case 및 Expected Result는
각 RTL 모듈의 상세 설계 완료 후 정의합니다.

---

## 9. FPGA Hardware Verification

System RTL의 실제 하드웨어 검증은
Intel Quartus Prime 및 FPGA Board를 사용합니다.

### 9.1. FPGA Test Directory

```text
quartus/system_test/
```

### 9.2. FPGA Test Top List

| No. | Module | FPGA Test Top | Status |
| :---: | :--- | :--- | :--- |
| 01 | FACT_FSM | FACT_FSM_TEST_TOP.v | Planned |
| 02 | FACT_CMD_CTRL | FACT_CMD_CTRL_TEST_TOP.v | Pending |

### 9.3. Hardware Verification Flow

```text
RTL Source
    |
FPGA Test Top
    |
Quartus Project
    |
Pin Assignment
    |
Compilation
    |
Timing Analysis
    |
FPGA Programming
    |
Hardware Verification
    |
PASS / FAIL
```

### 9.4. Hardware Verification Items

| No. | Verification Item |
| :---: | :--- |
| 01 | Clock Operation |
| 02 | Reset Operation |
| 03 | Input Signal Operation |
| 04 | Output Signal Operation |
| 05 | State Transition Operation |
| 06 | Command Processing Operation |
| 07 | Control Signal Operation |
| 08 | Continuous Operation |
| 09 | Expected Result Comparison |
| 10 | PASS / FAIL Result |

FPGA Board의 실제 Pin Assignment 및
LED, Switch, Push Button 활용 방법은
FPGA Test Top 설계 단계에서 정의합니다.

---

## 10. RTL Coding Guidelines

### 10.1. File Naming Rules

| Category | Naming Rule |
| :--- | :--- |
| RTL | FACT_[MODULE].v |
| Testbench | TB_FACT_[MODULE].v |
| Simulation Script | run_FACT_[MODULE].do |
| FPGA Test Top | FACT_[MODULE]_TEST_TOP.v |
| Documentation | README.md |

### 10.2. Common Design Rules

- Use Verilog HDL.
- Use meaningful signal names.
- Use parameterized design where applicable.
- Separate combinational and sequential logic.
- Avoid unintended latch generation.
- Avoid multiple drivers.
- Use blocking assignments for combinational logic.
- Use non-blocking assignments for sequential logic.
- Define reset behavior clearly.
- Define module interfaces clearly.
- Maintain source code comments.
- Maintain independent module verification.

### 10.3. FSM Design Rules

- Define all FSM states clearly.
- Define initial and reset states.
- Define state transition conditions.
- Separate state register and next-state logic.
- Define default state transition behavior.
- Define invalid state recovery behavior.
- Avoid unintended latch generation.
- Define output signal timing clearly.
- Verify all reachable states.
- Verify all defined state transitions.

### 10.4. Command Controller Design Rules

- Define command format clearly.
- Define valid and invalid commands.
- Define command processing conditions.
- Define command execution timing.
- Define control signal generation conditions.
- Define command completion behavior.
- Define invalid command handling.
- Define interface with FACT_FSM.

---

## 11. Git Repository Management

System RTL 원본 소스, Testbench,
Simulation Script 및 개발 문서는
GitHub를 통해 관리합니다.

ModelSim 및 Quartus 자동 생성 파일은
프로젝트 최상위의 .gitignore 설정을 따릅니다.

### 11.1. Git Tracking Policy

| File / Directory | Git Tracking |
| :--- | :---: |
| RTL Source (*.v) | Yes |
| Testbench (*.v) | Yes |
| Simulation Script (*.do) | Yes |
| Quartus Project (*.qpf) | Yes |
| Quartus Settings (*.qsf) | Yes |
| Timing Constraint (*.sdc) | Yes |
| Documentation (*.md) | Yes |
| modelsim.ini | Review Required |
| work/ | No |
| work_*/ | No |
| *.wlf | No |
| *.vstf | No |
| transcript | No |
| db/ | No |
| incremental_db/ | No |
| output_files/ | No |

검증 결과는 test_results 디렉터리에 관리합니다.

개발 이력은 development_log 디렉터리에 관리합니다.

### 11.2. Commit Message Examples

```text
Add System RTL README V1.0
Add FACT_FSM RTL V1.0
Add FACT_FSM Testbench V1.0
Add FACT_FSM simulation script
Add FACT_FSM FPGA Test Top V1.0
Add FACT_CMD_CTRL RTL V1.0
Add FACT_CMD_CTRL Testbench V1.0
Add FACT_CMD_CTRL simulation script
Add FACT_CMD_CTRL FPGA Test Top V1.0
Update System RTL verification results
Update System RTL README
```

---

## 12. RTL Development Roadmap

### 12.1. Developer A Roadmap

| No. | Category | Module | Status |
| :---: | :--- | :--- | :--- |
| 01 | CORE | FACT_ALU | Completed |
| 02 | CORE | FACT_REG | Completed |
| 03 | SYSTEM | FACT_FSM | Planned |
| 04 | SYSTEM | FACT_CMD_CTRL | Pending |
| 05 | COMMUNICATION | FACT_UART_TX | Pending |
| 06 | COMMUNICATION | FACT_UART_RX | Pending |
| 07 | COMMUNICATION | FACT_STATUS_TX | Pending |
| 08 | TOP | FACT_TOP | Joint Development |

### 12.2. System RTL Development Sequence

```text
CORE RTL
    |
    +-- FACT_ALU [Completed]
    +-- FACT_REG [Completed]
    |
    V
SYSTEM RTL
    |
    +-- README.md
    |
    +-- FACT_FSM
    |   +-- RTL Design
    |   +-- Simulation
    |   +-- FPGA Verification
    |
    +-- FACT_CMD_CTRL
    |   +-- RTL Design
    |   +-- Simulation
    |   +-- FPGA Verification
    |
    +-- System RTL Integration
    |
    V
COMMUNICATION RTL
```

### 12.3. Development Progress

| Module | RTL Design | Simulation | FPGA Verification |
| :--- | :---: | :---: | :---: |
| FACT_FSM | Pending | Pending | Pending |
| FACT_CMD_CTRL | Pending | Pending | Pending |

| Category | Total | Completed | Progress |
| :--- | :---: | :---: | :---: |
| SYSTEM RTL | 2 | 0 | 0% |

---

## 13. Definition of Done

System RTL 모듈의 최종 개발 완료 기준입니다.

- [ ] Requirement Analysis Completed
- [ ] RTL Specification Completed
- [ ] RTL Interface Defined
- [ ] Functional Design Completed
- [ ] RTL Coding Completed
- [ ] Testbench Completed
- [ ] Simulation Script Completed
- [ ] RTL Simulation PASS
- [ ] FPGA Test Top Completed
- [ ] Quartus Compilation PASS
- [ ] Timing Requirements Met
- [ ] FPGA Hardware Verification PASS
- [ ] Verification Result Documented
- [ ] Development Log Updated
- [ ] GitHub Source Updated
- [ ] README.md Updated
- [ ] Release Version Confirmed

---

## 14. Related Directories

| Directory | Description |
| :--- | :--- |
| [RTL](../) | RTL Development |
| [Core](../core/) | Core RTL |
| [System](./) | System RTL |
| [Communication](../communication/) | Communication RTL |
| [Peripheral](../peripheral/) | Peripheral RTL |
| [Top](../top/) | Top Level RTL |
| [Simulation](../../simulation/) | RTL Simulation |
| [Quartus](../../quartus/) | FPGA Verification |
| [Documents](../../docs/) | Project Documents |
| [Development Log](../../development_log/) | Development History |
| [Test Results](../../test_results/) | Verification Results |
| [Git Ignore](../../.gitignore) | Git Tracking Policy |

---

## 15. Revision History

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| V1.0 | 2026-12-07 | Developer A | Initial System RTL README |

---

**F.A.C.T. Project - System RTL Development**
