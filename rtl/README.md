# F.A.C.T. — RTL Design

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

![Version](https://img.shields.io/badge/Version-V1.0-blue)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-orange)
![FPGA](https://img.shields.io/badge/FPGA-HBE--Combo%20III-green)
![Quartus](https://img.shields.io/badge/Quartus-II%2013.0.1-blue)
![Simulation](https://img.shields.io/badge/Simulation-ModelSim-purple)
![Status](https://img.shields.io/badge/Status-Development-yellow)

---

## 1. 문서 정보

| 항목 | 내용 |
|---|---|
| Project Name | F.A.C.T. |
| Full Name | FPGA-based Automation Control Technology |
| Project Version | V1.0 |
| Document Name | RTL Design README |
| Document Version | V1.0 |
| 작성일 | 2026.12.06 |
| 작성 및 관리 | Developer A / Developer B |
| FPGA Board | HBE-Combo III |
| Development Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim |
| HDL Language | Verilog-2001 |
| Git Branch | main |
| Development Status | RTL Development Preparation |

---

## 2. 목차

- [01. 프로젝트 개요](#project-overview)
- [02. RTL 개발 목표](#development-goals)
- [03. 전체 RTL 개발 구성도](#rtl-architecture)
- [04. RTL 폴더 구조](#directory-structure)
- [05. 개발자별 업무 분장](#developer-assignment)
- [06. CORE RTL](#core-rtl)
- [07. SYSTEM RTL](#system-rtl)
- [08. COMMUNICATION RTL](#communication-rtl)
- [09. PERIPHERAL RTL](#peripheral-rtl)
- [10. TOP RTL](#top-rtl)
- [11. 시스템 데이터 흐름](#data-flow)
- [12. 시스템 상태 정의](#system-state)
- [13. 공통 인터페이스](#common-interface)
- [14. RTL 설계 표준](#design-standard)
- [15. RTL 개발 및 검증 절차](#verification-process)
- [16. 개발자별 독립 개발환경](#development-environment)
- [17. RTL 개발 일정](#development-schedule)
- [18. RTL 개발 진행 현황](#development-status)
- [19. RTL 개발 완료 기준](#completion-criteria)
- [20. GitHub 소스 관리](#github-management)
- [21. 관련 설계 문서](#related-documents)
- [22. 향후 확장 계획](#future-development)
- [23. 미확정 사항](#pending-items)
- [24. 문서 변경 이력](#revision-history)

---

<a id="project-overview"></a>

## 3. 프로젝트 개요

F.A.C.T.는 FPGA를 기반으로 스마트 팩토리의 제품 이송,
생산 수량 관리, 공정 상태 제어 및 외부 통신 기능을 구현하는
RTL 설계 프로젝트이다.

F.A.C.T. V1.0에서는 HBE-Combo III FPGA Board의
기존 주변장치를 활용하여 생산 공정 제어 시스템을 구현한다.

### 3.1. 주요 구현 기능

| No. | 기능 | 설명 |
|---:|---|---|
| 1 | Production Control | 생산 공정 시작 및 정지 |
| 2 | Product Counting | 현재 생산 수량 관리 |
| 3 | Target Management | 목표 생산 수량 설정 |
| 4 | State Management | 시스템 상태 제어 |
| 5 | Motor Control | 제품 이송용 Step Motor 제어 |
| 6 | 7-Segment Display | 현재 및 목표 생산 수량 표시 |
| 7 | LCD/VFD Display | 생산 공정 상태 표시 |
| 8 | PIEZO Alarm | 생산 완료 및 오류 알림 |
| 9 | UART Communication | PC와 FPGA 간 데이터 통신 |
| 10 | Error Handling | 오류 발생 시 시스템 정지 |
| 11 | RESET Control | 시스템 초기화 |
| 12 | LED Display | 시스템 상태 표시(선택 기능) |

V1.0에서는 별도의 외부 생산 설비 및 센서를 사용하지 않고,
FPGA Board의 버튼과 스위치를 이용하여 제품 감지 및
생산 공정을 모의 구현한다.

[목차로 이동](#2-목차)

---

<a id="development-goals"></a>

## 4. RTL 개발 목표

F.A.C.T. V1.0 RTL 개발의 주요 목표는 다음과 같다.

- Verilog HDL 기반 디지털 시스템 설계
- 기능별 독립 RTL Module 구현
- 개발자 A/B 업무 분장 기반 병렬 개발
- ModelSim 기반 기능 검증
- Quartus 기반 FPGA 합성 및 구현
- HBE-Combo III 실제 보드 검증
- UART 기반 외부 시스템 연동
- 전체 RTL Module 통합
- 생산 공정 제어 시스템 구현
- 향후 AI 기반 스마트 팩토리 시스템 확장

### 4.1. 개발 기본 방향

> 복잡한 기능을 무리하게 추가하기보다
> V1.0 필수 기능을 정확하고 안정적으로 구현한다.

기존 FPGA 실습에서 검증한 설계 구조를 활용하되,
F.A.C.T.의 요구사항과 인터페이스에 맞게 신규 RTL을 작성한다.

[목차로 이동](#2-목차)

---

<a id="rtl-architecture"></a>

## 5. 전체 RTL 개발 구성도

### 5.1. LEVEL 0 — 전체 RTL 개발 영역

```mermaid
flowchart TD
    RTL["F.A.C.T. V1.0<br/>RTL DESIGN"]

    RTL --> CORE["CORE<br/>연산 및 데이터 저장"]
    RTL --> SYSTEM["SYSTEM<br/>시스템 제어"]
    RTL --> COMM["COMMUNICATION<br/>UART 통신"]
    RTL --> PERI["PERIPHERAL<br/>주변장치 제어"]
    RTL --> TOP["TOP<br/>전체 시스템 통합"]

    classDef devA fill:#DBEAFE,stroke:#2563EB,color:#000000
    classDef devB fill:#DCFCE7,stroke:#16A34A,color:#000000
    classDef shared fill:#FEF3C7,stroke:#D97706,color:#000000

    class CORE,SYSTEM,COMM devA
    class PERI devB
    class RTL,TOP shared
```

### 5.2. LEVEL 1 — 전체 RTL Module 구성도

```mermaid
flowchart TD
    RTL["F.A.C.T. V1.0<br/>RTL DEVELOPMENT"]

    RTL --> CORE["CORE"]
    RTL --> SYSTEM["SYSTEM"]
    RTL --> COMM["COMMUNICATION"]
    RTL --> PERI["PERIPHERAL"]
    RTL --> TOP["TOP"]

    CORE --> ALU["FACT_ALU.v"]
    CORE --> REG["FACT_REG.v"]

    SYSTEM --> FSM["FACT_FSM.v"]
    SYSTEM --> CMD["FACT_CMD_CTRL.v"]

    COMM --> TX["FACT_UART_TX.v"]
    COMM --> RX["FACT_UART_RX.v"]
    COMM --> STATUS["FACT_STATUS_TX.v"]

    PERI --> INPUT["FACT_INPUT_CTRL.v"]
    PERI --> TIMER["FACT_TIMER.v"]
    PERI --> SEG["FACT_SEG_CTRL.v"]
    PERI --> MOTOR["FACT_STEP_MOTOR.v"]
    PERI --> PIEZO["FACT_PIEZO_CTRL.v"]
    PERI --> LCD["FACT_LCD_CTRL.v"]
    PERI --> LED["FACT_LED_CTRL.v<br/>Optional"]

    TOP --> FACT["FACT_TOP.v"]

    classDef devA fill:#DBEAFE,stroke:#2563EB,color:#000000
    classDef devB fill:#DCFCE7,stroke:#16A34A,color:#000000
    classDef shared fill:#FEF3C7,stroke:#D97706,color:#000000

    class CORE,SYSTEM,COMM devA
    class ALU,REG,FSM,CMD,TX,RX,STATUS devA
    class PERI,INPUT,TIMER,SEG,MOTOR,PIEZO,LCD,LED devB
    class RTL,TOP,FACT shared
```

### 5.3. 구성도 색상 정의

| 색상 | 개발 영역 | 담당 |
|---|---|---|
| 파란색 | Core / System / Communication | Developer A |
| 녹색 | Peripheral | Developer B |
| 노란색 | Top / Integration | Developer A 작성 및 공동 검증 |

### 5.4. LEVEL 2 — 영역별 상세 구성

| RTL 영역 | 상세 구성도 | 소스 폴더 |
|---|---|---|
| CORE | [CORE RTL 상세 구성](#core-rtl) | [core](./core/) |
| SYSTEM | [SYSTEM RTL 상세 구성](#system-rtl) | [system](./system/) |
| COMMUNICATION | [COMMUNICATION RTL 상세 구성](#communication-rtl) | [communication](./communication/) |
| PERIPHERAL | [PERIPHERAL RTL 상세 구성](#peripheral-rtl) | [peripheral](./peripheral/) |
| TOP | [TOP RTL 상세 구성](#top-rtl) | [top](./top/) |

[목차로 이동](#2-목차)

---

<a id="directory-structure"></a>

## 6. RTL 폴더 구조

### 6.1. 전체 프로젝트 구조

```text
FACT/
|
+-- README.md
|
+-- docs/
|
+-- rtl/
|
+-- simulation/
|
+-- quartus/
|
+-- test_results/
|
+-- development_log/
|
+-- presentation/
|
+-- cadence/
|
+-- images/
|
+-- references/
```

### 6.2. RTL 상세 폴더 구조

```text
rtl/
|
+-- README.md
|
+-- core/
|   +-- README.md
|   +-- FACT_ALU.v
|   +-- FACT_REG.v
|
+-- system/
|   +-- README.md
|   +-- FACT_FSM.v
|   +-- FACT_CMD_CTRL.v
|
+-- communication/
|   +-- README.md
|   +-- FACT_UART_TX.v
|   +-- FACT_UART_RX.v
|   +-- FACT_STATUS_TX.v
|
+-- peripheral/
|   +-- README.md
|   +-- FACT_INPUT_CTRL.v
|   +-- FACT_TIMER.v
|   +-- FACT_SEG_CTRL.v
|   +-- FACT_STEP_MOTOR.v
|   +-- FACT_PIEZO_CTRL.v
|   +-- FACT_LCD_CTRL.v
|   +-- FACT_LED_CTRL.v
|
+-- top/
    +-- README.md
    +-- FACT_TOP.v
```

위 구조는 V1.0 개발 목표 구조이며,
실제 파일 생성 및 구현 상태는 개발 진행 현황에서 관리한다.

### 6.3. 폴더별 역할

| No. | 폴더 | 주요 역할 | 담당 |
|---:|---|---|---|
| 1 | [core](./core/) | 연산 및 데이터 저장 | A |
| 2 | [system](./system/) | 상태 및 명령 제어 | A |
| 3 | [communication](./communication/) | UART 통신 | A |
| 4 | [peripheral](./peripheral/) | 주변장치 및 I/O 제어 | B |
| 5 | [top](./top/) | 전체 RTL 통합 | A / 공동 검증 |

### 6.4. RTL 파일 수량

| 구분 | 필수 RTL | 선택 RTL | 합계 |
|---|---:|---:|---:|
| CORE | 2 | 0 | 2 |
| SYSTEM | 2 | 0 | 2 |
| COMMUNICATION | 3 | 0 | 3 |
| PERIPHERAL | 6 | 1 | 7 |
| TOP | 1 | 0 | 1 |
| **Total** | **14** | **1** | **15** |

Testbench, FPGA 테스트용 TOP, Pin Assignment 및
Timing Constraint 파일은 별도 폴더에서 관리한다.

[목차로 이동](#2-목차)

---

<a id="developer-assignment"></a>

## 7. 개발자별 업무 분장

### 7.1. 개발자 A/B 전체 업무 분장

```mermaid
flowchart TD
    FACT["F.A.C.T. V1.0"]

    FACT --> A["Developer A<br/>System Core and Communication"]
    FACT --> B["Developer B<br/>Peripheral and I/O Control"]

    A --> CORE["CORE RTL"]
    A --> SYSTEM["SYSTEM RTL"]
    A --> COMM["COMMUNICATION RTL"]

    B --> PERI["PERIPHERAL RTL"]

    CORE --> TOP["FACT_TOP.v"]
    SYSTEM --> TOP
    COMM --> TOP
    PERI --> TOP

    TOP --> SIM["Integrated Simulation"]
    SIM --> FPGA["FPGA Board Test"]
    FPGA --> FINAL["Final Acceptance Test"]
    FINAL --> RELEASE["F.A.C.T. V1.0 RELEASE"]

    classDef devA fill:#DBEAFE,stroke:#2563EB,color:#000000
    classDef devB fill:#DCFCE7,stroke:#16A34A,color:#000000
    classDef shared fill:#FEF3C7,stroke:#D97706,color:#000000

    class A,CORE,SYSTEM,COMM devA
    class B,PERI devB
    class FACT,TOP,SIM,FPGA,FINAL,RELEASE shared
```

<details>
<summary><b>7.2. Developer A — 상세 업무</b></summary>

### 담당 영역

System Core & Communication

| No. | RTL Module | 기능 |
|---:|---|---|
| 1 | FACT_ALU.v | 생산 수량 연산 |
| 2 | FACT_REG.v | 생산 정보 저장 |
| 3 | FACT_FSM.v | 시스템 상태 제어 |
| 4 | FACT_CMD_CTRL.v | 시스템 명령 처리 |
| 5 | FACT_UART_TX.v | UART 송신 |
| 6 | FACT_UART_RX.v | UART 수신 |
| 7 | FACT_STATUS_TX.v | 상태 정보 송신 |
| 8 | FACT_TOP.v | 전체 RTL 통합 |

### 추가 담당 업무

- 담당 RTL Module Testbench 작성
- ModelSim 단위 검증
- Quartus Compilation
- HBE-Combo III 1호기 검증
- 통합 Quartus Project 구성
- FACT.qpf 관리
- FACT.qsf 관리
- FACT.sdc 관리
- 통합 RTL 오류 분석
- GitHub 소스 및 결과 등록

</details>

<details>
<summary><b>7.3. Developer B — 상세 업무</b></summary>

### 담당 영역

Peripheral & I/O Control

| No. | RTL Module | 기능 |
|---:|---|---|
| 1 | FACT_INPUT_CTRL.v | 버튼 및 스위치 입력 |
| 2 | FACT_TIMER.v | Clock Enable 생성 |
| 3 | FACT_SEG_CTRL.v | 7-Segment 제어 |
| 4 | FACT_STEP_MOTOR.v | Step Motor 제어 |
| 5 | FACT_PIEZO_CTRL.v | PIEZO 알림 제어 |
| 6 | FACT_LCD_CTRL.v | LCD/VFD 제어 |
| 7 | FACT_LED_CTRL.v | LED 상태 표시(선택) |

### 추가 담당 업무

- 담당 RTL Module Testbench 작성
- ModelSim 단위 검증
- Quartus Compilation
- HBE-Combo III 2호기 검증
- 주변장치 통합 검증
- TB_FACT_TOP.v 작성
- 통합 Testbench 검증
- GitHub 소스 및 결과 등록

</details>

<details>
<summary><b>7.4. 공동 개발 업무</b></summary>

- 공통 RTL 인터페이스 검토 및 확정
- 공통 Clock 및 RESET 기준 확정
- FPGA Device 확인
- Pin Assignment 검토
- RTL Coding Standard 검토
- 전체 RTL 통합 Simulation
- 두 FPGA Board 통합 검증
- 오류 분석 및 Regression Test
- 최종 요구사항 검증
- 최종 발표 및 시연
- F.A.C.T. V1.0 Release 승인

</details>

[목차로 이동](#2-목차)

---

<a id="core-rtl"></a>

## 8. CORE RTL

| 항목 | 내용 |
|---|---|
| Directory | rtl/core |
| Developer | A |
| Design Type | Combinational / Sequential Logic |
| Module Count | 2 |
| Source Directory | [CORE RTL](./core/) |

<details>
<summary><b>LEVEL 2 — CORE RTL 상세 구성도</b></summary>

```mermaid
flowchart LR
    REG["FACT_REG"]
    ALU["FACT_ALU"]
    FSM["FACT_FSM"]

    REG -->|"current_count"| ALU
    REG -->|"target_count"| ALU

    ALU -->|"next_count"| REG
    ALU -->|"target_valid"| FSM
    ALU -->|"target_reached"| FSM
    ALU -->|"next_reached"| FSM

    FSM -->|"count_update_en"| REG
    FSM -->|"config_en"| REG
```

</details>

### 8.1. Module List

| RTL File | 주요 기능 | 설계 유형 |
|---|---|---|
| FACT_ALU.v | 생산 수량 증가 및 비교 | Combinational |
| FACT_REG.v | 생산 수량 및 설정 저장 | Sequential |

<details>
<summary><b>FACT_ALU.v — 상세 기능</b></summary>

- 현재 생산 수량 증가
- 다음 생산 수량 계산
- 목표 수량 유효성 확인
- 현재 생산 수량과 목표 수량 비교
- 다음 생산 수량의 목표 도달 확인
- 최대 생산 수량 초과 방지
- Saturation Logic 적용
- Overflow 상태 출력

생산 수량은 4-bit 데이터로 관리한다.

| 구분 | 범위 |
|---|---|
| Current Count | 0~15 |
| Target Count | 1~15 |
| Invalid Target | 0 |
| Maximum Count | 15 |

</details>

<details>
<summary><b>FACT_REG.v — 상세 기능</b></summary>

- 현재 생산 수량 저장
- 목표 생산 수량 저장
- Motor Direction 설정 저장
- Count Update Enable 처리
- Configuration Enable 처리
- Hardware RESET 처리
- Logical RESET 처리
- 기존 데이터 유지

</details>

[목차로 이동](#2-목차)

---

<a id="system-rtl"></a>

## 9. SYSTEM RTL

| 항목 | 내용 |
|---|---|
| Directory | rtl/system |
| Developer | A |
| Design Type | FSM / Command Control |
| Module Count | 2 |
| Source Directory | [SYSTEM RTL](./system/) |

<details>
<summary><b>LEVEL 2 — SYSTEM RTL 상세 구성도</b></summary>

```mermaid
flowchart LR
    INPUT["FACT_INPUT_CTRL"]
    RX["FACT_UART_RX"]
    CMD["FACT_CMD_CTRL"]
    FSM["FACT_FSM"]
    ALU["FACT_ALU"]
    REG["FACT_REG"]
    PERI["Peripheral Control"]
    STATUS["FACT_STATUS_TX"]

    INPUT --> CMD
    RX --> CMD

    CMD -->|"START / STOP / RESET"| FSM
    CMD -->|"PRODUCT / ERROR"| FSM
    CMD -->|"Direction Setting"| REG
    CMD -->|"Status Request"| STATUS

    ALU -->|"Comparison Flags"| FSM

    FSM -->|"Register Enable"| REG
    FSM -->|"System State / Motor Enable"| PERI
    FSM -->|"Done / Error Event"| PERI
```

</details>

### 9.1. Module List

| RTL File | 주요 기능 |
|---|---|
| FACT_FSM.v | 생산 공정 상태 제어 |
| FACT_CMD_CTRL.v | 버튼 및 UART 명령 처리 |

<details>
<summary><b>FACT_FSM.v — 상세 기능</b></summary>

- IDLE 상태 제어
- RUN 상태 제어
- STOP 상태 제어
- DONE 상태 제어
- ERROR 상태 제어
- 생산 시작 및 정지
- 생산 재시작
- 목표 수량 도달 처리
- 오류 발생 처리
- Motor Enable 제어
- Register Update Enable 제어
- 생산 완료 이벤트 생성
- 오류 이벤트 생성
- RESET 처리

</details>

<details>
<summary><b>FACT_CMD_CTRL.v — 상세 기능</b></summary>

- 버튼 입력 명령 처리
- UART 수신 명령 처리
- START 명령 생성
- STOP 명령 생성
- RESET 명령 생성
- PRODUCT 명령 생성
- ERROR 명령 생성
- Motor Direction 설정
- Status Request 생성
- 미지원 UART 명령 무시
- 동일 종류의 동시 명령 통합

서로 다른 명령이 동시에 발생하는 경우
최종 처리 우선순위는 FACT_FSM에서 관리한다.

</details>

[목차로 이동](#2-목차)

---

<a id="communication-rtl"></a>

## 10. COMMUNICATION RTL

| 항목 | 내용 |
|---|---|
| Directory | rtl/communication |
| Developer | A |
| Design Type | UART / Serial Communication |
| Module Count | 3 |
| Source Directory | [COMMUNICATION RTL](./communication/) |

<details>
<summary><b>LEVEL 2 — COMMUNICATION RTL 상세 구성도</b></summary>

```mermaid
flowchart LR
    PC["PC Serial Terminal"]

    RX["FACT_UART_RX"]
    CMD["FACT_CMD_CTRL"]
    CORE["System Core"]
    STATUS["FACT_STATUS_TX"]
    TX["FACT_UART_TX"]

    PC -->|"Serial RX"| RX
    RX -->|"rx_data / rx_valid"| CMD
    CMD -->|"Control Command"| CORE
    CMD -->|"status_req"| STATUS

    CORE -->|"System Status"| STATUS
    STATUS -->|"tx_data / tx_start"| TX
    TX -->|"tx_busy / tx_done"| STATUS
    TX -->|"Serial TX"| PC
```

</details>

### 10.1. Module List

| RTL File | 주요 기능 |
|---|---|
| FACT_UART_TX.v | UART 데이터 송신 |
| FACT_UART_RX.v | UART 데이터 수신 |
| FACT_STATUS_TX.v | 시스템 상태 문자열 송신 |

<details>
<summary><b>FACT_UART_TX.v — 상세 기능</b></summary>

- 8-bit Parallel Data 입력
- Serial Data 변환
- Start Bit 생성
- Data Bit 송신
- Stop Bit 생성
- TX Busy 상태 출력
- TX Done 이벤트 출력
- RESET 시 TXD Idle 상태 유지

</details>

<details>
<summary><b>FACT_UART_RX.v — 상세 기능</b></summary>

- Serial Data 수신
- 비동기 입력 동기화
- Start Bit 검출
- Data Bit Sampling
- Stop Bit 검증
- Parallel Data 변환
- RX Valid 이벤트 출력
- RX Busy 상태 출력
- Framing Error 검출

</details>

<details>
<summary><b>FACT_STATUS_TX.v — 상세 기능</b></summary>

- 시스템 상태 정보 수집
- 현재 생산 수량 수집
- 목표 생산 수량 수집
- Motor Direction 정보 수집
- ASCII 문자열 생성
- UART TX Module 연동
- 상태 정보 Snapshot 저장
- 문자열 순차 송신
- 송신 완료 및 Busy 상태 관리

</details>

### 10.2. UART 통신 설정안

| Parameter | Value |
|---|---|
| Baud Rate | 9600 bps |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1 |
| Flow Control | None |
| Bit Order | LSB First |

실제 Clock 주파수 및 UART 통신 설정은
개발자 공동 검토와 보드 테스트를 통해 확정한다.

### 10.3. UART 명령 정의안

| Command | ASCII HEX | Function |
|---|---|---|
| S | 0x53 | START |
| P | 0x50 | STOP |
| R | 0x52 | RESET |
| C | 0x43 | PRODUCT COUNT |
| F | 0x46 | FORWARD |
| B | 0x42 | BACKWARD |
| Q | 0x51 | STATUS QUERY |

### 10.4. UART 상태 정보 출력 예시

```text
STATE=IDLE,CNT=00,TGT=05,DIR=F
STATE=RUN,CNT=01,TGT=05,DIR=F
STATE=RUN,CNT=02,TGT=05,DIR=F
STATE=STOP,CNT=02,TGT=05,DIR=F
STATE=RUN,CNT=03,TGT=05,DIR=F
STATE=RUN,CNT=04,TGT=05,DIR=F
STATE=DONE,CNT=05,TGT=05,DIR=F
```

위 문자열은 각 상태에서 Q 명령으로 조회한 경우의 예시이다.

각 상태 정보는 CR/LF로 종료하는 방식을 적용할 예정이다.

UART 명령과 상태 문자열의 최종 형식은
FACT_09 인터페이스 정의서를 기준으로 공동 확정한다.

[목차로 이동](#2-목차)

---

<a id="peripheral-rtl"></a>

## 11. PERIPHERAL RTL

| 항목 | 내용 |
|---|---|
| Directory | rtl/peripheral |
| Developer | B |
| Design Type | Peripheral / I/O Control |
| Module Count | 7 |
| Source Directory | [PERIPHERAL RTL](./peripheral/) |

<details>
<summary><b>LEVEL 2 — PERIPHERAL RTL 상세 구성도</b></summary>

```mermaid
flowchart TD
    CLK["System CLK"]
    KEY["Board Button"]
    SW["BUS Switch"]

    TIMER["FACT_TIMER"]
    INPUT["FACT_INPUT_CTRL"]
    SYSTEM["System Core"]

    SEG["FACT_SEG_CTRL"]
    MOTOR["FACT_STEP_MOTOR"]
    PIEZO["FACT_PIEZO_CTRL"]
    LCD["FACT_LCD_CTRL"]
    LED["FACT_LED_CTRL"]

    CLK --> TIMER

    KEY --> INPUT
    SW --> INPUT

    TIMER -->|"debounce_en"| INPUT
    INPUT --> SYSTEM

    TIMER -->|"scan_en"| SEG
    TIMER -->|"motor_step_en"| MOTOR
    TIMER -->|"piezo_tick_en"| PIEZO
    TIMER -->|"lcd_tick_en"| LCD

    SYSTEM --> SEG
    SYSTEM --> MOTOR
    SYSTEM --> PIEZO
    SYSTEM --> LCD
    SYSTEM --> LED

    SEG --> SEG_HW["7-Segment"]
    MOTOR --> MOTOR_HW["Step Motor"]
    PIEZO --> PIEZO_HW["PIEZO"]
    LCD --> LCD_HW["LCD / VFD"]
    LED --> LED_HW["LED"]
```

</details>

### 11.1. Module List

| RTL File | 주요 기능 | Priority |
|---|---|---|
| FACT_INPUT_CTRL.v | 버튼 및 스위치 입력 | Required |
| FACT_TIMER.v | Clock Enable 생성 | Required |
| FACT_SEG_CTRL.v | 7-Segment 제어 | Required |
| FACT_STEP_MOTOR.v | Step Motor 제어 | Required |
| FACT_PIEZO_CTRL.v | PIEZO 알림 | Required |
| FACT_LCD_CTRL.v | LCD/VFD 표시 | Required |
| FACT_LED_CTRL.v | LED 상태 표시 | Optional |

<details>
<summary><b>FACT_INPUT_CTRL.v — 상세 기능</b></summary>

- 버튼 입력 동기화
- 버튼 Debouncing
- 버튼 Edge Detection
- START 입력 처리
- STOP 입력 처리
- PRODUCT 입력 처리
- ERROR 입력 처리
- RESET 입력 처리
- BUS Switch 입력 처리
- 목표 생산 수량 설정
- Motor Direction 설정
- 버튼 장시간 입력에 대한 중복 이벤트 방지

</details>

<details>
<summary><b>FACT_TIMER.v — 상세 기능</b></summary>

- 공통 System Clock 기반 Counter 구현
- Debounce Enable 생성
- 7-Segment Scan Enable 생성
- Step Motor Step Enable 생성
- PIEZO Tick Enable 생성
- LCD Tick Enable 생성
- Clock Enable 기반 주변장치 제어

실제 Clock 주파수에 따라 각 Enable의
분주 Parameter를 설정한다.

</details>

<details>
<summary><b>FACT_SEG_CTRL.v — 상세 기능</b></summary>

- 8자리 7-Segment 제어
- 현재 생산 수량 표시
- 목표 생산 수량 표시
- Decimal Digit 변환
- Dynamic Scan
- Segment Decoder
- Ghosting 방지

표시 예시:

```text
+-------------------+
| 0 0 0 3  0 0 1 0 |
+-------------------+
  Current   Target
```

</details>

<details>
<summary><b>FACT_STEP_MOTOR.v — 상세 기능</b></summary>

- Step Motor 정방향 회전
- Step Motor 역방향 회전
- Step Motor 정지
- Half-Step Sequence
- Motor Enable 제어
- Motor Direction 제어
- 생산 완료 시 정지
- 오류 발생 시 정지

실제 회전 방향과 정지 시 출력값은
HBE-Combo III 보드 검증을 통해 확정한다.

</details>

<details>
<summary><b>FACT_PIEZO_CTRL.v — 상세 기능</b></summary>

- 생산 완료 알림음 생성
- 오류 발생 알림음 생성
- 알림 주파수 제어
- 알림 지속시간 제어
- RESET 시 알림 종료
- 완료 및 오류 이벤트 처리

</details>

<details>
<summary><b>FACT_LCD_CTRL.v — 상세 기능</b></summary>

- LCD/VFD 초기화
- 시스템 상태 표시
- 현재 생산 수량 표시
- 목표 생산 수량 표시
- 표시 데이터 갱신
- LCD Enable 제어
- LCD Register Select 제어
- LCD Write Timing 제어

표시 예시:

```text
+----------------+
| FACT RUNNING   |
| CNT:03 TGT:10  |
+----------------+
```

실제 LCD/VFD 표시 규격과 초기화 Timing은
보드 사양에 맞게 확정한다.

</details>

<details>
<summary><b>FACT_LED_CTRL.v — 상세 기능</b></summary>

- IDLE 상태 표시
- RUN 상태 표시
- STOP 상태 표시
- DONE 상태 표시
- ERROR 상태 표시
- Motor Enable 표시
- Motor Direction 표시

LED 제어는 V1.0 선택 기능으로 관리한다.

</details>

[목차로 이동](#2-목차)

---

<a id="top-rtl"></a>

## 12. TOP RTL

| 항목 | 내용 |
|---|---|
| Directory | rtl/top |
| Developer | A |
| Verification | Developer A / B |
| Design Type | RTL Module Integration |
| Module Count | 1 |
| Source Directory | [TOP RTL](./top/) |

<details>
<summary><b>LEVEL 2 — TOP RTL 상세 구성도</b></summary>

```mermaid
flowchart TD
    TOP["FACT_TOP.v"]

    TOP --> CORE["CORE"]
    TOP --> SYSTEM["SYSTEM"]
    TOP --> COMM["COMMUNICATION"]
    TOP --> PERI["PERIPHERAL"]

    CORE --> ALU["u_alu"]
    CORE --> REG["u_reg"]

    SYSTEM --> FSM["u_fsm"]
    SYSTEM --> CMD["u_cmd_ctrl"]

    COMM --> RX["u_uart_rx"]
    COMM --> TX["u_uart_tx"]
    COMM --> STATUS["u_status_tx"]

    PERI --> INPUT["u_input_ctrl"]
    PERI --> TIMER["u_timer"]
    PERI --> SEG["u_seg_ctrl"]
    PERI --> MOTOR["u_step_motor"]
    PERI --> PIEZO["u_piezo_ctrl"]
    PERI --> LCD["u_lcd_ctrl"]
    PERI --> LED["u_led_ctrl<br/>Optional"]
```

</details>

### 12.1. FACT_TOP 주요 기능

- 전체 하위 RTL Module Instance 구성
- System Clock 연결
- Hardware RESET 연결
- 버튼 및 스위치 입력 연결
- 생산 수량 관리 신호 연결
- FSM 상태 제어 신호 연결
- UART RX/TX 연결
- 7-Segment 출력 연결
- Step Motor 출력 연결
- PIEZO 출력 연결
- LCD/VFD 출력 연결
- LED 출력 연결
- FPGA 외부 I/O 연결

### 12.2. 통합 설계 원칙

FACT_TOP에서는 각 하위 Module의 기능을
중복 구현하지 않는 것을 기본 원칙으로 한다.

주요 역할은 Module Instance 구성,
내부 신호 연결 및 외부 I/O 연결이다.

필요한 물리적 입력 변환 및 출력 극성 처리는
확정된 보드 인터페이스에 따라 구성한다.

[목차로 이동](#2-목차)

---

<a id="data-flow"></a>

## 13. 시스템 데이터 흐름

### 13.1. 전체 시스템 기능 연결도

```mermaid
flowchart TD
    KEY["Board Button"]
    SW["BUS Switch"]
    PC["PC Serial Terminal"]

    INPUT["FACT_INPUT_CTRL"]
    RX["FACT_UART_RX"]
    CMD["FACT_CMD_CTRL"]

    ALU["FACT_ALU"]
    REG["FACT_REG"]
    FSM["FACT_FSM"]

    STATUS["FACT_STATUS_TX"]
    TX["FACT_UART_TX"]

    SEG["FACT_SEG_CTRL"]
    MOTOR["FACT_STEP_MOTOR"]
    PIEZO["FACT_PIEZO_CTRL"]
    LCD["FACT_LCD_CTRL"]
    LED["FACT_LED_CTRL"]

    KEY --> INPUT
    SW --> INPUT

    PC --> RX
    RX --> CMD
    INPUT --> CMD

    INPUT -->|"Target Value"| REG
    CMD -->|"Direction Setting"| REG
    CMD -->|"Logical RESET"| REG

    CMD --> FSM

    REG --> ALU
    ALU --> REG
    ALU --> FSM
    FSM --> REG

    REG --> SEG
    REG --> LCD
    REG --> MOTOR
    REG --> LED
    REG --> STATUS

    FSM --> MOTOR
    FSM --> PIEZO
    FSM --> LCD
    FSM --> LED
    FSM --> STATUS

    CMD -->|"Status Request"| STATUS
    CMD -->|"Logical RESET"| PIEZO

    STATUS --> TX
    TX --> PC

    classDef devA fill:#DBEAFE,stroke:#2563EB,color:#000000
    classDef devB fill:#DCFCE7,stroke:#16A34A,color:#000000

    class RX,CMD,ALU,REG,FSM,STATUS,TX devA
    class INPUT,SEG,MOTOR,PIEZO,LCD,LED devB
```

위 구성도는 주요 기능 및 데이터 흐름을 나타낸다.
Clock, Hardware RESET 및 일부 Handshake 신호는
가독성을 위해 생략하였다.

### 13.2. 정상 생산 공정 흐름

```mermaid
flowchart TD
    A["Hardware RESET"]
    B["IDLE"]
    C["Target Count Setting"]
    D["START"]
    E["RUN"]
    F["Product Detection"]
    G["Current Count + 1"]
    H{"Target Reached?"}
    I["DONE"]
    J["Motor STOP"]
    K["PIEZO Alarm"]
    L["Display Update"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H

    H -->|"No"| E
    H -->|"Yes"| I

    I --> J
    I --> K
    I --> L
```

정상 생산 시 현재 생산 수량이 목표 수량에 도달하면
DONE 상태로 전환하고 Step Motor를 정지한다.

STOP 및 ERROR 명령은 별도의 상태 제어 규칙에 따라 처리한다.

[목차로 이동](#2-목차)

---

<a id="system-state"></a>

## 14. 시스템 상태 정의

### 14.1. FSM State Table

| State | Encoding | Motor Enable | Count Enable | Description |
|---|---|---:|---|---|
| IDLE | 3'b000 | 0 | Disabled | 생산 대기 |
| RUN | 3'b001 | 1 | Conditional | 생산 진행 |
| STOP | 3'b010 | 0 | Disabled | 생산 일시 정지 |
| DONE | 3'b011 | 0 | Disabled | 생산 완료 |
| ERROR | 3'b100 | 0 | Disabled | 오류 발생 |

RUN 상태에서는 유효한 제품 감지 이벤트가 발생하고
다른 우선순위 명령이 없는 경우에만 생산 수량을 증가시킨다.

### 14.2. FSM State Diagram

```mermaid
stateDiagram-v2
    [*] --> IDLE

    IDLE --> RUN : Valid START
    RUN --> STOP : STOP
    STOP --> RUN : Valid START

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

### 14.3. 명령 처리 우선순위

| Priority | Command |
|---:|---|
| 1 | Hardware RESET |
| 2 | Logical RESET |
| 3 | ERROR |
| 4 | STOP |
| 5 | PRODUCT / Target Reached |
| 6 | START |
| 7 | HOLD |

### 14.4. 상태 제어 기본 원칙

- 목표 생산 수량은 IDLE 상태에서 설정한다.
- 목표 생산 수량 0은 유효하지 않은 설정으로 처리한다.
- 생산 수량은 RUN 상태에서만 증가한다.
- STOP 상태에서는 기존 생산 수량을 유지한다.
- STOP 상태에서 유효한 START 명령으로 생산을 재개한다.
- 목표 생산 수량에 도달하면 DONE 상태로 전환한다.
- DONE 상태에서는 추가 생산 수량 증가를 차단한다.
- ERROR 상태에서는 Step Motor를 정지한다.
- DONE 및 ERROR 상태에서는 RESET 이후 새로운 생산을 시작한다.
- 생산 완료 및 오류 이벤트는 상태 진입 시 생성한다.

세부 동시 입력 처리 및 상태 전이 조건은
FACT_09 인터페이스 정의서를 기준으로 확정한다.

[목차로 이동](#2-목차)

---

<a id="common-interface"></a>

## 15. 공통 RTL 인터페이스

### 15.1. 공통 Clock 및 RESET

| Signal | Width | Type | Description |
|---|---:|---|---|
| CLK | 1 | Clock | System Clock |
| RESETN | 1 | Active Low | Hardware RESET |
| cmd_reset | 1 | Pulse | Logical RESET |

### 15.2. Developer B to Developer A

| Signal | Width | Type | Description |
|---|---:|---|---|
| start_pulse | 1 | Pulse | 생산 시작 |
| stop_pulse | 1 | Pulse | 생산 정지 |
| reset_pulse | 1 | Pulse | 논리 RESET 요청 |
| product_pulse | 1 | Pulse | 제품 감지 |
| error_event | 1 | Pulse | 오류 발생 |
| target_value | 4 | Level | 목표 생산 수량 |
| motor_dir_req | 1 | Level | Motor 방향 설정 요청 |

### 15.3. Developer A to Developer B

| Signal | Width | Type | Description |
|---|---:|---|---|
| current_count | 4 | Level | 현재 생산 수량 |
| target_count | 4 | Level | 목표 생산 수량 |
| system_state | 3 | Level | 시스템 상태 |
| motor_enable | 1 | Level | Motor 동작 허용 |
| motor_dir | 1 | Level | Motor 회전 방향 |
| done_pulse | 1 | Pulse | 생산 완료 이벤트 |
| error_pulse | 1 | Pulse | 오류 이벤트 |
| cmd_reset | 1 | Pulse | 논리 RESET |

### 15.4. 공통 인터페이스 적용 원칙

- Pulse 신호는 기본적으로 1 System Clock 동안 유지한다.
- Level 신호는 변경 조건이 발생할 때까지 유지한다.
- 비동기 외부 입력은 동기화 후 사용한다.
- 다중 비트 Switch 입력은 안정된 값을 사용한다.
- Module 간 인터페이스 변경 시 개발자 A/B가 공동 검토한다.
- 상세 Port 정의는 FACT_09를 기준으로 관리한다.

[목차로 이동](#2-목차)

---

<a id="design-standard"></a>

## 16. RTL 설계 표준

| 항목 | 적용 기준 |
|---|---|
| HDL Language | Verilog-2001 |
| Source Extension | .v |
| Module Naming | FACT_MODULE_NAME |
| Testbench Naming | TB_FACT_MODULE_NAME |
| Instance Naming | u_module_name |
| Clock Signal | CLK |
| Hardware RESET | RESETN |
| RESET Polarity | Active Low |
| Sequential Logic | Non-blocking Assignment |
| Combinational Logic | Blocking Assignment |
| Module Connection | Named Port Mapping |
| Clock Control | Clock Enable |
| Production Count | 4-bit |
| System State | 3-bit |
| Version Management | GitHub |

### 16.1. RTL File Header 예시

```verilog
/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_MODULE_NAME.v
 * Version     : V1.0
 * Developer   : Developer A or Developer B
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 *
 * Description :
 * Module Function Description
 *
 * Status      : DRAFT
 *
 * Revision History
 * V1.0 : Initial RTL Design
 * ========================================================= */
```

### 16.2. Sequential Logic 작성 예시

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
        data_reg <= 4'd0;
    else if (update_en)
        data_reg <= data_in;
end
```

### 16.3. Combinational Logic 작성 예시

```verilog
always @(*)
begin
    data_out = data_a + data_b;
end
```

### 16.4. RTL 설계 기본 원칙

- Module별 독립적인 기능 구현
- 하나의 신호에 대한 Multiple Driver 방지
- 의도하지 않은 Latch 발생 방지
- 불필요한 Gated Clock 사용 금지
- Clock Enable 기반 순차회로 설계
- 명확한 RESET 초기값 적용
- Named Port Mapping 적용
- Verilog-2001 문법 호환성 유지
- 합성용 RTL과 Testbench 분리
- FPGA 실제 Clock에 맞는 Parameter 적용

상세 RTL 설계 규칙은 FACT_10을 기준으로 한다.

[목차로 이동](#2-목차)

---

<a id="verification-process"></a>

## 17. RTL 개발 및 검증 절차

### 17.1. 전체 개발 절차

```mermaid
flowchart TD
    A["RTL Interface Review"]
    B["RTL Source Design"]
    C["Code Review"]
    D["Testbench Design"]
    E["ModelSim Simulation"]
    F{"Simulation PASS?"}
    G["Quartus Compilation"]
    H{"Compilation and Timing PASS?"}
    I["FPGA Download"]
    J["Actual Board Test"]
    K{"Board Test PASS?"}
    L["Test Result Documentation"]
    M["GitHub Registration"]
    N["Module COMPLETE"]
    X["Error Analysis and RTL Modification"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F

    F -->|"Yes"| G
    F -->|"No"| X

    G --> H
    H -->|"Yes"| I
    H -->|"No"| X

    I --> J
    J --> K

    K -->|"Yes"| L
    K -->|"No"| X

    X --> B

    L --> M
    M --> N
```

### 17.2. 검증 단계

| Level | Verification | Tool |
|---:|---|---|
| 1 | RTL Code Review | Manual Review |
| 2 | RTL Compilation | Quartus |
| 3 | Functional Simulation | ModelSim |
| 4 | Actual Board Test | HBE-Combo III |
| 5 | System Integration Test | ModelSim / FPGA |

단위 개발 과정에서는 필요에 따라 Compilation과
Simulation의 수행 순서를 조정할 수 있다.

### 17.3. 검증 관리

- 각 RTL Module에 대응하는 Testbench 작성
- 정상 입력 및 경계값 검증
- Hardware RESET 및 Logical RESET 검증
- 오류 조건 및 동시 입력 검증
- Simulation 결과 기록
- Quartus Compilation 결과 기록
- FPGA Timing 분석
- 실제 FPGA Board 테스트 결과 기록
- 오류 수정 후 Regression Test 수행

상세 검증 항목과 PASS 기준은 FACT_11을 기준으로 한다.

[목차로 이동](#2-목차)

---

<a id="development-environment"></a>

## 18. 개발자별 독립 개발환경

```mermaid
flowchart TD
    GIT["GitHub<br/>FACT Repository / main"]

    GIT <-->|"Git Pull / Push"| A["Developer A<br/>Local Repository"]
    GIT <-->|"Git Pull / Push"| B["Developer B<br/>Local Repository"]

    A --> QA["Quartus<br/>FACT_CORE_TEST"]
    A --> SA["ModelSim<br/>Core Simulation"]

    B --> QB["Quartus<br/>FACT_PERIPHERAL_TEST"]
    B --> SB["ModelSim<br/>Peripheral Simulation"]

    QA --> BA["HBE-Combo III<br/>Board 1"]
    QB --> BB["HBE-Combo III<br/>Board 2"]

    SA --> INT["FACT_TOP Integration"]
    SB --> INT
    BA --> INT
    BB --> INT

    INT --> FINAL["Integrated Verification"]
```

### 18.1. Developer A 환경

| 항목 | 설정 |
|---|---|
| Quartus Project | FACT_CORE_TEST |
| Test TOP | FACT_CORE_TEST_TOP |
| FPGA Board | HBE-Combo III Board 1 |
| Development Area | Core / System / Communication |
| Simulation | Independent ModelSim |

### 18.2. Developer B 환경

| 항목 | 설정 |
|---|---|
| Quartus Project | FACT_PERIPHERAL_TEST |
| Test TOP | FACT_PERIPHERAL_TEST_TOP |
| FPGA Board | HBE-Combo III Board 2 |
| Development Area | Peripheral |
| Simulation | Independent ModelSim |

### 18.3. 통합 개발환경

| 항목 | 설정 |
|---|---|
| Quartus Project | FACT |
| Top-Level Entity | FACT_TOP |
| Integration Testbench | TB_FACT_TOP |
| Integration Owner | Developer A |
| Testbench Owner | Developer B |
| Verification | Developer A / B |

[목차로 이동](#2-목차)

---

<a id="development-schedule"></a>

## 19. RTL 개발 일정

### 19.1. 개발자 A 작업 일정안

| Day | Date | Developer A |
|---|---|---|
| DAY 0 | 2026.12.06 | RTL 폴더 및 소스 초안 작성 |
| DAY 1 | 2026.12.07 | 개발환경 및 인터페이스 검토 |
| DAY 2 | 2026.12.08 | FACT_ALU / FACT_REG |
| DAY 3 | 2026.12.09 | FACT_FSM |
| DAY 4 | 2026.12.10 | FACT_UART_TX |
| DAY 5 | 2026.12.11 | FACT_UART_RX |
| DAY 6 | 2026.12.12 | FACT_CMD_CTRL / FACT_STATUS_TX |
| REST | 2026.12.13 | 휴식 |
| DAY 7 | 2026.12.14 | FACT_TOP 통합 |
| DAY 8 | 2026.12.15 | FPGA 통합 검증 |
| DAY 9 | 2026.12.16 | 오류 수정 및 Regression Test |
| DAY 10 | 2026.12.17 | 최종 검증 및 발표 준비 |

### 19.2. Developer A Gantt Chart

```mermaid
gantt
    title FACT V1.0 Developer A RTL Schedule
    dateFormat YYYY-MM-DD
    axisFormat %m/%d

    section Preparation
    RTL Source Preparation :a0, 2026-12-06, 1d
    Environment Setup      :a1, 2026-12-07, 1d

    section Core
    FACT_ALU               :a2, 2026-12-08, 1d
    FACT_REG               :a3, 2026-12-08, 1d

    section System
    FACT_FSM               :crit, a4, 2026-12-09, 1d

    section Communication
    FACT_UART_TX           :a5, 2026-12-10, 1d
    FACT_UART_RX           :a6, 2026-12-11, 1d
    FACT_CMD_CTRL          :a7, 2026-12-12, 1d
    FACT_STATUS_TX         :a8, 2026-12-12, 1d

    section Rest
    Rest Day               :rest, 2026-12-13, 1d

    section Integration
    FACT_TOP Integration   :crit, a9, 2026-12-14, 1d
    FPGA Integration Test  :crit, a10, 2026-12-15, 1d
    Debug and Regression   :a11, 2026-12-16, 1d

    section Release
    Final Acceptance       :a12, 2026-12-17, 1d
```

### 19.3. 일정 관리 기준

- 2026년 12월 6일은 사전 준비일로 관리한다.
- 2026년 12월 13일은 개발자 A의 휴식일로 관리한다.
- 실제 개발일 10일을 기준으로 일정을 구성한다.
- 개발자 B의 세부 일정은 공동 협의를 통해 확정한다.
- 전체 통합 일정은 개발자 A/B가 공동으로 확정한다.
- 최종 일정은 FACT_03 및 FACT_08에 반영하여 관리한다.

[목차로 이동](#2-목차)

---

<a id="development-status"></a>

## 20. RTL 개발 진행 현황

### 20.1. 개발 상태 정의

| Status | Description |
|---|---|
| PENDING | 개발 대기 |
| DRAFT | RTL 초안 작성 |
| IN_PROGRESS | 개발 진행 중 |
| COMPILE_PASS | Quartus Compilation 통과 |
| SIM_PASS | ModelSim Simulation 통과 |
| FPGA_PENDING | 실제 FPGA 검증 대기 |
| FPGA_PASS | 실제 FPGA 검증 통과 |
| REVIEW | 검토 진행 중 |
| COMPLETE | 필수 검증 및 등록 완료 |
| FAIL | 검증 실패 |
| BLOCKED | 개발 또는 검증 진행 불가 |
| OPTIONAL | 선택 기능 |

### 20.2. Developer A 진행 현황

| No. | Module | RTL | SIM | FPGA | Status |
|---:|---|---|---|---|---|
| 1 | FACT_ALU | PENDING | PENDING | PENDING | PENDING |
| 2 | FACT_REG | PENDING | PENDING | PENDING | PENDING |
| 3 | FACT_FSM | PENDING | PENDING | PENDING | PENDING |
| 4 | FACT_CMD_CTRL | PENDING | PENDING | PENDING | PENDING |
| 5 | FACT_UART_TX | PENDING | PENDING | PENDING | PENDING |
| 6 | FACT_UART_RX | PENDING | PENDING | PENDING | PENDING |
| 7 | FACT_STATUS_TX | PENDING | PENDING | PENDING | PENDING |
| 8 | FACT_TOP | PENDING | PENDING | PENDING | PENDING |

### 20.3. Developer B 진행 현황

| No. | Module | RTL | SIM | FPGA | Status |
|---:|---|---|---|---|---|
| 1 | FACT_INPUT_CTRL | PENDING | PENDING | PENDING | PENDING |
| 2 | FACT_TIMER | PENDING | PENDING | PENDING | PENDING |
| 3 | FACT_SEG_CTRL | PENDING | PENDING | PENDING | PENDING |
| 4 | FACT_STEP_MOTOR | PENDING | PENDING | PENDING | PENDING |
| 5 | FACT_PIEZO_CTRL | PENDING | PENDING | PENDING | PENDING |
| 6 | FACT_LCD_CTRL | PENDING | PENDING | PENDING | PENDING |
| 7 | FACT_LED_CTRL | PENDING | PENDING | PENDING | OPTIONAL |

### 20.4. 전체 RTL 개발 진행률

| 구분 | 필수 Module | 완료 Module | 진행률 |
|---|---:|---:|---:|
| Developer A | 8 | 0 | 0% |
| Developer B | 6 | 0 | 0% |
| **Total** | **14** | **0** | **0%** |

진행률 계산 기준:

```text
RTL Completion Rate (%)

= Completed Required Modules
  / Total Required Modules
  x 100
```

선택 Module인 FACT_LED_CTRL은
필수 Module 완료율 계산에서 제외한다.

위 진행률은 초기 관리값이며,
실제 검증 결과에 따라 갱신한다.

[목차로 이동](#2-목차)

---

<a id="completion-criteria"></a>

## 21. RTL 개발 완료 기준

각 필수 RTL Module은 다음 조건을 충족해야
COMPLETE 상태로 변경할 수 있다.

- [ ] RTL Source 작성 완료
- [ ] RTL Interface 검토 완료
- [ ] RTL Coding Standard 준수
- [ ] Testbench 작성 완료
- [ ] ModelSim Simulation PASS
- [ ] 필수 Test Case FAIL 0개
- [ ] Quartus Compilation Error 0개
- [ ] 주요 Compilation Warning 검토 완료
- [ ] Timing Requirement 충족
- [ ] Hardware RESET 검증 완료
- [ ] 실제 FPGA Board 검증 완료
- [ ] 테스트 결과 문서 작성 완료
- [ ] 담당 개발자 검토 완료
- [ ] GitHub 등록 완료

RTL 소스 작성 완료만으로는
개발 완료 상태로 처리하지 않는다.

[목차로 이동](#2-목차)

---

<a id="github-management"></a>

## 22. GitHub 소스 관리

### 22.1. GitHub 관리 원칙

- 공통 GitHub Repository 사용
- main Branch 기반 소스 관리
- 개발자별 담당 RTL 파일 관리
- 상대 개발자의 담당 소스 수정 시 사전 협의
- 작업 시작 전 최신 소스 확인
- 작업 완료 후 변경 내용 검토
- 검증 결과 및 개발 이력 등록
- 검증 전 RTL은 DRAFT 상태로 구분
- 통합 RTL은 공동 검토 후 반영

### 22.2. Git 기본 작업 절차

작업 시작 전:

```bash
git status
git pull --rebase origin main
```

작업 완료 후:

```bash
git status
git diff
```

변경된 담당 파일을 선택하여 등록한다.

예시:

```bash
git add rtl/core/FACT_ALU.v
git diff --cached
git commit -m "feat: Add FACT_ALU RTL V1.0"
git pull --rebase origin main
git push origin main
git status
```

작업 시작 전 Pull은 기존 미완료 변경 사항이
없는 상태에서 수행하는 것을 기본으로 한다.

### 22.3. Commit Message 규칙

| Prefix | Description |
|---|---|
| feat | 신규 기능 추가 |
| fix | RTL 오류 수정 |
| docs | 문서 추가 및 수정 |
| test | Testbench 및 검증 |
| refactor | RTL 구조 개선 |
| chore | 개발환경 및 설정 변경 |

### 22.4. Commit Message 예시

```text
docs: Add RTL README V1.0
feat: Add FACT_ALU RTL V1.0
feat: Add FACT_REG RTL V1.0
feat: Add FACT_FSM RTL V1.0
feat: Add FACT_UART_TX RTL V1.0
test: Add FACT_ALU testbench
test: Add FACT_REG verification results
fix: Correct FACT_FSM state transition
feat: Integrate FACT_TOP modules
```

### 22.5. GitHub 등록 대상

| File Type | Description |
|---|---|
| .v | RTL Source / Testbench |
| .vh | Verilog Header |
| .qpf | Quartus Project |
| .qsf | Quartus Settings |
| .sdc | Timing Constraint |
| .do | ModelSim Script |
| .md | Development Documentation |
| .mif | Memory Initialization File |
| .hex | Memory Data File |
| .png | Verification Evidence |

### 22.6. GitHub 제외 대상

자동 생성되는 임시 파일 및 개발환경 의존 파일은
공동 검토한 .gitignore 기준에 따라 제외한다.

```text
db/
incremental_db/
output_files/
work/
*.wlf
transcript
```

계정 정보, 비밀번호, 인증키 및 공개 권한이 없는
외부 실습 자료는 GitHub에 등록하지 않는다.

[목차로 이동](#2-목차)

---

<a id="related-documents"></a>

## 23. 관련 설계 문서

### 23.1. Project Documentation

| Document | Description |
|---|---|
| [FACT_01](../docs/FACT_01_Project_Direction.md) | 프로젝트 추진 방향 |
| [FACT_02](../docs/FACT_02_Project_Plan.md) | 프로젝트 개발 계획 |
| [FACT_03](../docs/FACT_03_Development_WBS.md) | 개발 일정 및 WBS |
| [FACT_04](../docs/FACT_04_System_Requirements.md) | 시스템 요구사항 |
| [FACT_04 Test](../docs/FACT_04_System_Test_Scenarios.md) | 시스템 테스트 시나리오 |
| [FACT_05](../docs/FACT_05_System_Architecture.md) | 시스템 아키텍처 |
| [FACT_06](../presentation/FACT_06_Initial_Presentation.pptx) | 초안 발표 자료 |
| [FACT_07](../docs/FACT_07_Development_Environment_Checklist.md) | 개발환경 점검 |
| [FACT_08](../docs/FACT_08_RTL_Work_Assignment.md) | RTL 업무 분장 |
| [FACT_09](../docs/FACT_09_RTL_Interface_Definition.md) | RTL 인터페이스 정의 |
| [FACT_10](../docs/FACT_10_RTL_Design_Standard.md) | RTL 설계 표준 |
| [FACT_11](../docs/FACT_11_RTL_Verification_Plan.md) | RTL 검증 계획 |

### 23.2. 주요 RTL 개발 기준 문서

```mermaid
flowchart TD
    A["FACT_04<br/>System Requirements"]
    B["FACT_05<br/>System Architecture"]
    C["FACT_08<br/>RTL Work Assignment"]
    D["FACT_09<br/>RTL Interface Definition"]
    E["FACT_10<br/>RTL Design Standard"]
    F["FACT_11<br/>RTL Verification Plan"]

    RTL["RTL Source Development"]
    SIM["Simulation and FPGA Test"]

    A --> RTL
    B --> RTL
    C --> RTL
    D --> RTL
    E --> RTL

    RTL --> SIM
    F --> SIM
```

관련 문서와 RTL 구현 내용이 서로 다른 경우
개발자 A/B가 공동 검토한 후 문서와 소스를 일치시킨다.

[목차로 이동](#2-목차)

---

<a id="future-development"></a>

## 24. 향후 확장 계획

F.A.C.T. V1.0에서는 FPGA 기반 생산 공정 제어와
주변장치 제어 기능의 안정적인 구현을 우선한다.

V1.0 완료 이후 다음 기능을 단계적으로 검토한다.

```mermaid
flowchart TD
    V1["F.A.C.T. V1.0<br/>FPGA Automation Control"]

    V1 --> V2["Future Expansion<br/>External Sensor Integration"]
    V2 --> V3["PC Monitoring System"]
    V3 --> V4["AI Vision and Product Detection"]
    V4 --> V5["AI-based Production Analysis"]
    V5 --> V6["Intelligent Factory Control"]
```

| 확장 영역 | 주요 기능 |
|---|---|
| Sensor Integration | 실제 제품 감지 센서 연동 |
| External Motor | 실제 제품 이송 장치 연동 |
| PC Monitoring | Python 기반 생산 상태 모니터링 |
| Database | 생산 데이터 저장 및 관리 |
| AI Vision | 영상 기반 제품 인식 |
| Object Tracking | 제품 위치 및 이동 추적 |
| AI Prediction | 생산 공정 예측 |
| Smart Factory | 지능형 생산 공정 제어 |

향후 확장 기능은 V1.0 필수 개발 범위에 포함하지 않는다.

[목차로 이동](#2-목차)

---

<a id="pending-items"></a>

## 25. 미확정 사항

RTL 개발 착수 전 다음 항목을 확인한다.

| No. | 확인 항목 | Status |
|---:|---|---|
| 1 | FPGA Device 및 Board Revision | PENDING |
| 2 | 실제 System Clock 주파수 | PENDING |
| 3 | Clock Select Switch 설정 | PENDING |
| 4 | 전체 Pin Assignment | PENDING |
| 5 | FPGA I/O Standard | PENDING |
| 6 | 버튼 입력 극성 및 Matrix 구조 | PENDING |
| 7 | BUS Switch 입력 극성 | PENDING |
| 8 | RESET 초기화 및 해제 방식 | PENDING |
| 9 | UART Baud Rate 및 통신 형식 | PENDING |
| 10 | UART 상태 문자열 최종 형식 | PENDING |
| 11 | Motor Direction 및 정지 출력값 | PENDING |
| 12 | Step Motor 동작 주파수 | PENDING |
| 13 | PIEZO 알림 주파수 및 시간 | PENDING |
| 14 | LCD/VFD 규격 및 Timing | PENDING |
| 15 | 7-Segment 출력 극성 및 순서 | PENDING |
| 16 | RTL Interface 공동 승인 | PENDING |
| 17 | 전체 개발 일정 공동 승인 | PENDING |

미확정 항목에 대한 임시 설정값은
RTL 초안 작성 및 Simulation 준비 목적으로만 사용한다.

실제 FPGA 다운로드 전에는 반드시
보드 사양 및 Pin Assignment를 확인한다.

[목차로 이동](#2-목차)

---

<a id="revision-history"></a>

## 26. 문서 변경 이력

| Version | Date | Description | Author |
|---|---|---|---|
| V1.0 | 2026.12.06 | Initial RTL README 작성 | Developer A |

---

## 27. Quick Navigation

| Directory | Description |
|---|---|
| [Project Home](../) | F.A.C.T. 프로젝트 메인 |
| [Documentation](../docs/) | 프로젝트 설계 문서 |
| [CORE RTL](./core/) | 연산 및 데이터 저장 |
| [SYSTEM RTL](./system/) | 시스템 제어 |
| [COMMUNICATION RTL](./communication/) | UART 통신 |
| [PERIPHERAL RTL](./peripheral/) | 주변장치 제어 |
| [TOP RTL](./top/) | 전체 시스템 통합 |
| [Simulation](../simulation/) | Testbench 및 Simulation |
| [Quartus](../quartus/) | FPGA 개발 프로젝트 |
| [Test Results](../test_results/) | 검증 결과 |
| [Development Log](../development_log/) | 개발 이력 |

---

# F.A.C.T. V1.0

**FPGA-based Automation Control Technology**

**System Core · Communication · Peripheral · Integration**

> Accurate Design, Reliable Verification, Successful Integration.

---

[Back to Top](#fact--rtl-design)
