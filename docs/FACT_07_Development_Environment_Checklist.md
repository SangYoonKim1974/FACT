# F.A.C.T. V1.0 개발환경 최종 점검표

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

---

## 1. 문서 정보

| 항목 | 내용 |
|---|---|
| 프로젝트명 | F.A.C.T. |
| 프로젝트 버전 | V1.0 |
| 문서명 | Development Environment Checklist |
| 파일명 | FACT_07_Development_Environment_Checklist.md |
| 문서 버전 | V1.1 |
| 개발 단계 | DAY 1 — STEP 6 |
| 최초 작성일 | 2026.12.05 |
| 최종 수정일 | 2026.12.05 |
| 점검 예정일 | 2026.12.07 |
| 개발 인원 | 2명 |
| 개발 기간 | 10일 |
| FPGA 보드 | HBE-Combo III 2대 |
| 개발 방식 | 독립 RTL 개발 및 병렬 테스트 |
| 문서 상태 | 개발환경 점검 예정 |
| 문서 관리 | GitHub Markdown |
| Git Branch | main |

---

## 2. 문서 작성 목적

본 문서는 F.A.C.T. V1.0 프로젝트의 RTL 개발에 앞서
개발자 A와 개발자 B의 개발환경 및 테스트 환경을
최종적으로 확인하기 위해 작성한다.

두 개발자는 각각 HBE-Combo III FPGA 보드 1대를
사용하여 독립적으로 RTL 개발, 시뮬레이션,
Compilation 및 실제 하드웨어 테스트를 진행한다.

개별 개발 및 테스트가 완료된 RTL 소스 코드와
검증 결과는 GitHub에 등록하여 공유한다.

최종적으로 검증된 개별 RTL 모듈을 통합하여
F.A.C.T. V1.0 시스템을 완성한다.

### 2.1. 주요 목적

- 개발자별 독립 개발환경 구축
- FPGA 보드 2대 기반 병렬 개발
- Quartus 기반 Verilog HDL 개발
- ModelSim 기반 RTL 기능 검증
- 개별 FPGA 보드 테스트
- 검증된 RTL 소스 코드 공유
- 테스트 결과 및 변경 이력 관리
- 공통 RTL 인터페이스 정의
- 시스템 통합 오류 최소화
- 10일 이내 F.A.C.T. V1.0 완성

### 2.2. 개발 기본 원칙

1. 각 개발자는 독립적인 개발환경을 사용한다.
2. 각 개발자는 담당 RTL 모듈을 개발한다.
3. 각 개발자는 개별 Testbench를 작성한다.
4. 각 개발자는 담당 FPGA 보드에서 테스트한다.
5. 검증된 소스 코드와 테스트 결과를 GitHub에 등록한다.
6. 공통 인터페이스 변경 사항은 즉시 공유한다.
7. 전체 시스템 통합은 공동으로 진행한다.
8. GitHub Markdown을 프로젝트 기준 문서로 사용한다.
9. Office 문서는 필요한 경우에만 작성한다.
10. AI 기능은 F.A.C.T. V1.0 완성 이후 확장한다.

---

## 3. 전체 개발환경 구성도

### 3.1. Level 0 — 전체 개발환경

```mermaid
flowchart TD
    REQ["F.A.C.T. 시스템 요구사항"]
    STD["공통 RTL 설계 기준 및 인터페이스"]

    REQ --> STD

    STD --> A["개발자 A"]
    STD --> B["개발자 B"]

    subgraph DEV_A["개발자 A 독립 개발환경"]
        A --> A1["Quartus RTL 개발"]
        A1 --> A2["ModelSim 검증"]
        A2 --> A3["Quartus Compilation"]
        A3 --> A4["HBE-Combo III 1호기"]
        A4 --> A5{"개별 테스트"}
        A5 -->|FAIL| A1
    end

    subgraph DEV_B["개발자 B 독립 개발환경"]
        B --> B1["Quartus RTL 개발"]
        B1 --> B2["ModelSim 검증"]
        B2 --> B3["Quartus Compilation"]
        B3 --> B4["HBE-Combo III 2호기"]
        B4 --> B5{"개별 테스트"}
        B5 -->|FAIL| B1
    end

    A5 -->|PASS| G["GitHub 소스 및 테스트 결과 등록"]
    B5 -->|PASS| G

    G --> TOP["FACT_TOP RTL 통합"]
    TOP --> SIM["ModelSim 통합 검증"]
    SIM --> QUA["Quartus 통합 Compilation"]
    QUA --> HW["FPGA 통합 테스트"]
    HW --> CHECK{"최종 검증"}

    CHECK -->|PASS| END["F.A.C.T. V1.0 완성"]
    CHECK -->|FAIL| FIX["담당 모듈 분석 및 수정"]
    FIX --> TOP
```

### 3.2. Level 1 — 상세 점검 항목

| No. | 점검 항목 | 상세 내용 |
|---:|---|---|
| 01 | 개발자별 개발환경 | [상세 점검](#check-01) |
| 02 | FPGA 보드 운영 | [상세 점검](#check-02) |
| 03 | Quartus 개발환경 | [상세 점검](#check-03) |
| 04 | ModelSim 환경 | [상세 점검](#check-04) |
| 05 | Clock 및 RESET | [상세 점검](#check-05) |
| 06 | Pin Assignment | [상세 점검](#check-06) |
| 07 | 주변장치 동작 | [상세 점검](#check-07) |
| 08 | RS-232 통신환경 | [상세 점검](#check-08) |
| 09 | 기존 RTL 재사용 | [상세 점검](#check-09) |
| 10 | GitHub 운영환경 | [상세 점검](#check-10) |
| 11 | 프로젝트 폴더 구성 | [상세 점검](#check-11) |
| 12 | 공통 RTL 개발 기준 | [상세 점검](#check-12) |
| 13 | Cadence Virtuoso | [상세 점검](#check-13) |
| 14 | 시스템 통합 환경 | [상세 점검](#check-14) |
| 15 | 최종 점검 결과 | [상세 점검](#check-15) |

---

<a name="check-01"></a>

## 4. 개발자별 개발환경

<details>
<summary><b>개발자별 개발환경 상세 점검</b></summary>

### 4.1. 개발환경 구성

| 항목 | 개발자 A | 개발자 B |
|---|---|---|
| 개발자 이름 | TBD | TBD |
| GitHub 계정 | TBD | TBD |
| 담당 영역 | System Core & Communication | Peripheral & I/O Control |
| 개발 PC | 개별 PC | 개별 PC |
| 운영체제 | TBD | TBD |
| FPGA 보드 | HBE-Combo III 1호기 | HBE-Combo III 2호기 |
| FPGA Device | TBD | TBD |
| RTL 개발 도구 | Quartus II | Quartus II |
| Quartus 기준 버전 | 13.0.1 SP1 | 13.0.1 SP1 |
| Quartus Edition | Web Edition | Web Edition |
| RTL 설계 언어 | Verilog HDL | Verilog HDL |
| 시뮬레이션 도구 | ModelSim | ModelSim |
| ModelSim Version | TBD | TBD |
| 다운로드 장치 | USB-Blaster | USB-Blaster |
| 개발 방식 | 독립 개발 | 독립 개발 |
| 테스트 방식 | 독립 테스트 | 독립 테스트 |
| 소스 공유 | GitHub | GitHub |

### 4.2. 개발자 A 체크리스트

- [ ] DEV-A-001 개발 PC 확인
- [ ] DEV-A-002 운영체제 확인
- [ ] DEV-A-003 Quartus 설치 및 실행 확인
- [ ] DEV-A-004 ModelSim 설치 및 실행 확인
- [ ] DEV-A-005 FPGA 보드 연결 확인
- [ ] DEV-A-006 USB-Blaster 인식 확인
- [ ] DEV-A-007 로컬 개발 경로 확인
- [ ] DEV-A-008 GitHub Repository 연결 확인

### 4.3. 개발자 B 체크리스트

- [ ] DEV-B-001 개발 PC 확인
- [ ] DEV-B-002 운영체제 확인
- [ ] DEV-B-003 Quartus 설치 및 실행 확인
- [ ] DEV-B-004 ModelSim 설치 및 실행 확인
- [ ] DEV-B-005 FPGA 보드 연결 확인
- [ ] DEV-B-006 USB-Blaster 인식 확인
- [ ] DEV-B-007 로컬 개발 경로 확인
- [ ] DEV-B-008 GitHub Repository 연결 확인

### 4.4. 공통 개발환경 확인

- [ ] DEV-C-001 Quartus Version 비교
- [ ] DEV-C-002 ModelSim Version 비교
- [ ] DEV-C-003 FPGA Device 비교
- [ ] DEV-C-004 Board Revision 비교
- [ ] DEV-C-005 Clock 설정 비교
- [ ] DEV-C-006 개발환경 차이 및 대응 방안 확인

</details>

---

<a name="check-02"></a>

## 5. FPGA 보드 운영환경

<details>
<summary><b>HBE-Combo III 2대 운영 상세 점검</b></summary>

### 5.1. FPGA 보드 운영 기준

| 항목 | 내용 |
|---|---|
| FPGA Board | HBE-Combo III |
| 보드 수량 | 2대 |
| 개발자 A | 1호기 사용 |
| 개발자 B | 2호기 사용 |
| RTL 개발 | 독립 진행 |
| FPGA 다운로드 | 독립 진행 |
| 하드웨어 테스트 | 독립 진행 |
| 최종 통합 테스트 | 공동 진행 |

### 5.2. FPGA 보드 운영 구성도

```mermaid
flowchart LR
    subgraph A["개발자 A"]
        A1["개발 PC"]
        A2["Quartus / ModelSim"]
        A3["USB-Blaster"]
        A4["HBE-Combo III 1호기"]

        A1 --> A2 --> A3 --> A4
    end

    subgraph B["개발자 B"]
        B1["개발 PC"]
        B2["Quartus / ModelSim"]
        B3["USB-Blaster"]
        B4["HBE-Combo III 2호기"]

        B1 --> B2 --> B3 --> B4
    end

    A2 --> G["GitHub"]
    B2 --> G

    G --> I["최종 시스템 통합"]
```

### 5.3. 보드별 하드웨어 정보

| 항목 | 1호기 | 2호기 |
|---|---|---|
| Board Model | HBE-Combo III | HBE-Combo III |
| FPGA Device | TBD | TBD |
| Board Revision | TBD | TBD |
| Clock Frequency | TBD | TBD |
| Clock Select SW | TBD | TBD |
| RESET Active Level | TBD | TBD |
| USB-Blaster | TBD | TBD |
| 전원 상태 | PENDING | PENDING |

### 5.4. 보드 점검표

| ID | 점검 항목 | 개발자 A | 개발자 B |
|---|---|---|---|
| HW-001 | 전원 공급 확인 | PENDING | PENDING |
| HW-002 | USB-Blaster 연결 | PENDING | PENDING |
| HW-003 | FPGA Device 인식 | PENDING | PENDING |
| HW-004 | FPGA 다운로드 | PENDING | PENDING |
| HW-005 | RESET 동작 | PENDING | PENDING |
| HW-006 | Clock Select SW | PENDING | PENDING |
| HW-007 | BUS Switch | PENDING | PENDING |
| HW-008 | Push Button | PENDING | PENDING |
| HW-009 | LED 동작 | PENDING | PENDING |
| HW-010 | 주변장치 상태 | PENDING | PENDING |

### 5.5. 보드 운영 체크리스트

- [x] HW-C-001 HBE-Combo III 2대 확보
- [x] HW-C-002 개발자별 FPGA 보드 독립 사용 결정
- [ ] HW-C-003 1호기 하드웨어 점검 완료
- [ ] HW-C-004 2호기 하드웨어 점검 완료
- [ ] HW-C-005 두 보드의 FPGA Device 비교
- [ ] HW-C-006 두 보드의 Clock 설정 비교
- [ ] HW-C-007 두 보드의 Pin Assignment 비교
- [ ] HW-C-008 두 보드의 주변장치 동작 비교

</details>

---

<a name="check-03"></a>

## 6. Quartus RTL 개발환경

<details>
<summary><b>Quartus 독립 개발환경 상세 점검</b></summary>

### 6.1. 개발 도구 기준

| 항목 | 기준 |
|---|---|
| Software | Quartus II |
| Version | 13.0.1 SP1 |
| Edition | Web Edition |
| Design Language | Verilog HDL |
| Source Extension | .v |
| Target Board | HBE-Combo III |
| FPGA Device | TBD |

### 6.2. Quartus 프로젝트 운영

두 개발자는 독립적인 Quartus 프로젝트를 생성하여
담당 RTL 모듈을 개발하고 검증한다.

개별 개발환경에서 사용하는 테스트용 TOP 모듈과
최종 시스템 통합용 TOP 모듈을 구분한다.

### 6.3. 프로젝트 구성안

| 구분 | 개발자 A | 개발자 B | 최종 통합 |
|---|---|---|---|
| Project Name | FACT_CORE_TEST | FACT_PERIPHERAL_TEST | FACT |
| Top-Level Entity | FACT_CORE_TEST_TOP | FACT_PERIPHERAL_TEST_TOP | FACT_TOP |
| Pin Assignment | 개별 테스트용 | 개별 테스트용 | 통합용 |
| Compilation | 개별 실행 | 개별 실행 | 통합 실행 |
| FPGA Download | 1호기 | 2호기 | 양쪽 보드 |
| Hardware Test | 개별 테스트 | 개별 테스트 | 통합 테스트 |

### 6.4. 개발자 A 프로젝트 구성 예시

```text
FACT_CORE_TEST/
├── FACT_CORE_TEST.qpf
├── FACT_CORE_TEST.qsf
├── FACT_CORE_TEST.sdc
├── FACT_CORE_TEST_TOP.v
├── FACT_ALU.v
├── FACT_REG.v
├── FACT_FSM.v
├── FACT_CMD_CTRL.v
├── FACT_UART_RX.v
├── FACT_UART_TX.v
└── FACT_STATUS_TX.v
```

### 6.5. 개발자 B 프로젝트 구성 예시

```text
FACT_PERIPHERAL_TEST/
├── FACT_PERIPHERAL_TEST.qpf
├── FACT_PERIPHERAL_TEST.qsf
├── FACT_PERIPHERAL_TEST.sdc
├── FACT_PERIPHERAL_TEST_TOP.v
├── FACT_INPUT_CTRL.v
├── FACT_TIMER.v
├── FACT_SEG_CTRL.v
├── FACT_STEP_MOTOR.v
├── FACT_PIEZO_CTRL.v
├── FACT_LCD_CTRL.v
└── FACT_LED_CTRL.v
```

LED Controller는 선택 기능이다.

### 6.6. Quartus 점검표

| ID | 점검 항목 | 개발자 A | 개발자 B |
|---|---|---|---|
| QUA-001 | Quartus 실행 | PENDING | PENDING |
| QUA-002 | Version 확인 | PENDING | PENDING |
| QUA-003 | FPGA Device 확인 | PENDING | PENDING |
| QUA-004 | 테스트 프로젝트 생성 | PENDING | PENDING |
| QUA-005 | Verilog 파일 등록 | PENDING | PENDING |
| QUA-006 | Top-Level Entity 설정 | PENDING | PENDING |
| QUA-007 | Analysis & Synthesis | PENDING | PENDING |
| QUA-008 | Full Compilation | PENDING | PENDING |
| QUA-009 | Compilation Error 0개 | PENDING | PENDING |
| QUA-010 | Warning 검토 | PENDING | PENDING |
| QUA-011 | Pin Planner 실행 | PENDING | PENDING |
| QUA-012 | Programmer 실행 | PENDING | PENDING |
| QUA-013 | USB-Blaster 인식 | PENDING | PENDING |
| QUA-014 | FPGA 다운로드 | PENDING | PENDING |

### 6.7. 개발 운영 원칙

1. 각 개발자는 자신의 Quartus 프로젝트를 관리한다.
2. 상대 개발자의 테스트 프로젝트를 직접 수정하지 않는다.
3. 공통 RTL 모듈의 인터페이스를 준수한다.
4. 개별 테스트용 TOP과 통합 TOP을 구분한다.
5. Compilation Error는 0개를 기준으로 한다.
6. Warning은 내용을 확인하고 영향 여부를 판단한다.
7. FPGA 다운로드 전 Pin Assignment를 확인한다.
8. 검증된 프로젝트 설정은 GitHub에 등록한다.
9. 통합 프로젝트 설정은 지정 담당자가 관리한다.

</details>

---

<a name="check-04"></a>

## 7. ModelSim 시뮬레이션 환경

<details>
<summary><b>ModelSim 독립 검증환경 상세 점검</b></summary>

### 7.1. 시뮬레이션 운영 기준

| 항목 | 내용 |
|---|---|
| Simulation Tool | ModelSim |
| Simulation Type | RTL Functional Simulation |
| RTL Language | Verilog HDL |
| Testbench Naming | TB_FACT_* |
| 검증 방식 | Waveform 및 PASS/FAIL |
| 개별 검증 | 개발자별 독립 진행 |
| 통합 검증 | 공동 진행 |

### 7.2. 시뮬레이션 검증 흐름

```mermaid
flowchart TD
    A["RTL 소스 작성"]
    B["Testbench 작성"]
    C["ModelSim Compilation"]
    D["Simulation 실행"]
    E["Waveform 확인"]
    F{"예상 결과 일치?"}
    G["RTL 수정"]
    H["검증 결과 기록"]
    I["Quartus Compilation"]
    J["실제 FPGA 테스트"]

    A --> B --> C --> D --> E --> F
    F -->|FAIL| G --> C
    F -->|PASS| H --> I --> J
```

### 7.3. ModelSim 점검표

| ID | 점검 항목 | 개발자 A | 개발자 B |
|---|---|---|---|
| SIM-001 | ModelSim 실행 | PENDING | PENDING |
| SIM-002 | Version 확인 | PENDING | PENDING |
| SIM-003 | work Library 생성 | PENDING | PENDING |
| SIM-004 | RTL Compilation | PENDING | PENDING |
| SIM-005 | Testbench Compilation | PENDING | PENDING |
| SIM-006 | Simulation 실행 | PENDING | PENDING |
| SIM-007 | Waveform 확인 | PENDING | PENDING |
| SIM-008 | Clock 확인 | PENDING | PENDING |
| SIM-009 | RESET 확인 | PENDING | PENDING |
| SIM-010 | 입출력 신호 확인 | PENDING | PENDING |
| SIM-011 | PASS/FAIL 판정 | PENDING | PENDING |
| SIM-012 | 검증 결과 저장 | PENDING | PENDING |

### 7.4. ModelSim 실행 명령어 예시

```tcl
vlib work

vlog FACT_ALU.v

vlog TB_FACT_ALU.v

vsim work.TB_FACT_ALU

add wave -r *

run -all
```

위 명령어는 RTL과 Testbench가 존재하고,
Testbench 모듈명이 TB_FACT_ALU이며,
시뮬레이션 종료 조건이 정의된 경우에 사용한다.

실제 파일 경로와 모듈명에 맞게 수정한다.

### 7.5. 검증 결과 저장 기준

- RTL Source
- Testbench Source
- ModelSim 실행 스크립트
- Compilation 결과
- Waveform 이미지
- 예상 결과
- 실제 결과
- PASS 또는 FAIL
- 오류 분석 및 조치 내용

</details>

---

<a name="check-05"></a>

## 8. Clock 및 RESET 점검

<details>
<summary><b>공통 Clock 및 RESET 상세 점검</b></summary>

### 8.1. 공통 신호 정의 초안

| Signal | Width | Description |
|---|---:|---|
| CLK | 1 | 시스템 기준 Clock |
| RESETN | 1 | Active Low 하드웨어 RESET |
| reset_pulse | 1 | 논리적 초기화 요청 |

### 8.2. Clock 설정

| 항목 | 기준 |
|---|---|
| Clock Pin | PIN_N2 — 기존 사용값 |
| System Clock Frequency | TBD |
| Clock Select SW | TBD |
| Clock Period | TBD |
| Clock Enable 방식 | 적용 예정 |
| SDC Clock Constraint | TBD |

### 8.3. RESET 설정

| 항목 | 기준 |
|---|---|
| RESET Pin | PIN_C5 — 기존 사용값 |
| RESET Active Level | LOW |
| RESETN = 0 | 초기화 |
| RESETN = 1 | 정상 동작 |
| RESET 구현 방식 | TBD |
| RESET 해제 동기화 | 검토 필요 |

### 8.4. 공통 Clock 운영 원칙

1. 두 개발자는 동일한 기준 Clock 주파수를 사용한다.
2. 실제 보드의 Clock Select SW 설정을 확인한다.
3. 장치별 동작 주기는 Clock Enable 방식으로 구현한다.
4. UART Baud Rate는 시스템 Clock을 기준으로 계산한다.
5. 모터 및 디스플레이 동작 주기를 별도로 정의한다.
6. ModelSim Clock Period는 실제 Clock 조건과 일치시킨다.
7. Quartus Timing Constraint에 기준 Clock을 반영한다.

### 8.5. 체크리스트

- [ ] CLK-001 1호기 Clock 주파수 확인
- [ ] CLK-002 2호기 Clock 주파수 확인
- [ ] CLK-003 Clock Pin 확인
- [ ] CLK-004 Clock Select SW 설정 확인
- [ ] CLK-005 공통 Clock 주파수 확정
- [ ] CLK-006 ModelSim Clock Period 확정
- [ ] CLK-007 Clock Enable 기준 확정
- [ ] CLK-008 SDC Clock Constraint 확인
- [ ] RST-001 RESET Pin 확인
- [ ] RST-002 RESET Active Level 확인
- [ ] RST-003 RESET 구현 방식 확정
- [ ] RST-004 RESET 초기 상태 정의
- [ ] RST-005 RESET 해제 동작 확인
- [ ] RST-006 RESET 시 모터 정지 확인

</details>

---

<a name="check-06"></a>

## 9. Pin Assignment 점검

<details>
<summary><b>FPGA Pin Assignment 상세 점검</b></summary>

### 9.1. 공통 Pin Assignment

| Signal | FPGA Pin | Status |
|---|---|---|
| CLK | PIN_N2 | 기존 사용값 |
| RESETN | PIN_C5 | 기존 사용값 |

### 9.2. 7-Segment COM Pin

| Signal | FPGA Pin |
|---|---|
| SEG_COM[0] | PIN_T7 |
| SEG_COM[1] | PIN_U1 |
| SEG_COM[2] | PIN_U2 |
| SEG_COM[3] | PIN_U3 |
| SEG_COM[4] | PIN_R6 |
| SEG_COM[5] | PIN_R7 |
| SEG_COM[6] | PIN_T2 |
| SEG_COM[7] | PIN_T3 |

### 9.3. 7-Segment DATA Pin

| Signal | FPGA Pin |
|---|---|
| SEG_DATA[0] | PIN_T4 |
| SEG_DATA[1] | PIN_P7 |
| SEG_DATA[2] | PIN_R2 |
| SEG_DATA[3] | PIN_R3 |
| SEG_DATA[4] | PIN_R4 |
| SEG_DATA[5] | PIN_R5 |
| SEG_DATA[6] | PIN_P5 |
| SEG_DATA[7] | PIN_P6 |

위 핀은 기존 HBE-Combo III 실습에서 사용한 값이다.

두 FPGA 보드에서 동일하게 적용할 수 있는지
보드 사양과 기존 Pin Assignment를 확인한다.

### 9.4. 기타 주변장치 Pin Assignment

| Device | Signal | FPGA Pin | Status |
|---|---|---|---|
| Push Button | TBD | TBD | 확인 필요 |
| BUS Switch | TBD | TBD | 확인 필요 |
| Step Motor | TBD | TBD | 확인 필요 |
| PIEZO | TBD | TBD | 확인 필요 |
| Character LCD | TBD | TBD | 확인 필요 |
| RS-232 RX | RXD | TBD | 확인 필요 |
| RS-232 TX | TXD | TBD | 확인 필요 |
| LED | TBD | TBD | 선택 기능 |

### 9.5. Pin Assignment 체크리스트

- [ ] PIN-001 1호기 Pin Assignment 확보
- [ ] PIN-002 2호기 Pin Assignment 확보
- [ ] PIN-003 두 보드의 Pin Assignment 비교
- [ ] PIN-004 Clock Pin 확인
- [ ] PIN-005 RESET Pin 확인
- [ ] PIN-006 Push Button Pin 확인
- [ ] PIN-007 BUS Switch Pin 확인
- [ ] PIN-008 7-Segment Pin 확인
- [ ] PIN-009 Step Motor Pin 확인
- [ ] PIN-010 PIEZO Pin 확인
- [ ] PIN-011 Character LCD Pin 확인
- [ ] PIN-012 RS-232 RX/TX Pin 확인
- [ ] PIN-013 LED Pin 확인 — 선택
- [ ] PIN-014 I/O Standard 및 전압 확인
- [ ] PIN-015 Active Level 확인
- [ ] PIN-016 전체 Pin 중복 여부 확인
- [ ] PIN-017 통합 QSF 수정 담당자 확정

### 9.6. Pin Assignment 관리 원칙

1. 개별 테스트용 Pin Assignment는 각 개발자가 관리한다.
2. 최종 통합용 Pin Assignment는 지정 담당자가 관리한다.
3. 실제 보드 사양을 확인하지 않은 핀은 임의로 지정하지 않는다.
4. FPGA 다운로드 전 핀 중복 여부를 확인한다.
5. I/O 전압 및 Active Level을 확인한다.

</details>

---

<a name="check-07"></a>

## 10. 주변장치 동작 점검

<details>
<summary><b>주변장치별 상세 점검</b></summary>

본 점검은 기존 실습 소스 또는 장치별 테스트
프로그램을 이용하여 하드웨어의 정상 동작 및
F.A.C.T. 적용 가능 여부를 확인하는 단계이다.

F.A.C.T. 전용 RTL의 최종 검증과는 구분한다.

### 10.1. ALU — 개발자 A

- [ ] ALU-001 기존 ALU Compilation
- [ ] ALU-002 기본 연산 확인
- [ ] ALU-003 수량 증가 기능 검토
- [ ] ALU-004 목표 수량 비교 기능 검토
- [ ] ALU-005 4-bit 최대값 처리 검토

### 10.2. Push Button 및 BUS Switch — 개발자 B

- [ ] IN-001 버튼별 입력 확인
- [ ] IN-002 BUS Switch 입력 확인
- [ ] IN-003 START 입력 적용 검토
- [ ] IN-004 STOP 입력 적용 검토
- [ ] IN-005 RESET 입력 적용 검토
- [ ] IN-006 제품 감지 모의 입력 검토
- [ ] IN-007 오류 모의 입력 검토
- [ ] IN-008 목표 수량 설정 검토
- [ ] IN-009 회전 방향 설정 검토
- [ ] IN-010 채터링 및 에지 검출 검토

### 10.3. 7-Segment — 개발자 B

- [ ] SEG-001 숫자 0 표시
- [ ] SEG-002 숫자 1~9 표시
- [ ] SEG-003 숫자 10~15 표시
- [ ] SEG-004 전체 8자리 점등 확인
- [ ] SEG-005 자리 선택 및 스캔 확인
- [ ] SEG-006 현재 수량 표시 영역 검토
- [ ] SEG-007 목표 수량 표시 영역 검토

### 10.4. Step Motor — 개발자 B

- [ ] MOT-001 초기 정지 확인
- [ ] MOT-002 정회전 확인
- [ ] MOT-003 역회전 확인
- [ ] MOT-004 정지 확인
- [ ] MOT-005 회전 속도 확인
- [ ] MOT-006 회전 방향 전환 확인
- [ ] MOT-007 RESET 시 정지 확인
- [ ] MOT-008 비정상 진동 및 소음 확인
- [ ] MOT-009 구동 회로 및 정지 출력 확인

### 10.5. PIEZO — 개발자 B

- [ ] PIE-001 기본 소리 출력
- [ ] PIE-002 주파수 변경 가능 여부
- [ ] PIE-003 생산 완료음 적용 검토
- [ ] PIE-004 오류 경보음 적용 검토
- [ ] PIE-005 출력 종료 확인
- [ ] PIE-006 RESET 시 출력 정지

### 10.6. Character LCD — 개발자 B

- [ ] LCD-001 LCD 초기화
- [ ] LCD-002 문자 출력
- [ ] LCD-003 LINE 1 출력
- [ ] LCD-004 LINE 2 출력
- [ ] LCD-005 화면 갱신
- [ ] LCD-006 시스템 상태 표시 검토
- [ ] LCD-007 RESET 후 정상 출력

### 10.7. LED — 선택 기능

- [ ] LED-001 LED 점등
- [ ] LED-002 LED 소등
- [ ] LED-003 상태별 LED 표시 검토

### 10.8. 주변장치 종합 점검 결과

| Device | 담당자 | 사용 보드 | 결과 | 비고 |
|---|---|---|---|---|
| ALU | A | 1호기 | PENDING | |
| Push Button | B | 2호기 | PENDING | |
| BUS Switch | B | 2호기 | PENDING | |
| 7-Segment | B | 2호기 | PENDING | |
| Step Motor | B | 2호기 | PENDING | |
| PIEZO | B | 2호기 | PENDING | |
| Character LCD | B | 2호기 | PENDING | |
| LED | B | 2호기 | PENDING | 선택 |

</details>

---

<a name="check-08"></a>

## 11. RS-232 통신환경

<details>
<summary><b>RS-232 통신환경 상세 점검</b></summary>

### 11.1. 통신환경 구성

```mermaid
flowchart LR
    PC["PC Terminal"]
    UART["RS-232 Interface"]
    RX["FACT_UART_RX"]
    CMD["FACT_CMD_CTRL"]
    CORE["FACT System Core"]
    STATUS["FACT_STATUS_TX"]
    TX["FACT_UART_TX"]

    PC --> UART --> RX --> CMD --> CORE
    CORE --> STATUS --> TX --> UART --> PC
```

### 11.2. 통신 설정 초안

| 항목 | 설정값 |
|---|---|
| Communication | RS-232 |
| Baud Rate | 9600 bps — 제안값 |
| Data Bits | 8 |
| Stop Bits | 1 |
| Parity | None |
| Flow Control | None |
| Communication Mode | Full Duplex |
| PC Terminal | TBD |
| COM Port | TBD |
| 담당자 | 개발자 A |
| 테스트 보드 | HBE-Combo III 1호기 |

### 11.3. PC 명령어 초안

| Command | Description |
|---|---|
| S | START |
| P | STOP |
| R | RESET |
| C | 제품 감지 모의 입력 |
| F | 정회전 설정 |
| B | 역회전 설정 |
| Q | 상태 조회 |

### 11.4. 체크리스트

- [ ] UART-001 RS-232 연결 케이블 확인
- [ ] UART-002 PC 연결 방식 확인
- [ ] UART-003 COM Port 인식
- [ ] UART-004 PC Terminal 실행
- [ ] UART-005 Baud Rate 확정
- [ ] UART-006 Data Bits 확정
- [ ] UART-007 Stop Bits 확정
- [ ] UART-008 Parity 확정
- [ ] UART-009 FPGA TX 테스트
- [ ] UART-010 FPGA RX 테스트
- [ ] UART-011 Loopback 테스트
- [ ] UART-012 PC 명령 수신 가능 여부
- [ ] UART-013 상태 응답 가능 여부
- [ ] UART-014 통신 전압 및 변환 회로 확인

### 11.5. 점검 결과

| 항목 | 결과 | 비고 |
|---|---|---|
| COM Port | TBD | |
| UART TX | PENDING | |
| UART RX | PENDING | |
| Loopback | PENDING | |
| Communication | PENDING | |

</details>

---

<a name="check-09"></a>

## 12. 기존 RTL 소스 코드 재사용

<details>
<summary><b>기존 RTL 재사용 상세 점검</b></summary>

### 12.1. 개발자 A

| 기존 소스 | 적용 예정 RTL | 검토 결과 |
|---|---|---|
| CH2_ALU.v | FACT_ALU.v | TBD |
| CH3_RS232_TOP.v 및 하위 모듈 | FACT_UART_RX.v | TBD |
| CH3_RS232_TOP.v 및 하위 모듈 | FACT_UART_TX.v | TBD |
| 기존 상태 제어 소스 | FACT_FSM.v | TBD |

### 12.2. 개발자 B

| 기존 소스 | 적용 예정 RTL | 검토 결과 |
|---|---|---|
| CH3_SEG_DISP.v | FACT_SEG_CTRL.v | TBD |
| CH3_TIME.v | FACT_TIMER.v | TBD |
| CH3_STEP.v | FACT_STEP_MOTOR.v | TBD |
| 기존 PIEZO 소스 | FACT_PIEZO_CTRL.v | TBD |
| 기존 Character LCD 소스 | FACT_LCD_CTRL.v | TBD |
| 기존 버튼 입력 소스 | FACT_INPUT_CTRL.v | TBD |
| 기존 LED 소스 | FACT_LED_CTRL.v | TBD |

### 12.3. 재사용 체크리스트

- [ ] REUSE-001 기존 RTL 원본 확보
- [ ] REUSE-002 기존 Testbench 확보
- [ ] REUSE-003 기존 QSF 확보
- [ ] REUSE-004 기존 테스트 결과 확인
- [ ] REUSE-005 RTL 기능 분석
- [ ] REUSE-006 Clock 및 RESET 구조 확인
- [ ] REUSE-007 입출력 신호 확인
- [ ] REUSE-008 F.A.C.T. 적용 가능 여부 검토
- [ ] REUSE-009 수정 필요 항목 정리
- [ ] REUSE-010 소스 사용 및 공개 권한 확인
- [ ] REUSE-011 기존 RTL 원본 보존

### 12.4. 재사용 원칙

1. 기존 실습 소스 원본은 보존한다.
2. F.A.C.T. 전용 RTL 파일을 별도로 작성한다.
3. 공통 인터페이스에 맞게 수정한다.
4. 기존 소스의 정상 동작을 그대로 가정하지 않는다.
5. 개별 Testbench를 작성하여 재검증한다.
6. 실제 FPGA 보드에서 재검증한다.
7. 검증된 RTL 및 테스트 결과를 GitHub에 등록한다.
8. 공개 권한이 없는 실습 소스는 등록하지 않는다.

</details>

---

<a name="check-10"></a>

## 13. GitHub 공동 개발환경

<details>
<summary><b>GitHub 운영 및 소스 공유 상세 점검</b></summary>

### 13.1. GitHub 운영 정책

| 항목 | 운영 기준 |
|---|---|
| Repository | FACT |
| Repository Owner | SangYoonKim1974 |
| 개발 인원 | 2명 |
| 기본 Branch | main |
| 추가 Branch | 사용하지 않음 |
| RTL 개발 | 개별 로컬 Quartus 프로젝트 |
| 소스 코드 등록 | 모듈별 검증 완료 후 |
| 테스트 결과 등록 | 개별 검증 완료 후 |
| 문서 관리 | Markdown 우선 |
| 변경 이력 | Git Commit |
| 공통 파일 관리 | 수정 담당자 지정 |

### 13.2. GitHub 운영 흐름

```mermaid
flowchart TD
    A["공통 설계 문서 확인"]

    A --> B["개발자 A 로컬 개발"]
    A --> C["개발자 B 로컬 개발"]

    B --> D["개별 RTL 및 보드 검증"]
    C --> E["개별 RTL 및 보드 검증"]

    D --> F["개발자 A Git Commit / Push"]
    E --> G["개발자 B Git Commit / Push"]

    F --> H["GitHub main"]
    G --> H

    H --> I["검증된 RTL 소스 공유"]
    H --> J["테스트 결과 공유"]
    H --> K["개발 문서 공유"]

    I --> L["최종 시스템 통합"]
    J --> L
    K --> L
```

### 13.3. GitHub 등록 대상

| File Type | 등록 여부 | 설명 |
|---|---|---|
| RTL .v | 필수 | Verilog 소스 |
| Testbench .v | 필수 | 검증 소스 |
| ModelSim .do | 권장 | 실행 스크립트 |
| Quartus .qpf | 권장 | 프로젝트 설정 |
| Quartus .qsf | 필수 | 프로젝트 및 핀 설정 |
| Timing .sdc | 필수 | 타이밍 제약 조건 |
| MIF / HEX | 해당 시 필수 | 메모리 초기화 데이터 |
| Markdown .md | 필수 | 개발 문서 및 검증 결과 |
| Waveform .png | 권장 | 검증 증빙 |
| Board Test Image | 권장 | 실제 보드 검증 증빙 |
| FPGA .sof | 선택 | 검증된 다운로드 파일 |
| Word .docx | 선택 | 제출 및 보고 |
| Excel .xlsx | 선택 | 일정 및 데이터 관리 |
| PowerPoint .pptx | 선택 | 발표 자료 |

### 13.4. GitHub 등록 제외 대상

| File / Directory | 제외 사유 |
|---|---|
| db/ | Quartus 자동 생성 |
| incremental_db/ | Quartus 자동 생성 |
| output_files/ | Compilation 자동 생성 |
| work/ | ModelSim 자동 생성 |
| *.wlf | Simulation 자동 생성 |
| transcript | ModelSim 실행 로그 |
| *.bak | 임시 백업 |
| *.tmp | 임시 파일 |
| 개인 인증 정보 | 보안 |
| 공개 권한 없는 자료 | 저작권 및 라이선스 |

필요한 검증 결과와 선택적으로 보관할 SOF 파일은
별도 관리 경로에 선별하여 등록한다.

### 13.5. GitHub 등록 시점

| 개발 단계 | 처리 방식 |
|---|---|
| RTL 작성 중 | 로컬 개발 |
| RTL 작성 완료 | 로컬 저장 |
| Testbench 작성 | 로컬 개발 |
| ModelSim 검증 | 로컬 테스트 |
| Quartus Compilation | 로컬 테스트 |
| 실제 FPGA 테스트 | 개별 보드 테스트 |
| 모듈 검증 완료 | GitHub 등록 |
| 오류 수정 완료 | 재검증 후 GitHub 업데이트 |
| 공통 인터페이스 변경 | 즉시 공유 |
| 전체 시스템 통합 | GitHub 등록 |

### 13.6. GitHub 작업 절차

#### 작업 시작 전

```bash
git status
git pull --rebase origin main
```

#### 검증 완료 후

```bash
git status

git diff

git add <수정한_파일경로>

git commit -m "변경 내용"

git pull --rebase origin main

git push origin main

git status
```

로컬 변경 사항이 있거나 Git 충돌이 발생한 경우
상태를 확인하고 해결한 후 다음 명령을 실행한다.

### 13.7. Commit Message 기준

| Prefix | Description |
|---|---|
| feat | 기능 추가 |
| fix | 오류 수정 |
| test | Testbench 및 검증 |
| docs | 문서 작성 및 수정 |
| refactor | RTL 구조 개선 |
| chore | 프로젝트 환경 설정 |

#### Commit Message 예시

```text
feat: Add FACT ALU RTL V1.0

test: Add FACT ALU testbench

feat: Add FACT step motor controller

test: Add step motor board test results

fix: Correct FSM reset behavior

docs: Update development environment checklist
```

### 13.8. 공동 개발 준수 사항

1. 본인이 담당하는 파일을 수정한다.
2. 상대 개발자의 파일은 협의 없이 수정하지 않는다.
3. 작업 시작 전 최신 GitHub 내용을 확인한다.
4. 검증된 소스와 결과를 모듈 단위로 등록한다.
5. 공통 인터페이스 변경 사항은 즉시 공유한다.
6. Git 충돌 발생 시 강제 Push를 하지 않는다.
7. 공통 파일은 지정 담당자가 수정한다.
8. 자동 생성 파일은 원칙적으로 등록하지 않는다.
9. 개인 인증 정보는 등록하지 않는다.
10. 로컬 개발 자료는 정기적으로 백업한다.
11. Markdown 문서를 프로젝트 기준 문서로 관리한다.

### 13.9. GitHub 체크리스트

- [x] GIT-001 FACT Repository 생성
- [x] GIT-002 공동 작업자 등록
- [x] GIT-003 공동 작업자 초대 수락
- [x] GIT-004 읽기 권한 테스트
- [x] GIT-005 쓰기 권한 테스트
- [x] GIT-006 main Branch 단일 운영 결정
- [x] GIT-007 프로젝트 설계 문서 등록
- [x] GIT-008 프로젝트 초안 발표 자료 등록
- [x] GIT-009 Markdown 우선 관리 결정
- [x] GIT-010 개별 개발 후 GitHub 공유 방식 결정
- [ ] GIT-011 개발자 A 로컬 Repository 최종 확인
- [ ] GIT-012 개발자 B 로컬 Repository 최종 확인
- [ ] GIT-013 개발자별 담당 파일 확정
- [ ] GIT-014 GitHub 등록 기준 확인
- [ ] GIT-015 .gitignore 설정 확인
- [ ] GIT-016 Git 충돌 대응 방법 확인
- [ ] GIT-017 테스트 결과 공유 방식 확인

</details>

---

<a name="check-11"></a>

## 14. GitHub 프로젝트 폴더 구성

<details>
<summary><b>프로젝트 폴더 구조 상세 점검</b></summary>

### 14.1. 목표 폴더 구조

```text
FACT/
│
├── README.md
├── .gitignore
│
├── docs/
│   ├── FACT_01_Project_Direction.md
│   ├── FACT_02_Project_Plan.md
│   ├── FACT_03_Development_WBS.md
│   ├── FACT_04_System_Requirements.md
│   ├── FACT_04_System_Test_Scenarios.md
│   ├── FACT_05_System_Architecture.md
│   ├── FACT_07_Development_Environment_Checklist.md
│   ├── FACT_08_RTL_Work_Assignment.md
│   ├── FACT_09_RTL_Interface_Definition.md
│   ├── FACT_10_RTL_Design_Standard.md
│   └── FACT_11_RTL_Verification_Plan.md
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
├── quartus/
│   ├── core_test/
│   ├── peripheral_test/
│   └── integration/
│
├── test_results/
│   ├── developer_A/
│   ├── developer_B/
│   └── integration/
│
├── development_log/
│   ├── developer_A/
│   └── developer_B/
│
├── cadence/
├── images/
├── references/
│
└── presentation/
    └── FACT_06_Initial_Presentation.pptx
```

위 구조는 목표 폴더 구조이며,
기존 문서 및 Office 파일은 삭제하지 않는다.

### 14.2. 폴더별 담당 영역

| Directory | Description | Owner |
|---|---|---|
| rtl/core | 시스템 핵심 RTL | A |
| rtl/communication | UART 및 통신 RTL | A |
| rtl/peripheral | 주변장치 RTL | B |
| rtl/top | 전체 시스템 통합 | A |
| simulation/core | 핵심 RTL 검증 | A |
| simulation/communication | 통신 RTL 검증 | A |
| simulation/peripheral | 주변장치 RTL 검증 | B |
| simulation/integration | 통합 검증 | B |
| quartus/core_test | 개발자 A 테스트 프로젝트 | A |
| quartus/peripheral_test | 개발자 B 테스트 프로젝트 | B |
| quartus/integration | 최종 통합 프로젝트 | A |
| test_results/developer_A | 개발자 A 검증 결과 | A |
| test_results/developer_B | 개발자 B 검증 결과 | B |
| test_results/integration | 통합 검증 결과 | 공동 |
| development_log/developer_A | 개발자 A 개발 일지 | A |
| development_log/developer_B | 개발자 B 개발 일지 | B |
| docs | 프로젝트 기준 문서 | 담당자 지정 |
| cadence | 선택적 회로 설계 | 공동 |
| presentation | 발표 자료 | 담당자 지정 |

### 14.3. 테스트 결과 파일명 예시

```text
test_results/
├── developer_A/
│   ├── FACT_ALU_Test_Result.md
│   ├── FACT_REG_Test_Result.md
│   ├── FACT_FSM_Test_Result.md
│   └── FACT_UART_Test_Result.md
│
├── developer_B/
│   ├── FACT_INPUT_CTRL_Test_Result.md
│   ├── FACT_SEG_CTRL_Test_Result.md
│   ├── FACT_STEP_MOTOR_Test_Result.md
│   ├── FACT_PIEZO_CTRL_Test_Result.md
│   └── FACT_LCD_CTRL_Test_Result.md
│
└── integration/
    └── FACT_TOP_Test_Result.md
```

### 14.4. 폴더 구성 체크리스트

- [x] DIR-001 FACT Repository 확인
- [x] DIR-002 docs 폴더 확인
- [x] DIR-003 rtl 폴더 확인
- [x] DIR-004 simulation 폴더 확인
- [x] DIR-005 quartus 폴더 확인
- [x] DIR-006 cadence 폴더 확인
- [x] DIR-007 development_log 폴더 확인
- [x] DIR-008 test_results 폴더 확인
- [x] DIR-009 presentation 폴더 확인
- [ ] DIR-010 rtl 하위 폴더 구성
- [ ] DIR-011 simulation 하위 폴더 구성
- [ ] DIR-012 quartus 하위 폴더 구성
- [ ] DIR-013 test_results 하위 폴더 구성
- [ ] DIR-014 development_log 하위 폴더 구성
- [ ] DIR-015 .gitignore 설정
- [ ] DIR-016 개발자별 담당 경로 확인

Git은 빈 폴더를 직접 추적하지 않으므로
필요한 경우 README.md 또는 .gitkeep 파일을 사용한다.

</details>

---

<a name="check-12"></a>

## 15. 공통 RTL 개발 기준

<details>
<summary><b>공통 RTL 설계 기준 상세 점검</b></summary>

### 15.1. 기본 설계 기준 초안

| 항목 | 기준 |
|---|---|
| RTL Language | Verilog HDL |
| File Extension | .v |
| Module Naming | FACT_* |
| Testbench Naming | TB_FACT_* |
| System Clock | CLK |
| Hardware Reset | RESETN |
| Reset Active Level | LOW |
| Event Signal | 1 Clock Pulse |
| Status Signal | Level |
| Integration TOP | FACT_TOP |
| Simulation Tool | ModelSim |
| FPGA Tool | Quartus II |
| Git Branch | main |

### 15.2. FSM 상태 정의 초안

| State | Binary | Decimal | Description |
|---|---|---:|---|
| IDLE | 3'b000 | 0 | 작업 대기 |
| RUN | 3'b001 | 1 | 생산 진행 |
| STOP | 3'b010 | 2 | 일시 정지 |
| DONE | 3'b011 | 3 | 생산 완료 |
| ERROR | 3'b100 | 4 | 오류 발생 |

### 15.3. 개발자 B에서 A로 전달하는 신호

| Signal | Width | Description |
|---|---:|---|
| start_pulse | 1 | START 요청 |
| stop_pulse | 1 | STOP 요청 |
| reset_pulse | 1 | 논리적 RESET 요청 |
| product_pulse | 1 | 제품 감지 이벤트 |
| error_event | 1 | 오류 발생 이벤트 |
| target_value | 4 | 목표 수량 설정 |
| motor_dir_req | 1 | 모터 방향 설정 요청 |

### 15.4. 개발자 A에서 B로 전달하는 신호

| Signal | Width | Description |
|---|---:|---|
| current_count | 4 | 현재 생산 수량 |
| target_count | 4 | 저장된 목표 수량 |
| motor_enable | 1 | 모터 운전 허용 |
| motor_dir | 1 | 모터 회전 방향 |
| done_pulse | 1 | 생산 완료 이벤트 |
| error_pulse | 1 | 오류 경보 이벤트 |
| system_state | 3 | 시스템 상태 |

### 15.5. 공통 기준 체크리스트

- [ ] STD-001 RTL 파일명 규칙 확정
- [ ] STD-002 Module Naming 규칙 확정
- [ ] STD-003 Testbench Naming 규칙 확정
- [ ] STD-004 Clock 기준 확정
- [ ] STD-005 RESET 기준 확정
- [ ] STD-006 FSM 상태값 확정
- [ ] STD-007 입출력 신호명 확정
- [ ] STD-008 Bit Width 확정
- [ ] STD-009 Pulse 및 Level 기준 확정
- [ ] STD-010 입력 동기화 기준 확정
- [ ] STD-011 디바운싱 기준 확정
- [ ] STD-012 동시 명령 우선순위 확정
- [ ] STD-013 오류 처리 기준 확정
- [ ] STD-014 모터 정지 조건 확정
- [ ] STD-015 RTL 코딩 표준 확정
- [ ] STD-016 공통 파일 수정 담당자 확정

세부 신호 및 상태 정의는
FACT_09_RTL_Interface_Definition.md에서 확정한다.

RTL 코딩 표준은
FACT_10_RTL_Design_Standard.md에서 확정한다.

</details>

---

<a name="check-13"></a>

## 16. Cadence Virtuoso 개발환경

<details>
<summary><b>Cadence Virtuoso 상세 점검 — 선택 사항</b></summary>

### 16.1. 개발 범위

Cadence Virtuoso는 F.A.C.T. V1.0의
필수 개발환경이 아닌 선택적 회로 설계 환경이다.

FPGA RTL 개발 및 시스템 검증을 우선 진행한다.

일정에 여유가 있는 경우 1-bit Full Adder의
Schematic 설계 및 Simulation을 검토한다.

### 16.2. 체크리스트

- [ ] CAD-001 Cadence Virtuoso 실행
- [ ] CAD-002 License 확인
- [ ] CAD-003 PDK 확인
- [ ] CAD-004 Library 생성
- [ ] CAD-005 기본 Schematic 작성
- [ ] CAD-006 1-bit Full Adder 설계
- [ ] CAD-007 Transient Simulation 검토
- [ ] CAD-008 RTL 연산 결과 비교 검토

### 16.3. 개발 우선순위

| 항목 | 우선순위 |
|---|---|
| Verilog RTL 개발 | 필수 |
| ModelSim 검증 | 필수 |
| Quartus Compilation | 필수 |
| FPGA 보드 검증 | 필수 |
| GitHub 결과 등록 | 필수 |
| Cadence Schematic | 선택 |
| Layout | V1.0 범위 제외 |
| DRC | V1.0 범위 제외 |
| LVS | V1.0 범위 제외 |
| GDSII | V1.0 범위 제외 |
| AI 기능 | 향후 확장 |

</details>

---

<a name="check-14"></a>

## 17. 시스템 통합 환경

<details>
<summary><b>최종 RTL 시스템 통합 상세 점검</b></summary>

### 17.1. 시스템 통합 구성

```mermaid
flowchart TD
    A["개발자 A 검증 완료 RTL"]
    B["개발자 B 검증 완료 RTL"]

    A --> G["GitHub main"]
    B --> G

    G --> T["FACT_TOP"]
    T --> TB["TB_FACT_TOP"]
    TB --> S["ModelSim 통합 검증"]
    S --> Q["Quartus 통합 Compilation"]

    Q --> H1["HBE-Combo III 1호기"]
    Q --> H2["HBE-Combo III 2호기"]

    H1 --> R["통합 테스트 결과 비교"]
    H2 --> R

    R --> F{"최종 PASS?"}
    F -->|PASS| END["F.A.C.T. V1.0"]
    F -->|FAIL| FIX["담당 모듈 수정 및 재검증"]
    FIX --> T
```

### 17.2. 통합 파일 관리

| File | 수정 담당 | 검토 담당 |
|---|---|---|
| FACT_TOP.v | A | B |
| TB_FACT_TOP.v | B | A |
| FACT.qpf | A | B |
| FACT.qsf | A | B |
| FACT.sdc | A | B |
| 통합 테스트 결과 | 공동 | 공동 |

### 17.3. 통합 준비 체크리스트

- [ ] INT-001 개발자 A RTL 검증 완료
- [ ] INT-002 개발자 B RTL 검증 완료
- [ ] INT-003 개별 Testbench 등록
- [ ] INT-004 개별 테스트 결과 등록
- [ ] INT-005 공통 인터페이스 일치 확인
- [ ] INT-006 Clock 설정 일치 확인
- [ ] INT-007 RESET 설정 일치 확인
- [ ] INT-008 FSM 상태값 일치 확인
- [ ] INT-009 FACT_TOP 작성
- [ ] INT-010 TB_FACT_TOP 작성
- [ ] INT-011 ModelSim 통합 검증
- [ ] INT-012 전체 Pin Assignment 확인
- [ ] INT-013 Quartus 통합 Compilation
- [ ] INT-014 Timing Constraint 및 Timing 결과 검토
- [ ] INT-015 FPGA 1호기 통합 테스트
- [ ] INT-016 FPGA 2호기 통합 테스트
- [ ] INT-017 두 보드의 테스트 결과 비교
- [ ] INT-018 통합 테스트 결과 등록

본 항목은 DAY 1에서 통합 계획을 확인하기 위한 것이다.

실제 통합 완료 여부는 개별 RTL 개발 이후 기록한다.

</details>

---

<a name="check-15"></a>

## 18. 개발환경 최종 점검 결과

### 18.1. 점검 결과 판정 기준

| Status | Description |
|---|---|
| PASS | 점검 정상 완료 |
| FAIL | 오류 또는 문제 발생 |
| PENDING | 점검 미완료 |
| TBD | 확인 또는 결정 필요 |
| N/A | 해당 사항 없음 |
| DEFERRED | 후속 개발 단계에서 진행 |

### 18.2. 개발자별 종합 점검표

| No. | 점검 항목 | 개발자 A | 개발자 B |
|---:|---|---|---|
| 01 | 개발 PC | PENDING | PENDING |
| 02 | FPGA 보드 확보 | PASS | PASS |
| 03 | 독립 개발 방식 결정 | PASS | PASS |
| 04 | GitHub 공동 개발 방식 | PASS | PASS |
| 05 | Quartus II | PENDING | PENDING |
| 06 | ModelSim | PENDING | PENDING |
| 07 | USB-Blaster | PENDING | PENDING |
| 08 | FPGA Device | PENDING | PENDING |
| 09 | FPGA 다운로드 | PENDING | PENDING |
| 10 | Clock | PENDING | PENDING |
| 11 | RESET | PENDING | PENDING |
| 12 | Pin Assignment | PENDING | PENDING |
| 13 | ALU | PENDING | N/A |
| 14 | Push Button | N/A | PENDING |
| 15 | BUS Switch | N/A | PENDING |
| 16 | 7-Segment | N/A | PENDING |
| 17 | Step Motor | N/A | PENDING |
| 18 | PIEZO | N/A | PENDING |
| 19 | Character LCD | N/A | PENDING |
| 20 | RS-232 TX | PENDING | N/A |
| 21 | RS-232 RX | PENDING | N/A |
| 22 | 기존 RTL 재사용 검토 | PENDING | PENDING |
| 23 | 공통 RTL 개발 기준 | PENDING | PENDING |
| 24 | Cadence Virtuoso | DEFERRED | DEFERRED |
| 25 | 시스템 통합 계획 | PENDING | PENDING |

### 18.3. 개발환경 점검 현황

| 항목 | 결과 |
|---|---|
| FPGA 보드 2대 확보 | 완료 |
| 독립 RTL 개발 방식 결정 | 완료 |
| 개발자별 독립 테스트 결정 | 완료 |
| GitHub 공유 방식 결정 | 완료 |
| 개발자별 환경 점검 | PENDING |
| 공통 Clock 및 RESET 확정 | PENDING |
| 공통 Pin Assignment 확정 | PENDING |
| RTL 업무 분장 문서화 | PENDING |
| RTL 인터페이스 확정 | PENDING |
| 개발 차단 문제 | TBD |
| RTL 개발 착수 가능 여부 | PENDING |

---

## 19. 문제 발생 및 조치 이력

| Issue ID | 발생일 | 점검 항목 | 문제 내용 | 담당자 | 조치 내용 | 상태 |
|---|---|---|---|---|---|---|
| ENV-001 | | | | | | |
| ENV-002 | | | | | | |
| ENV-003 | | | | | | |

### 19.1. 문제 관리 원칙

1. 발생한 문제를 문서에 기록한다.
2. 개발 차단 여부를 판단한다.
3. 담당자를 지정한다.
4. 조치 내용을 기록한다.
5. 수정 후 재검증한다.
6. 결과를 GitHub에 반영한다.

---

## 20. 개발환경 점검 완료 및 RTL 착수 승인

### 20.1. 개발환경 점검 완료 조건

- [ ] 개발자 A 개발환경 확인
- [ ] 개발자 B 개발환경 확인
- [ ] FPGA 1호기 정상 동작 확인
- [ ] FPGA 2호기 정상 동작 확인
- [ ] Quartus Compilation 확인
- [ ] ModelSim Simulation 확인
- [ ] FPGA 다운로드 확인
- [ ] 공통 Clock 조건 확인
- [ ] 공통 RESET 조건 확인
- [ ] 필수 Pin Assignment 확인
- [ ] 기존 RTL 재사용 범위 검토
- [ ] GitHub 공유 환경 확인
- [ ] 개발환경 차단 문제 해결

### 20.2. 개발환경 점검 확인

| 항목 | 개발자 A | 개발자 B |
|---|---|---|
| 개발환경 점검 | PENDING | PENDING |
| FPGA 보드 점검 | PENDING | PENDING |
| GitHub 환경 점검 | PENDING | PENDING |
| 개발환경 점검 완료 | PENDING | PENDING |
| 확인일 | TBD | TBD |

### 20.3. RTL 개발 착수 조건

개발환경 점검 완료 이후 다음 문서를 작성하고
두 개발자의 공통 설계 기준을 확정한다.

- [ ] FACT_08 RTL 업무 분장 확정
- [ ] FACT_09 RTL 인터페이스 확정
- [ ] FACT_10 RTL 설계 표준 확정
- [ ] FACT_11 RTL 검증 계획 확정
- [ ] 개발자별 RTL 개발 착수 승인

Cadence Virtuoso 및 선택 기능의 미완료는
필수 RTL 개발 착수를 차단하지 않는다.

실제 시스템 통합 테스트는 개별 RTL 개발 이후 진행한다.

---

## 21. 다음 개발 단계

```mermaid
flowchart TD
    A["FACT_07 개발환경 최종 점검"]
    B["FACT_08 RTL 업무 분장"]
    C["FACT_09 RTL 인터페이스 정의"]
    D["FACT_10 RTL 설계 표준"]
    E["FACT_11 RTL 검증 계획"]

    A --> B --> C --> D --> E

    E --> F["개발자 A RTL 개발"]
    E --> G["개발자 B RTL 개발"]

    F --> H["개발자 A ModelSim 검증"]
    G --> I["개발자 B ModelSim 검증"]

    H --> J["FPGA 1호기 테스트"]
    I --> K["FPGA 2호기 테스트"]

    J --> L["GitHub 소스 및 결과 등록"]
    K --> L

    L --> M["FACT_TOP 시스템 통합"]
    M --> N["통합 시뮬레이션"]
    N --> O["통합 FPGA 테스트"]
    O --> P["F.A.C.T. V1.0 완성"]
```

### 21.1. 후속 문서

| No. | Document | Status |
|---|---|---|
| 08 | FACT_08_RTL_Work_Assignment.md | 예정 |
| 09 | FACT_09_RTL_Interface_Definition.md | 예정 |
| 10 | FACT_10_RTL_Design_Standard.md | 예정 |
| 11 | FACT_11_RTL_Verification_Plan.md | 예정 |

---

## 22. 관련 문서

- [프로젝트 README](../README.md)
- [프로젝트 전체 추진 방향](FACT_01_Project_Direction.md)
- [프로젝트 개발 계획서](FACT_02_Project_Plan.md)
- [개발 일정표](FACT_03_Development_WBS.md)
- [시스템 요구사항 정의서](FACT_04_System_Requirements.md)
- [시스템 테스트 시나리오](FACT_04_System_Test_Scenarios.md)
- [전체 시스템 구성도](FACT_05_System_Architecture.md)
- [프로젝트 초안 발표 자료](../presentation/FACT_06_Initial_Presentation.pptx)

---

## 23. 문서 변경 이력

| Version | Date | Description | Author |
|---|---|---|---|
| V1.0 | 2026.12.05 | 개발환경 최종 점검표 초안 작성 | FACT Team |
| V1.1 | 2026.12.05 | FPGA 보드 2대 기반 독립 개발환경 반영 | FACT Team |
| V1.1 | 2026.12.05 | 개발자별 Quartus 프로젝트 운영 기준 추가 | FACT Team |
| V1.1 | 2026.12.05 | 개별 FPGA 테스트 운영 기준 추가 | FACT Team |
| V1.1 | 2026.12.05 | GitHub 소스 및 테스트 결과 공유 기준 추가 | FACT Team |
| V1.1 | 2026.12.05 | 시스템 통합 및 양쪽 보드 검증 계획 추가 | FACT Team |

---

**F.A.C.T. Development Team**

FPGA-based Automation Control Technology

F.A.C.T. V1.0
