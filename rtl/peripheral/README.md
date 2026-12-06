# F.A.C.T. — Peripheral & I/O Control

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트팩토리 제품 이송 및 생산 관리 시스템
>
> Developer B — Peripheral RTL Development

![Version](https://img.shields.io/badge/Version-V1.0-blue)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-orange)
![FPGA](https://img.shields.io/badge/FPGA-HBE--Combo_III-green)
![Quartus](https://img.shields.io/badge/Quartus_II-13.0.1-blue)
![Simulation](https://img.shields.io/badge/Simulation-ModelSim-purple)
![Developer](https://img.shields.io/badge/Developer-B-green)
![Status](https://img.shields.io/badge/Status-DRAFT-yellow)

---

## 1. 문서 정보

| 항목 | 내용 |
|---|---|
| Project Name | F.A.C.T. |
| Full Name | FPGA-based Automation Control Technology |
| Document Name | Peripheral RTL Development README |
| File Name | README.md |
| Version | V1.0 |
| Date | 2026.12.06 |
| Developer | Developer B |
| Development Area | Peripheral & I/O Control |
| FPGA Board | HBE-Combo III |
| HDL Standard | Verilog-2001 |
| Development Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim |
| Repository Branch | main |
| Status | DRAFT |

---

## 2. 목차

- [01. 문서 정보](#1-문서-정보)
- [02. 목차](#2-목차)
- [03. 개발 목적](#3-개발-목적)
- [04. 개발 범위](#4-개발-범위)
- [05. 전체 RTL 개발 구성도](#5-전체-rtl-개발-구성도)
- [06. Peripheral 상세 구성도](#6-peripheral-상세-구성도)
- [07. 폴더 및 파일 구성](#7-폴더-및-파일-구성)
- [08. RTL 모듈 상세 설계](#8-rtl-모듈-상세-설계)
- [09. 개발자 A와의 인터페이스](#9-개발자-a와의-인터페이스)
- [10. 시스템 상태 정의](#10-시스템-상태-정의)
- [11. Clock 설계 기준](#11-clock-설계-기준)
- [12. Clock Select SW](#12-clock-select-sw)
- [13. Reset 설계 기준](#13-reset-설계-기준)
- [14. Pin Assignment](#14-pin-assignment)
- [15. Verilog HDL 설계 기준](#15-verilog-hdl-설계-기준)
- [16. Testbench 구성](#16-testbench-구성)
- [17. ModelSim 검증](#17-modelsim-검증)
- [18. Quartus 프로젝트 구성](#18-quartus-프로젝트-구성)
- [19. FPGA 실제 보드 검증](#19-fpga-실제-보드-검증)
- [20. 모듈별 검증 항목](#20-모듈별-검증-항목)
- [21. 개발 일정](#21-개발-일정)
- [22. 개발 진행 현황](#22-개발-진행-현황)
- [23. GitHub 관리 기준](#23-github-관리-기준)
- [24. 개발 완료 기준](#24-개발-완료-기준)
- [25. 확인 필요 사항](#25-확인-필요-사항)
- [26. 향후 확장 계획](#26-향후-확장-계획)
- [27. 관련 문서](#27-관련-문서)
- [28. 변경 이력](#28-변경-이력)

---

## 3. 개발 목적

Peripheral RTL 영역은 F.A.C.T. 시스템의 물리적
입력 장치 및 출력 장치를 제어하는 역할을 담당한다.

Developer A가 담당하는 시스템 제어 영역과
Developer B가 담당하는 주변장치 제어 영역을 분리하여
독립적인 RTL 설계 및 검증이 가능하도록 구성한다.

주요 개발 목적은 다음과 같다.

1. FPGA 기반 주변장치 제어 시스템 구현
2. 생산 제품 감지 입력 처리
3. 목표 생산 수량 입력 처리
4. 현재 생산 수량 및 목표 수량 표시
5. Step Motor 기반 제품 이송 제어
6. 생산 완료 및 오류 발생 알림
7. LCD 기반 시스템 상태 표시
8. LED 기반 시스템 상태 표시
9. 주변장치별 Clock Enable 생성
10. 독립적인 RTL Simulation 및 FPGA 검증
11. Developer A의 시스템 제어 모듈과 통합
12. 향후 센서 및 AI 시스템 연동 기반 확보

---

## 4. 개발 범위

### 4.1. Developer B 담당 영역

| No. | RTL Module | 주요 기능 | 우선순위 |
|---:|---|---|:---:|
| 1 | FACT_TIMER | 주변장치 타이밍 제어 | P0 |
| 2 | FACT_INPUT_CTRL | 버튼 및 BUS SW 입력 처리 | P0 |
| 3 | FACT_SEG_CTRL | 7-Segment 출력 제어 | P0 |
| 4 | FACT_STEP_MOTOR | Step Motor 제어 | P0 |
| 5 | FACT_PIEZO_CTRL | 생산 완료 및 오류 알림 | P1 |
| 6 | FACT_LCD_CTRL | LCD 상태 표시 | P1 |
| 7 | FACT_LED_CTRL | LED 상태 표시 | P2 |

### 4.2. 개발 우선순위

| Priority | Description |
|---|---|
| P0 | 시스템 핵심 필수 기능 |
| P1 | 시스템 운용 필수 보조 기능 |
| P2 | 추가 및 선택 기능 |

FACT_LED_CTRL은 선택 개발 대상이다.

### 4.3. 개발자별 역할 구분

| 구분 | Developer A | Developer B |
|---|---|---|
| Core RTL | 담당 | 인터페이스 검토 |
| System RTL | 담당 | 인터페이스 검토 |
| Communication RTL | 담당 | 인터페이스 검토 |
| Peripheral RTL | 인터페이스 검토 | 담당 |
| FACT_TOP | 담당 | 공동 검토 |
| TB_FACT_TOP | 공동 검토 | 담당 |
| 단위 Testbench | 담당 모듈 | 담당 모듈 |
| FPGA Board | HBE-Combo III #1 | HBE-Combo III #2 |
| 통합 검증 | 공동 수행 | 공동 수행 |

---

## 5. 전체 RTL 개발 구성도

### 5.1. Level 0 — F.A.C.T. 전체 시스템

```mermaid
flowchart TD
    FACT["F.A.C.T.<br/>FPGA Automation Control System"]

    FACT --> A["Developer A<br/>System Core & Communication"]
    FACT --> B["Developer B<br/>Peripheral & I/O Control"]

    A --> CORE["Core RTL"]
    A --> SYS["System RTL"]
    A --> COMM["Communication RTL"]

    B --> PERI["Peripheral RTL"]

    CORE --> TOP["FACT_TOP"]
    SYS --> TOP
    COMM --> TOP
    PERI --> TOP

    TOP --> FPGA["HBE-Combo III"]

    classDef devA fill:#DBEAFE,stroke:#2563EB,color:#000
    classDef devB fill:#DCFCE7,stroke:#16A34A,color:#000
    classDef integration fill:#FEF3C7,stroke:#D97706,color:#000

    class A,CORE,SYS,COMM devA
    class B,PERI devB
    class FACT,TOP,FPGA integration
```

### 5.2. Level 1 — Peripheral RTL 계층 구조

```mermaid
flowchart TD
    PERI["Peripheral & I/O Control"]

    PERI --> TIMER["FACT_TIMER"]
    PERI --> INPUT["FACT_INPUT_CTRL"]
    PERI --> SEG["FACT_SEG_CTRL"]
    PERI --> MOTOR["FACT_STEP_MOTOR"]
    PERI --> PIEZO["FACT_PIEZO_CTRL"]
    PERI --> LCD["FACT_LCD_CTRL"]
    PERI --> LED["FACT_LED_CTRL<br/>Optional"]

    TIMER --> T1["Clock Enable"]
    INPUT --> T2["Button / BUS SW"]
    SEG --> T3["7-Segment"]
    MOTOR --> T4["Step Motor"]
    PIEZO --> T5["Sound Output"]
    LCD --> T6["Status Display"]
    LED --> T7["LED Indicator"]

    classDef module fill:#DCFCE7,stroke:#16A34A,color:#000
    classDef device fill:#DBEAFE,stroke:#2563EB,color:#000
    classDef optional fill:#F3F4F6,stroke:#9CA3AF,color:#000

    class TIMER,INPUT,SEG,MOTOR,PIEZO,LCD module
    class T1,T2,T3,T4,T5,T6 device
    class LED,T7 optional
```

### 5.3. Level 2 — 모듈별 상세 설계 이동

| Module | 상세 설계 |
|---|---|
| FACT_TIMER | [Timer 설계](#81-fact_timer) |
| FACT_INPUT_CTRL | [Input Control 설계](#82-fact_input_ctrl) |
| FACT_SEG_CTRL | [7-Segment 설계](#83-fact_seg_ctrl) |
| FACT_STEP_MOTOR | [Step Motor 설계](#84-fact_step_motor) |
| FACT_PIEZO_CTRL | [PIEZO 설계](#85-fact_piezo_ctrl) |
| FACT_LCD_CTRL | [LCD 설계](#86-fact_lcd_ctrl) |
| FACT_LED_CTRL | [LED 설계](#87-fact_led_ctrl) |

---

## 6. Peripheral 상세 구성도

### 6.1. 전체 신호 흐름

```mermaid
flowchart LR
    subgraph BOARD_IN["Board Input"]
        KEY["KEY / Button"]
        SW["BUS SW"]
        CLK["CLK"]
        RESET["RESETN"]
    end

    subgraph B["Developer B"]
        TIMER["FACT_TIMER"]
        INPUT["FACT_INPUT_CTRL"]
        SEG["FACT_SEG_CTRL"]
        MOTOR["FACT_STEP_MOTOR"]
        PIEZO["FACT_PIEZO_CTRL"]
        LCD["FACT_LCD_CTRL"]
        LED["FACT_LED_CTRL"]
    end

    subgraph A["Developer A"]
        CMD["FACT_CMD_CTRL"]
        FSM["FACT_FSM"]
        REG["FACT_REG"]
        ALU["FACT_ALU"]

        CMD --> FSM
        FSM --> REG
        REG --> ALU
        ALU --> REG
        ALU --> FSM
    end

    subgraph BOARD_OUT["Board Output"]
        DISP["7-Segment"]
        STEP["Step Motor"]
        SOUND["PIEZO"]
        SCREEN["LCD"]
        LIGHT["LED"]
    end

    KEY --> INPUT
    SW --> INPUT

    CLK --> TIMER
    RESET --> TIMER

    TIMER -->|debounce_en| INPUT
    TIMER -->|scan_en| SEG
    TIMER -->|motor_step_en| MOTOR
    TIMER -->|piezo_tick_en| PIEZO
    TIMER -->|lcd_tick_en| LCD

    INPUT -->|Button Events| CMD
    INPUT -->|target_value| REG
    INPUT -->|motor_dir_req| CMD

    REG -->|current_count / target_count| SEG
    REG -->|current_count / target_count| LCD
    REG -->|motor_dir| MOTOR
    REG -->|motor_dir| LED

    FSM -->|motor_enable| MOTOR
    FSM -->|motor_enable| LED
    FSM -->|done_pulse / error_pulse| PIEZO
    FSM -->|system_state| LCD
    FSM -->|system_state| LED

    CMD -->|cmd_reset| PIEZO

    SEG --> DISP
    MOTOR --> STEP
    PIEZO --> SOUND
    LCD --> SCREEN
    LED --> LIGHT

    classDef devA fill:#DBEAFE,stroke:#2563EB,color:#000
    classDef devB fill:#DCFCE7,stroke:#16A34A,color:#000
    classDef board fill:#FEF3C7,stroke:#D97706,color:#000

    class CMD,FSM,REG,ALU devA
    class TIMER,INPUT,SEG,MOTOR,PIEZO,LCD,LED devB
    class KEY,SW,CLK,RESET,DISP,STEP,SOUND,SCREEN,LIGHT board
```

위 구성도는 주요 데이터 및 제어 신호를 나타낸다.

공통 CLK 및 RESETN의 개별 모듈 연결은
가독성을 위해 일부 생략하였다.

---

## 7. 폴더 및 파일 구성

### 7.1. Peripheral RTL 폴더

```text
rtl/
└── peripheral/
    ├── README.md
    ├── FACT_TIMER.v
    ├── FACT_INPUT_CTRL.v
    ├── FACT_SEG_CTRL.v
    ├── FACT_STEP_MOTOR.v
    ├── FACT_PIEZO_CTRL.v
    ├── FACT_LCD_CTRL.v
    └── FACT_LED_CTRL.v
```

### 7.2. Simulation 폴더

```text
simulation/
└── peripheral/
    ├── TB_FACT_TIMER.v
    ├── TB_FACT_INPUT_CTRL.v
    ├── TB_FACT_SEG_CTRL.v
    ├── TB_FACT_STEP_MOTOR.v
    ├── TB_FACT_PIEZO_CTRL.v
    ├── TB_FACT_LCD_CTRL.v
    ├── TB_FACT_LED_CTRL.v
    ├── run_FACT_TIMER.do
    ├── run_FACT_INPUT_CTRL.do
    ├── run_FACT_SEG_CTRL.do
    ├── run_FACT_STEP_MOTOR.do
    ├── run_FACT_PIEZO_CTRL.do
    ├── run_FACT_LCD_CTRL.do
    └── run_FACT_LED_CTRL.do
```

### 7.3. Quartus 폴더

```text
quartus/
└── peripheral_test/
    ├── FACT_PERIPHERAL_TEST.qpf
    ├── FACT_PERIPHERAL_TEST.qsf
    ├── FACT_PERIPHERAL_TEST.sdc
    ├── FACT_PERIPHERAL_TEST_TOP.v
    ├── FACT_TIMER_TEST_TOP.v
    ├── FACT_INPUT_TEST_TOP.v
    ├── FACT_SEG_TEST_TOP.v
    ├── FACT_STEP_MOTOR_TEST_TOP.v
    ├── FACT_PIEZO_TEST_TOP.v
    ├── FACT_LCD_TEST_TOP.v
    └── FACT_LED_TEST_TOP.v
```

### 7.4. Test Result 폴더

```text
test_results/
└── developer_b/
    ├── FACT_TIMER_Test_Result.md
    ├── FACT_INPUT_CTRL_Test_Result.md
    ├── FACT_SEG_CTRL_Test_Result.md
    ├── FACT_STEP_MOTOR_Test_Result.md
    ├── FACT_PIEZO_CTRL_Test_Result.md
    ├── FACT_LCD_CTRL_Test_Result.md
    └── FACT_LED_CTRL_Test_Result.md
```

### 7.5. Development Log 폴더

```text
development_log/
└── developer_b/
```

위 폴더 구성은 개발 목표 구조이다.

아직 생성되지 않은 파일은 각 개발 단계에서 생성한다.

---

## 8. RTL 모듈 상세 설계

### 8.1. FACT_TIMER

<details>
<summary>FACT_TIMER 상세 설계 펼치기</summary>

#### 8.1.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| File Name | FACT_TIMER.v |
| Module Name | FACT_TIMER |
| Developer | B |
| Design Type | Sequential Logic |
| CLK | Required |
| RESETN | Active Low |
| Testbench | TB_FACT_TIMER.v |

#### 8.1.2. 주요 기능

- System Clock 입력
- Clock Enable 생성
- 버튼 디바운싱 타이밍 제어
- 7-Segment 스캔 타이밍 제어
- Step Motor 동작 타이밍 제어
- PIEZO 타이밍 제어
- LCD 타이밍 제어

#### 8.1.3. 내부 구성도

```mermaid
flowchart LR
    CLK["CLK"]
    RESET["RESETN"]

    CLK --> TIMER["FACT_TIMER"]
    RESET --> TIMER

    TIMER --> D["Debounce Counter"]
    TIMER --> S["Segment Counter"]
    TIMER --> M["Motor Counter"]
    TIMER --> P["PIEZO Counter"]
    TIMER --> L["LCD Counter"]

    D --> D1["debounce_en"]
    S --> S1["scan_en"]
    M --> M1["motor_step_en"]
    P --> P1["piezo_tick_en"]
    L --> L1["lcd_tick_en"]
```

#### 8.1.4. Parameter Definition

| Parameter | 초기 설계값 | 기능 |
|---|---:|---|
| CLK_FREQ_HZ | 0 | 실제 시스템 클럭 설정 필요 |
| DEBOUNCE_TICK_HZ | 1000 | 입력 샘플링 |
| SEG_SCAN_HZ | 1000 | 7-Segment 스캔 |
| MOTOR_STEP_HZ | 100 | 모터 스텝 |
| PIEZO_TICK_HZ | 10000 | PIEZO 타이밍 |
| LCD_TICK_HZ | 1000000 | LCD 타이밍 |

CLK_FREQ_HZ의 0은 미확정 상태를 나타낸다.

실제 RTL 검증 및 합성 전 유효한 클럭 주파수를
Parameter에 설정해야 한다.

#### 8.1.5. Port Definition

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | System Clock |
| RESETN | Input | 1 | Hardware Reset |
| debounce_en | Output | 1 | Debounce Enable |
| scan_en | Output | 1 | Segment Scan Enable |
| motor_step_en | Output | 1 | Motor Step Enable |
| piezo_tick_en | Output | 1 | PIEZO Tick Enable |
| lcd_tick_en | Output | 1 | LCD Tick Enable |

모든 Clock Enable 출력은 원칙적으로
한 시스템 클럭 주기의 펄스로 생성한다.

별도의 파생 클럭으로 사용하지 않는다.

</details>

---

### 8.2. FACT_INPUT_CTRL

<details>
<summary>FACT_INPUT_CTRL 상세 설계 펼치기</summary>

#### 8.2.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| File Name | FACT_INPUT_CTRL.v |
| Module Name | FACT_INPUT_CTRL |
| Developer | B |
| Design Type | Sequential Logic |
| Testbench | TB_FACT_INPUT_CTRL.v |

#### 8.2.2. 주요 기능

- 버튼 입력 동기화
- BUS SW 입력 동기화
- 버튼 디바운싱
- 버튼 입력 에지 검출
- One-Shot Pulse 생성
- 목표 생산 수량 입력
- 모터 방향 입력
- 제품 감지 이벤트 생성
- 오류 발생 이벤트 생성

#### 8.2.3. 내부 구성도

```mermaid
flowchart LR
    KEY["KEY Input"]
    SW["BUS SW Input"]

    KEY --> SYNC["2-FF Synchronizer"]
    SYNC --> DB["Debounce"]
    DB --> EDGE["Edge Detection"]
    EDGE --> PULSE["One-Cycle Pulse"]

    SW --> SW_SYNC["Switch Synchronizer"]
    SW_SYNC --> STABLE["Stable Value Check"]
    STABLE --> DECODE["Switch Decoder"]

    PULSE --> CMD["FACT_CMD_CTRL"]
    DECODE --> CONFIG["System Configuration"]
```

#### 8.2.4. Input Port

| Signal | Width | Description |
|---|---:|---|
| CLK | 1 | System Clock |
| RESETN | 1 | Hardware Reset |
| debounce_en | 1 | Debounce Sampling Enable |
| KEY_START | 1 | START Button |
| KEY_STOP | 1 | STOP Button |
| KEY_PRODUCT | 1 | Product Detection Button |
| KEY_ERROR | 1 | Error Simulation Button |
| KEY_RESET | 1 | Logical Reset Button |
| BUS_SW | 8 | Configuration Switch |

#### 8.2.5. Output Port

| Signal | Width | Description |
|---|---:|---|
| start_pulse | 1 | START Event |
| stop_pulse | 1 | STOP Event |
| reset_pulse | 1 | Logical RESET Event |
| product_pulse | 1 | Product Detection Event |
| error_event | 1 | Error Event |
| target_value | 4 | Target Production Count |
| motor_dir_req | 1 | Motor Direction Request |

#### 8.2.6. 버튼 할당 계획

| Button | Function |
|---|---|
| KEY 1 | START |
| KEY 2 | STOP |
| KEY 3 | Product Detection |
| KEY 4 | Error Simulation |
| KEY D | Logical RESET |

위 버튼 할당은 초기 설계안이다.

실제 보드의 키 매트릭스 구조 및 신호 극성을 확인한다.

#### 8.2.7. BUS SW 할당 계획

| Switch | Function |
|---|---|
| BUS SW1 | Target Count Bit 0 |
| BUS SW2 | Target Count Bit 1 |
| BUS SW3 | Target Count Bit 2 |
| BUS SW4 | Target Count Bit 3 |
| BUS SW5 | Motor Direction |
| BUS SW6 | Reserved |
| BUS SW7 | Reserved |
| BUS SW8 | Reserved |

목표 생산 수량은 1~15개로 설정한다.

0은 유효하지 않은 목표 수량으로 처리한다.

버튼을 길게 누르더라도 하나의 이벤트만 생성하도록 한다.

</details>

---

### 8.3. FACT_SEG_CTRL

<details>
<summary>FACT_SEG_CTRL 상세 설계 펼치기</summary>

#### 8.3.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| File Name | FACT_SEG_CTRL.v |
| Module Name | FACT_SEG_CTRL |
| Developer | B |
| Display | 8-Digit 7-Segment |
| Testbench | TB_FACT_SEG_CTRL.v |

#### 8.3.2. 주요 기능

- 현재 생산 수량 표시
- 목표 생산 수량 표시
- Binary to BCD 변환
- BCD to 7-Segment 변환
- 8자리 Dynamic Scan
- Segment Ghosting 방지

#### 8.3.3. 표시 구성

```text
+-------------------+-------------------+
|   CURRENT COUNT   |   TARGET COUNT    |
+-------------------+-------------------+
|   0   0   0   3   |   0   0   1   0   |
+-------------------+-------------------+
    SEG1~SEG4           SEG5~SEG8
```

현재 생산 수량 3개, 목표 생산 수량 10개의 표시 예시이다.

#### 8.3.4. Port Definition

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | System Clock |
| RESETN | Input | 1 | Hardware Reset |
| scan_en | Input | 1 | Scan Enable |
| current_count | Input | 4 | Current Count |
| target_count | Input | 4 | Target Count |
| SEG_COM | Output | 8 | Digit Selection |
| SEG_DATA | Output | 8 | Segment Data |

#### 8.3.5. 내부 구성도

```mermaid
flowchart LR
    CUR["current_count"]
    TGT["target_count"]

    CUR --> BCD["Binary to BCD"]
    TGT --> BCD

    BCD --> DIGIT["Digit Buffer"]
    SCAN["scan_en"] --> CTRL["Scan Controller"]

    DIGIT --> DEC["7-Segment Decoder"]
    CTRL --> DEC
    CTRL --> COM["SEG_COM"]
    DEC --> DATA["SEG_DATA"]
```

실제 자리 순서 및 Segment 출력 극성은
HBE-Combo III 보드에서 확인한다.

</details>

---

### 8.4. FACT_STEP_MOTOR

<details>
<summary>FACT_STEP_MOTOR 상세 설계 펼치기</summary>

#### 8.4.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| File Name | FACT_STEP_MOTOR.v |
| Module Name | FACT_STEP_MOTOR |
| Developer | B |
| Motor Control | Half-Step |
| Sequence | 8-Step |
| Testbench | TB_FACT_STEP_MOTOR.v |

#### 8.4.2. 주요 기능

- Step Motor 회전
- Step Motor 정지
- CW 방향 제어
- CCW 방향 제어
- Half-Step 8상 제어
- Motor Step Enable 제어
- RESET 시 안전한 출력
- 시스템 오류 및 생산 완료 시 정지

#### 8.4.3. Port Definition

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | System Clock |
| RESETN | Input | 1 | Hardware Reset |
| motor_step_en | Input | 1 | Step Enable |
| motor_enable | Input | 1 | Motor Run Enable |
| motor_dir | Input | 1 | Motor Direction |
| MOTOR_DATA | Output | 4 | Motor Control Output |

#### 8.4.4. Half-Step Sequence

| Step Index | MOTOR_DATA[3:0] |
|---:|:---:|
| 0 | 1100 |
| 1 | 0100 |
| 2 | 0110 |
| 3 | 0010 |
| 4 | 0011 |
| 5 | 0001 |
| 6 | 1001 |
| 7 | 1000 |

#### 8.4.5. Motor Sequence 구성도

```mermaid
flowchart LR
    S0["0<br/>1100"]
    S1["1<br/>0100"]
    S2["2<br/>0110"]
    S3["3<br/>0010"]
    S4["4<br/>0011"]
    S5["5<br/>0001"]
    S6["6<br/>1001"]
    S7["7<br/>1000"]

    S0 <--> S1
    S1 <--> S2
    S2 <--> S3
    S3 <--> S4
    S4 <--> S5
    S5 <--> S6
    S6 <--> S7
    S7 <--> S0
```

#### 8.4.6. Motor Direction 정의

| motor_dir | Direction |
|:---:|---|
| 0 | CW |
| 1 | CCW |

실제 물리적인 CW 및 CCW 방향은
모터 연결 상태에 따라 확인한다.

#### 8.4.7. Motor 동작 조건

| motor_enable | motor_step_en | 동작 |
|:---:|:---:|---|
| 0 | X | 정지 |
| 1 | 0 | 현재 Step 유지 |
| 1 | 1 | 다음 Step 진행 |

motor_enable이 0이 되면 다음 motor_step_en을
기다리지 않고 안전한 정지 출력으로 전환한다.

정지 출력값은 보드의 모터 구동 회로를 확인하여 확정한다.

FPGA 출력은 보드에 설치된 모터 구동 회로를 사용하며
모터 코일을 FPGA I/O에 직접 연결하지 않는다.

#### 8.4.8. 기존 실습 활용

기존 CH3_STEP V2.1 Half-Step 설계 경험을 활용한다.

기존 실습 소스는 보존하며 F.A.C.T. 전용
모듈 인터페이스를 적용하여 새롭게 검증한다.

</details>

---

### 8.5. FACT_PIEZO_CTRL

<details>
<summary>FACT_PIEZO_CTRL 상세 설계 펼치기</summary>

#### 8.5.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| File Name | FACT_PIEZO_CTRL.v |
| Module Name | FACT_PIEZO_CTRL |
| Developer | B |
| Testbench | TB_FACT_PIEZO_CTRL.v |

#### 8.5.2. 주요 기능

- 생산 완료 알림
- 시스템 오류 알림
- 알림 주파수 생성
- 알림 시간 제어
- 반복 알림 제어
- RESET 시 알림 종료

#### 8.5.3. Port Definition

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | System Clock |
| RESETN | Input | 1 | Hardware Reset |
| cmd_reset | Input | 1 | Logical Reset |
| piezo_tick_en | Input | 1 | PIEZO Timing Enable |
| done_pulse | Input | 1 | Production Complete |
| error_pulse | Input | 1 | System Error |
| PIEZO | Output | 1 | Sound Output |

#### 8.5.4. 알림 패턴 설계안

| Event | Frequency | Duration | Repeat |
|---|---:|---:|---:|
| DONE | 1000 Hz | 500 ms | 1회 |
| ERROR | 500 Hz | 200 ms ON / 200 ms OFF | 3회 |
| RESET | 없음 | 즉시 종료 | 없음 |

#### 8.5.5. 제어 우선순위

```text
Hardware Reset
    ↓
Logical Reset
    ↓
ERROR
    ↓
DONE
    ↓
Silent
```

done_pulse 및 error_pulse는 한 클럭 주기의 이벤트이다.

PIEZO 모듈은 타이밍 Enable과 관계없이
이벤트를 저장하여 누락되지 않도록 설계한다.

</details>

---

### 8.6. FACT_LCD_CTRL

<details>
<summary>FACT_LCD_CTRL 상세 설계 펼치기</summary>

#### 8.6.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| File Name | FACT_LCD_CTRL.v |
| Module Name | FACT_LCD_CTRL |
| Developer | B |
| Display | Character LCD 또는 호환 표시장치 |
| Testbench | TB_FACT_LCD_CTRL.v |

#### 8.6.2. 주요 기능

- 표시장치 초기화
- 시스템 상태 표시
- 현재 생산 수량 표시
- 목표 생산 수량 표시
- 생산 완료 메시지 출력
- 오류 메시지 출력
- LCD 명령 및 데이터 전송

#### 8.6.3. Port Definition

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | System Clock |
| RESETN | Input | 1 | Hardware Reset |
| lcd_tick_en | Input | 1 | LCD Timing Enable |
| system_state | Input | 3 | System State |
| current_count | Input | 4 | Current Count |
| target_count | Input | 4 | Target Count |
| LCD_E | Output | 1 | LCD Enable |
| LCD_RS | Output | 1 | Register Select |
| LCD_RW | Output | 1 | Read / Write Select |
| LCD_DATA | Output | 8 | LCD Data |

#### 8.6.4. LCD 표시 예시

IDLE 상태:

```text
+----------------+
|FACT READY      |
|CNT:00 TGT:10   |
+----------------+
```

RUN 상태:

```text
+----------------+
|FACT RUNNING    |
|CNT:03 TGT:10   |
+----------------+
```

STOP 상태:

```text
+----------------+
|FACT STOPPED    |
|CNT:03 TGT:10   |
+----------------+
```

DONE 상태:

```text
+----------------+
|FACT COMPLETE   |
|CNT:10 TGT:10   |
+----------------+
```

ERROR 상태:

```text
+----------------+
|FACT ERROR      |
|CHECK SYSTEM    |
+----------------+
```

위 표시는 16x2 표시장치를 가정한 설계 예시이다.

실제 HBE-Combo III의 LCD 또는 VFD 종류,
문자 배치, 초기화 명령 및 타이밍을 확인한 후 확정한다.

#### 8.6.5. LCD 내부 구성도

```mermaid
flowchart LR
    STATE["system_state"]
    CUR["current_count"]
    TGT["target_count"]

    STATE --> MSG["Message Generator"]
    CUR --> MSG
    TGT --> MSG

    MSG --> BUFFER["Character Buffer"]
    BUFFER --> FSM["LCD Control FSM"]

    TICK["lcd_tick_en"] --> FSM

    FSM --> E["LCD_E"]
    FSM --> RS["LCD_RS"]
    FSM --> RW["LCD_RW"]
    FSM --> DATA["LCD_DATA"]
```

</details>

---

### 8.7. FACT_LED_CTRL

<details>
<summary>FACT_LED_CTRL 상세 설계 펼치기</summary>

#### 8.7.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| File Name | FACT_LED_CTRL.v |
| Module Name | FACT_LED_CTRL |
| Developer | B |
| Design Type | Combinational Logic |
| Priority | Optional |
| Testbench | TB_FACT_LED_CTRL.v |

#### 8.7.2. 주요 기능

- 시스템 상태 표시
- 모터 동작 상태 표시
- 모터 방향 표시
- 디버깅 보조 출력

#### 8.7.3. Port Definition

| Signal | Direction | Width | Description |
|---|---|---:|---|
| system_state | Input | 3 | System State |
| motor_enable | Input | 1 | Motor Run Enable |
| motor_dir | Input | 1 | Motor Direction |
| LED | Output | 8 | LED Output |

#### 8.7.4. LED 할당 설계안

| LED | Bit | Function |
|---|---:|---|
| LED1 | 0 | IDLE |
| LED2 | 1 | RUN |
| LED3 | 2 | STOP |
| LED4 | 3 | DONE |
| LED5 | 4 | ERROR |
| LED6 | 5 | Motor Enable |
| LED7 | 6 | Motor CW |
| LED8 | 7 | Motor CCW |

LED7 및 LED8은 모터가 동작하는 상태에서만
해당 방향을 표시하도록 설계한다.

LED 출력 극성은 실제 보드에서 확인한다.

</details>

---

## 9. 개발자 A와의 인터페이스

### 9.1. Developer B → Developer A

| Signal | Width | Type | Description |
|---|---:|---|---|
| start_pulse | 1 | Pulse | START Event |
| stop_pulse | 1 | Pulse | STOP Event |
| reset_pulse | 1 | Pulse | Logical Reset Event |
| product_pulse | 1 | Pulse | Product Detection |
| error_event | 1 | Pulse | Error Event |
| target_value | 4 | Level | Target Count Setting |
| motor_dir_req | 1 | Level | Motor Direction Request |

### 9.2. Developer A → Developer B

| Signal | Width | Type | Description |
|---|---:|---|---|
| current_count | 4 | Level | Current Production Count |
| target_count | 4 | Level | Target Production Count |
| motor_enable | 1 | Level | Motor Run Enable |
| motor_dir | 1 | Level | Motor Direction |
| system_state | 3 | Level | System State |
| done_pulse | 1 | Pulse | Production Complete Event |
| error_pulse | 1 | Pulse | Error Event |
| cmd_reset | 1 | Pulse | Logical Reset Command |

### 9.3. 공통 신호

| Signal | Width | Description |
|---|---:|---|
| CLK | 1 | Common System Clock |
| RESETN | 1 | Active Low Hardware Reset |

### 9.4. 인터페이스 관리 기준

1. Pulse 신호는 한 시스템 클럭 주기로 정의한다.
2. Level 신호는 해당 상태가 유지되는 동안 유효하다.
3. 신호 이름과 비트 폭을 임의로 변경하지 않는다.
4. Port 변경 시 Developer A와 B가 공동 검토한다.
5. 변경 내용을 인터페이스 정의서에 반영한다.
6. 변경 후 관련 Testbench를 다시 검증한다.
7. 비동기 외부 입력은 동기화 후 사용한다.

---

## 10. 시스템 상태 정의

| State | Binary | Description |
|---|:---:|---|
| IDLE | 000 | 생산 대기 |
| RUN | 001 | 생산 진행 |
| STOP | 010 | 생산 일시 정지 |
| DONE | 011 | 목표 생산 완료 |
| ERROR | 100 | 시스템 오류 |
| RESERVED | 101 | Reserved |
| RESERVED | 110 | Reserved |
| RESERVED | 111 | Reserved |

### 10.1. 상태별 Peripheral 동작

| State | Motor | 7-Segment | PIEZO | LCD |
|---|---|---|---|---|
| IDLE | STOP | 수량 표시 | OFF | READY |
| RUN | RUN | 수량 표시 | OFF | RUNNING |
| STOP | STOP | 수량 유지 표시 | OFF | STOPPED |
| DONE | STOP | 완료 수량 표시 | 완료 알림 | COMPLETE |
| ERROR | STOP | 수량 유지 표시 | 오류 알림 | ERROR |

PIEZO 알림은 상태 유지 전체에 걸쳐 반복하는 것이 아니라
done_pulse 또는 error_pulse에 의해 시작되는 패턴으로 처리한다.

---

## 11. Clock 설계 기준

### 11.1. Single Clock Architecture

모든 순차논리 Peripheral RTL은
공통 시스템 CLK를 사용한다.

```mermaid
flowchart TD
    CLK["System CLK"]
    TIMER["FACT_TIMER"]

    CLK --> TIMER
    CLK --> INPUT["FACT_INPUT_CTRL"]
    CLK --> SEG["FACT_SEG_CTRL"]
    CLK --> MOTOR["FACT_STEP_MOTOR"]
    CLK --> PIEZO["FACT_PIEZO_CTRL"]
    CLK --> LCD["FACT_LCD_CTRL"]

    TIMER -->|debounce_en| INPUT
    TIMER -->|scan_en| SEG
    TIMER -->|motor_step_en| MOTOR
    TIMER -->|piezo_tick_en| PIEZO
    TIMER -->|lcd_tick_en| LCD
```

### 11.2. Clock Enable 설계값

| Enable Signal | Frequency | Period |
|---|---:|---:|
| debounce_en | 1 kHz | 1 ms |
| scan_en | 1 kHz | 1 ms |
| motor_step_en | 100 Hz | 10 ms |
| piezo_tick_en | 10 kHz | 100 us |
| lcd_tick_en | 1 MHz | 1 us |

위 주파수는 초기 설계 목표값이다.

### 11.3. Clock Divider 계산

```text
DIV_COUNT = CLK_FREQ_HZ / ENABLE_FREQ_HZ
```

실제 출력 주파수는 다음과 같다.

```text
ACTUAL_FREQ = CLK_FREQ_HZ / DIV_COUNT
```

정수 나눗셈에 따른 주파수 오차를 확인한다.

### 11.4. Clock 설계 주의사항

- 시스템 클럭 주파수는 실제 보드 확인 후 확정한다.
- Enable 주파수는 시스템 클럭보다 높을 수 없다.
- Divider 값은 1 이상이어야 한다.
- 0으로 나누는 연산이 발생하지 않도록 한다.
- Counter Overflow를 방지한다.
- Clock Enable을 별도의 Clock으로 사용하지 않는다.
- Gated Clock 사용을 지양한다.
- 합성 전 모든 Parameter의 유효성을 확인한다.

---

## 12. Clock Select SW

### 12.1. 기존 실습 기준

| Clock Select SW | Frequency | 확인 상태 |
|---|---:|---|
| SW00 | 0 Hz | 기존 실습 기준 |
| SW01 | TBD | 확인 필요 |
| SW02 | 5 Hz | 기존 실습 기준 |
| SW03 | 10 Hz | 기존 실습 기준 |
| SW04 | 25 Hz | 기존 실습 기준 |
| SW05 | 50 Hz | 기존 실습 기준 |
| SW06 | 100 Hz | 기존 실습 기준 |
| 기타 | TBD | 확인 필요 |

### 12.2. 모듈별 Clock Select SW 계획

| Module | 단위 검증 계획 | 통합 검증 |
|---|---|---|
| FACT_TIMER | 고속 클럭 확인 후 설정 | 공통 CLK |
| FACT_INPUT_CTRL | 디바운싱 가능한 클럭 | 공통 CLK |
| FACT_SEG_CTRL | 스캔 가능한 고속 클럭 | 공통 CLK |
| FACT_STEP_MOTOR | SW05/SW06 직접 스텝 검증 가능 | 공통 CLK + Enable |
| FACT_PIEZO_CTRL | 알림 주파수 생성 가능한 클럭 | 공통 CLK |
| FACT_LCD_CTRL | LCD 타이밍 충족 클럭 | 공통 CLK |
| FACT_LED_CTRL | 조합논리이므로 무관 | 해당 없음 |

Step Motor의 SW05/SW06 설정은
독립 Test TOP에서 직접 Step Enable을 처리하는 경우에 한한다.

FACT_TIMER를 포함한 통합 시스템에서는
확정된 시스템 클럭과 Divider를 사용한다.

---

## 13. Reset 설계 기준

### 13.1. Hardware Reset

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        // Initialize registers
    end
    else
    begin
        // Normal operation
    end
end
```

### 13.2. Reset 동작 기준

| Module | Reset Operation |
|---|---|
| FACT_TIMER | Counter 및 Enable 초기화 |
| FACT_INPUT_CTRL | 입력 이벤트 및 내부 상태 초기화 |
| FACT_SEG_CTRL | Scan Counter 및 표시 상태 초기화 |
| FACT_STEP_MOTOR | 안전한 정지 출력 |
| FACT_PIEZO_CTRL | 알림 종료 |
| FACT_LCD_CTRL | 초기화 절차 시작 |
| FACT_LED_CTRL | 시스템 상태에 따른 조합논리 출력 |

### 13.3. Reset 주의사항

- Hardware Reset은 Active Low로 정의한다.
- Reset 해제 동기화는 통합 설계에서 검토한다.
- Logical Reset은 시스템 제어 명령으로 처리한다.
- Motor는 Reset 시 안전한 정지 상태가 되어야 한다.
- Reset 해제 시 의도하지 않은 버튼 이벤트를 방지한다.
- Reset 후 PIEZO 알림이 임의로 발생하지 않아야 한다.

---

## 14. Pin Assignment

### 14.1. 공통 Clock 및 Reset

| Signal | FPGA Pin | Direction | Status |
|---|---|---|---|
| CLK | PIN_N2 | Input | 기존 실습 기준 |
| RESETN | PIN_C5 | Input | 기존 실습 기준 |

### 14.2. 7-Segment Pin Assignment

#### SEG_COM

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

#### SEG_DATA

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

위 핀 정보는 기존 HBE-Combo III 실습 기준이다.

Developer B의 실제 보드 및 FPGA Device에서
동일한 핀 구성을 사용하는지 확인한다.

### 14.3. Step Motor Pin Assignment

| Signal | FPGA Pin | Status |
|---|---|---|
| MOTOR_DATA[0] | TBD | 확인 필요 |
| MOTOR_DATA[1] | TBD | 확인 필요 |
| MOTOR_DATA[2] | TBD | 확인 필요 |
| MOTOR_DATA[3] | TBD | 확인 필요 |

### 14.4. PIEZO Pin Assignment

| Signal | FPGA Pin | Status |
|---|---|---|
| PIEZO | TBD | 확인 필요 |

### 14.5. LCD Pin Assignment

| Signal | FPGA Pin | Status |
|---|---|---|
| LCD_E | TBD | 확인 필요 |
| LCD_RS | TBD | 확인 필요 |
| LCD_RW | TBD | 확인 필요 |
| LCD_DATA[7:0] | TBD | 각 비트 확인 필요 |

### 14.6. Input Pin Assignment

| Signal | FPGA Pin | Status |
|---|---|---|
| KEY_START | TBD | 확인 필요 |
| KEY_STOP | TBD | 확인 필요 |
| KEY_PRODUCT | TBD | 확인 필요 |
| KEY_ERROR | TBD | 확인 필요 |
| KEY_RESET | TBD | 확인 필요 |
| BUS_SW[7:0] | TBD | 각 비트 확인 필요 |

KEY 신호는 논리적인 입력 포트이다.

실제 키 매트릭스를 사용하는 경우
별도의 스캔 및 입력 변환 구조를 적용할 수 있다.

### 14.7. LED Pin Assignment

| Signal | FPGA Pin | Status |
|---|---|---|
| LED[7:0] | TBD | 각 비트 확인 필요 |

### 14.8. QSF 설정 예시

```tcl
# Clock and Reset
set_location_assignment PIN_N2 -to CLK
set_location_assignment PIN_C5 -to RESETN

# 7-Segment Common
set_location_assignment PIN_T7 -to SEG_COM[0]
set_location_assignment PIN_U1 -to SEG_COM[1]
set_location_assignment PIN_U2 -to SEG_COM[2]
set_location_assignment PIN_U3 -to SEG_COM[3]
set_location_assignment PIN_R6 -to SEG_COM[4]
set_location_assignment PIN_R7 -to SEG_COM[5]
set_location_assignment PIN_T2 -to SEG_COM[6]
set_location_assignment PIN_T3 -to SEG_COM[7]

# 7-Segment Data
set_location_assignment PIN_T4 -to SEG_DATA[0]
set_location_assignment PIN_P7 -to SEG_DATA[1]
set_location_assignment PIN_R2 -to SEG_DATA[2]
set_location_assignment PIN_R3 -to SEG_DATA[3]
set_location_assignment PIN_R4 -to SEG_DATA[4]
set_location_assignment PIN_R5 -to SEG_DATA[5]
set_location_assignment PIN_P5 -to SEG_DATA[6]
set_location_assignment PIN_P6 -to SEG_DATA[7]
```

### 14.9. Pin Assignment 관리 기준

- FPGA Device를 먼저 확인한다.
- 기존 실습 QSF 파일을 참고한다.
- 실제 보드 매뉴얼과 핀 번호를 대조한다.
- I/O Standard 및 전압 조건을 확인한다.
- Active High 및 Active Low를 확인한다.
- 미확인 핀 번호를 임의로 할당하지 않는다.
- 내부 RTL 신호에 물리적 핀을 직접 할당하지 않는다.
- Test TOP 또는 FACT_TOP 외부 포트에 핀을 할당한다.
- 모든 핀을 확인한 후 FPGA Download를 수행한다.

---

## 15. Verilog HDL 설계 기준

### 15.1. HDL Standard

```text
Verilog-2001
File Extension: .v
```

### 15.2. Naming Convention

| Type | Naming Rule | Example |
|---|---|---|
| RTL Module | Upper Case | FACT_TIMER |
| RTL File | Module Name.v | FACT_TIMER.v |
| Testbench | TB_Module Name | TB_FACT_TIMER |
| Test TOP | Module Name_TEST_TOP | FACT_TIMER_TEST_TOP |
| External Clock | Upper Case | CLK |
| External Reset | Upper Case | RESETN |
| Internal Signal | Lower Case | motor_enable |
| Parameter | Upper Case | CLK_FREQ_HZ |
| Instance | u_ prefix | u_fact_timer |

### 15.3. RTL 공통 작성 형식

```verilog
/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_MODULE.v
 * Module Name : FACT_MODULE
 * Version     : V1.0
 * Date        : 2026.12.06
 * Developer   : Developer B
 * Board       : HBE-Combo III
 * HDL         : Verilog-2001
 * Status      : DRAFT
 *
 * Function
 * 1. Module Function
 *
 * Revision History
 * V1.0 : Initial RTL Design
 * ========================================================= */

module FACT_MODULE (
    input wire CLK,
    input wire RESETN
);

    // RTL Implementation

endmodule
```

### 15.4. 순차논리 작성 기준

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        // Reset
    end
    else
    begin
        // Sequential Logic
    end
end
```

순차논리는 Nonblocking Assignment를 사용한다.

```verilog
<=
```

### 15.5. 조합논리 작성 기준

```verilog
always @(*)
begin
    // Combinational Logic
end
```

조합논리는 Blocking Assignment를 사용한다.

```verilog
=
```

### 15.6. 공통 주의사항

- SystemVerilog 전용 문법을 사용하지 않는다.
- 합성 RTL에 Testbench용 시간 지연을 사용하지 않는다.
- 하나의 Register를 여러 Always Block에서 제어하지 않는다.
- 조합논리에서 의도하지 않은 Latch 생성을 방지한다.
- Counter 비트 폭을 충분하게 설정한다.
- 모듈 연결 시 Named Port Mapping을 사용한다.
- 기존 RTL 원본 파일을 보존한다.
- 모든 RTL 변경 시 관련 Testbench를 검증한다.

---

## 16. Testbench 구성

### 16.1. Testbench 파일 목록

| RTL Module | Testbench |
|---|---|
| FACT_TIMER | TB_FACT_TIMER.v |
| FACT_INPUT_CTRL | TB_FACT_INPUT_CTRL.v |
| FACT_SEG_CTRL | TB_FACT_SEG_CTRL.v |
| FACT_STEP_MOTOR | TB_FACT_STEP_MOTOR.v |
| FACT_PIEZO_CTRL | TB_FACT_PIEZO_CTRL.v |
| FACT_LCD_CTRL | TB_FACT_LCD_CTRL.v |
| FACT_LED_CTRL | TB_FACT_LED_CTRL.v |

### 16.2. Testbench Architecture

```mermaid
flowchart LR
    CLK["Clock Generator"]
    RESET["Reset Generator"]
    STIM["Test Stimulus"]

    CLK --> DUT["Peripheral DUT"]
    RESET --> DUT
    STIM --> DUT

    STIM --> EXP["Expected Result"]

    DUT --> CHECK["Automatic Checker"]
    EXP --> CHECK

    CHECK --> PASS["PASS Counter"]
    CHECK --> FAIL["FAIL Counter"]

    PASS --> RESULT["Final Result"]
    FAIL --> RESULT
```

### 16.3. Simulation Clock 예시

```verilog
`timescale 1ns / 1ps

initial
begin
    CLK = 1'b0;
end

always #10 CLK = ~CLK;
```

| 항목 | 설정값 |
|---|---:|
| Time Unit | 1 ns |
| Time Precision | 1 ps |
| Clock Period | 20 ns |
| Clock Frequency | 50 MHz |
| Duty Cycle | 50% |

위 클럭은 일반적인 Testbench 설정 예시이다.

FACT_TIMER 검증에서는 Parameter를 변경하여
시뮬레이션 시간을 단축할 수 있다.

### 16.4. Testbench 작성 기준

- Self-Checking Testbench 사용
- 예상값과 실제값 자동 비교
- PASS 및 FAIL 자동 집계
- Unknown 상태 검출
- Hardware Reset 검증
- 정상 동작 검증
- 예외 동작 검증
- 경계값 검증
- Simulation Timeout 적용
- Waveform 확인
- Transcript 결과 저장

---

## 17. ModelSim 검증

### 17.1. Simulation Flow

```mermaid
flowchart TD
    START["Start"]
    RTL["Compile RTL"]
    TB["Compile Testbench"]
    SIM["Load Simulation"]
    WAVE["Add Waveform"]
    RUN["Run Simulation"]
    CHECK{"FAIL = 0<br/>All Tests Executed?"}
    PASS["Simulation PASS"]
    FAIL["Debug RTL / Testbench"]

    START --> RTL
    RTL --> TB
    TB --> SIM
    SIM --> WAVE
    WAVE --> RUN
    RUN --> CHECK

    CHECK -->|Yes| PASS
    CHECK -->|No| FAIL

    FAIL --> RTL
```

### 17.2. ModelSim 실행 예시

FACT_STEP_MOTOR 단위 검증 예시이다.

ModelSim의 현재 디렉터리는
FACT/simulation/peripheral로 설정한다.

```tcl
vlib work
vmap work work

vlog ../../rtl/peripheral/FACT_STEP_MOTOR.v
vlog TB_FACT_STEP_MOTOR.v

vsim -onfinish stop work.TB_FACT_STEP_MOTOR

add wave -r sim:/TB_FACT_STEP_MOTOR/*

run -all

wave zoom full
```

### 17.3. 자동 실행 Script

```text
run_FACT_TIMER.do
run_FACT_INPUT_CTRL.do
run_FACT_SEG_CTRL.do
run_FACT_STEP_MOTOR.do
run_FACT_PIEZO_CTRL.do
run_FACT_LCD_CTRL.do
run_FACT_LED_CTRL.do
```

### 17.4. 실행 결과 예시

```text
========================================
 F.A.C.T. PERIPHERAL VERIFICATION
========================================

 Total Test Cases : N
 PASS Count       : N
 FAIL Count       : 0

 FINAL RESULT     : PASS

========================================
```

위 내용은 목표 출력 형식이며 실제 검증 결과가 아니다.

---

## 18. Quartus 프로젝트 구성

### 18.1. Developer B 독립 프로젝트

| 항목 | 내용 |
|---|---|
| Project Name | FACT_PERIPHERAL_TEST |
| Working Directory | quartus/peripheral_test |
| FPGA Board | HBE-Combo III #2 |
| FPGA Device | TBD |
| HDL | Verilog-2001 |
| Integration Test TOP | FACT_PERIPHERAL_TEST_TOP |
| Simulation Tool | ModelSim |

### 18.2. 모듈별 Top-Level Entity

| Module | Top-Level Entity |
|---|---|
| FACT_TIMER | FACT_TIMER_TEST_TOP |
| FACT_INPUT_CTRL | FACT_INPUT_TEST_TOP |
| FACT_SEG_CTRL | FACT_SEG_TEST_TOP |
| FACT_STEP_MOTOR | FACT_STEP_MOTOR_TEST_TOP |
| FACT_PIEZO_CTRL | FACT_PIEZO_TEST_TOP |
| FACT_LCD_CTRL | FACT_LCD_TEST_TOP |
| FACT_LED_CTRL | FACT_LED_TEST_TOP |
| Peripheral Integration | FACT_PERIPHERAL_TEST_TOP |

단위 검증 시 해당 Test TOP을 Top-Level Entity로 설정한다.

Top-Level Entity 변경 시 관련 핀 및 타이밍 설정도
해당 검증 대상에 맞게 확인한다.

### 18.3. Quartus 소스 등록 기준

| File Type | Synthesis | Description |
|---|:---:|---|
| RTL .v | Yes | 실제 하드웨어 설계 |
| TEST_TOP.v | Yes | 독립 FPGA 검증 |
| TB_*.v | No | Simulation Only |
| .do | No | ModelSim Script |
| .qpf | Project | Quartus Project |
| .qsf | Setting | Quartus Assignment |
| .sdc | Constraint | Timing Constraint |
| .sof | Download | FPGA Programming |

RTL 파일은 원본 폴더에서 참조한다.

Quartus 프로젝트 폴더에 동일한 RTL 파일을
중복 복사하지 않는다.

### 18.4. Quartus 파일 참조 예시

```tcl
set_global_assignment -name VERILOG_FILE \
    ../../rtl/peripheral/FACT_TIMER.v

set_global_assignment -name VERILOG_FILE \
    ../../rtl/peripheral/FACT_STEP_MOTOR.v

set_global_assignment -name VERILOG_FILE \
    FACT_STEP_MOTOR_TEST_TOP.v

set_global_assignment -name TOP_LEVEL_ENTITY \
    FACT_STEP_MOTOR_TEST_TOP
```

위 예시는 Timer를 포함한 Motor Test TOP을
구성하는 경우의 파일 참조 방식이다.

실제 등록 파일은 Test TOP의 모듈 의존성에 따라 결정한다.

### 18.5. SDC 설정 기준

```text
CLOCK_PERIOD_NS = 1,000,000,000 / CLK_FREQ_HZ
```

실제 시스템 클럭이 확인되면
해당 주기를 SDC에 적용한다.

확인되지 않은 주파수를 임의로 확정하지 않는다.

---

## 19. FPGA 실제 보드 검증

### 19.1. 검증 절차

```mermaid
flowchart TD
    RTL["RTL Source"]
    TB["Testbench"]
    SIM["ModelSim Simulation"]
    CHECK1{"Simulation PASS?"}

    TOP["FPGA Test TOP"]
    PIN["Pin Assignment"]
    CLK["Clock Select SW"]
    COMP["Quartus Compilation"]
    CHECK2{"Compilation PASS?"}

    DOWNLOAD["FPGA Download"]
    BOARD["HBE-Combo III Test"]
    CHECK3{"Board Test PASS?"}

    RESULT["Test Result Document"]
    GIT["GitHub Registration"]
    DONE["Module Complete"]
    DEBUG["Debug and Retest"]

    RTL --> TB
    TB --> SIM
    SIM --> CHECK1

    CHECK1 -->|Yes| TOP
    CHECK1 -->|No| DEBUG

    TOP --> PIN
    PIN --> CLK
    CLK --> COMP
    COMP --> CHECK2

    CHECK2 -->|Yes| DOWNLOAD
    CHECK2 -->|No| DEBUG

    DOWNLOAD --> BOARD
    BOARD --> CHECK3

    CHECK3 -->|Yes| RESULT
    CHECK3 -->|No| DEBUG

    RESULT --> GIT
    GIT --> DONE

    DEBUG --> RTL
```

### 19.2. 실제 보드 검증 체크리스트

- [ ] FPGA Device 확인
- [ ] Clock Select SW 확인
- [ ] Pin Assignment 확인
- [ ] I/O Standard 확인
- [ ] 신호 극성 확인
- [ ] Compilation Error 0개
- [ ] 중요 Warning 검토
- [ ] Timing Constraint 검토
- [ ] FPGA Download 성공
- [ ] Hardware Reset 정상
- [ ] 정상 동작 확인
- [ ] 예외 동작 확인
- [ ] 반복 동작 확인
- [ ] 테스트 결과 저장
- [ ] GitHub 등록

---

## 20. 모듈별 검증 항목

### 20.1. FACT_TIMER

- Hardware Reset
- Counter 초기화
- Clock Enable 주기
- Clock Enable Pulse Width
- Debounce Enable
- Segment Scan Enable
- Motor Step Enable
- PIEZO Tick Enable
- LCD Tick Enable
- 장시간 반복 동작

### 20.2. FACT_INPUT_CTRL

- 버튼 입력 동기화
- 버튼 디바운싱
- START Pulse
- STOP Pulse
- RESET Pulse
- Product Pulse
- Error Event
- 버튼 장시간 입력
- BUS SW 목표값
- 모터 방향 입력
- Reset 해제 시 오동작 방지

### 20.3. FACT_SEG_CTRL

- 숫자 0~9 표시
- 수량 10~15 표시
- 현재 수량 표시
- 목표 수량 표시
- 8자리 Scan
- 표시 순서
- Segment 출력 극성
- Ghosting 방지
- RESET 동작

### 20.4. FACT_STEP_MOTOR

- RESET 시 안전한 정지
- Motor Enable
- Motor Disable
- Half-Step Sequence
- CW Rotation
- CCW Rotation
- Step Enable 제어
- Step Index Wrap-Around
- 정지 후 재동작
- 오류 발생 시 정지
- 생산 완료 시 정지
- 진동 및 소음 확인

오류 및 생산 완료에 따른 정지는
FACT_FSM과의 통합 검증에서도 확인한다.

### 20.5. FACT_PIEZO_CTRL

- DONE 알림
- ERROR 알림
- 알림 주파수
- 알림 지속 시간
- 반복 알림
- 동시 이벤트 우선순위
- 이벤트 누락 방지
- Logical Reset
- Hardware Reset

### 20.6. FACT_LCD_CTRL

- LCD 초기화
- IDLE 표시
- RUN 표시
- STOP 표시
- DONE 표시
- ERROR 표시
- 현재 수량 표시
- 목표 수량 표시
- LCD 명령 타이밍
- LCD 데이터 타이밍
- 표시 안정성
- RESET 동작

### 20.7. FACT_LED_CTRL

- IDLE LED
- RUN LED
- STOP LED
- DONE LED
- ERROR LED
- Motor Enable LED
- CW LED
- CCW LED
- LED 출력 극성

상세 Test Case ID와 합격 기준은
FACT_11_RTL_Verification_Plan.md를 기준으로 관리한다.

---

## 21. 개발 일정

### 21.1. Day 0 — 사전 개발

| Date | Task |
|---|---|
| 2026.12.06 | Peripheral README 작성 |
| 2026.12.06 | FACT_TIMER RTL 초안 작성 |
| 2026.12.06 | FACT_STEP_MOTOR RTL 초안 작성 |
| 2026.12.06 | GitHub 등록 |

### 21.2. 10일 개발 일정안

| Day | Date | Developer B Task |
|---:|---|---|
| Day 1 | 2026.12.07 | 개발환경 및 인터페이스 확인 |
| Day 2 | 2026.12.08 | FACT_TIMER / FACT_INPUT_CTRL |
| Day 3 | 2026.12.09 | FACT_SEG_CTRL |
| Day 4 | 2026.12.10 | FACT_STEP_MOTOR |
| Day 5 | 2026.12.11 | FACT_PIEZO_CTRL |
| Day 6 | 2026.12.12 | FACT_LCD_CTRL |
| REST | 2026.12.13 | 휴식 |
| Day 7 | 2026.12.14 | Peripheral 통합 / TB_FACT_TOP |
| Day 8 | 2026.12.15 | FPGA 통합 검증 |
| Day 9 | 2026.12.16 | 오류 수정 및 Regression |
| Day 10 | 2026.12.17 | 최종 검증 및 발표 준비 |

### 21.3. Gantt Chart

```mermaid
gantt
    title F.A.C.T. Developer B Development Schedule
    dateFormat YYYY-MM-DD
    axisFormat %m/%d

    section Preliminary
    README and RTL Draft       :2026-12-06, 1d

    section Environment
    Environment Setup          :2026-12-07, 1d

    section Peripheral RTL
    TIMER and INPUT            :2026-12-08, 1d
    SEGMENT                    :2026-12-09, 1d
    STEP MOTOR                 :2026-12-10, 1d
    PIEZO                      :2026-12-11, 1d
    LCD                        :2026-12-12, 1d

    section Rest
    REST                       :2026-12-13, 1d

    section Integration
    Peripheral Integration     :2026-12-14, 1d
    FPGA Integration Test      :2026-12-15, 1d
    Debug and Regression       :2026-12-16, 1d
    Final Verification         :2026-12-17, 1d
```

개발 일정은 초기 계획이며
Developer A와 B의 공동 검토 후 확정한다.

---

## 22. 개발 진행 현황

### 22.1. RTL Development Status

| Module | RTL | TB | DO | FPGA Test TOP | Status |
|---|---|---|---|---|---|
| FACT_TIMER | Pending | Pending | Pending | Pending | PENDING |
| FACT_INPUT_CTRL | Pending | Pending | Pending | Pending | PENDING |
| FACT_SEG_CTRL | Pending | Pending | Pending | Pending | PENDING |
| FACT_STEP_MOTOR | Pending | Pending | Pending | Pending | PENDING |
| FACT_PIEZO_CTRL | Pending | Pending | Pending | Pending | PENDING |
| FACT_LCD_CTRL | Pending | Pending | Pending | Pending | PENDING |
| FACT_LED_CTRL | Pending | Pending | Pending | Pending | OPTIONAL |

### 22.2. 개발 상태 정의

| Status | Description |
|---|---|
| PENDING | 개발 대기 |
| IN_PROGRESS | 개발 진행 |
| COMPILE_PASS | Compilation 성공 |
| SIM_PASS | Simulation 성공 |
| FPGA_PENDING | 실제 보드 검증 대기 |
| FPGA_PASS | 실제 보드 검증 성공 |
| REVIEW | 코드 및 결과 검토 |
| COMPLETE | 개발 완료 |
| FAIL | 검증 실패 |
| BLOCKED | 선행 작업 또는 문제로 진행 불가 |
| OPTIONAL | 선택 개발 대상 |

### 22.3. 개발 진행률

```text
Mandatory RTL Modules : 6
Optional RTL Modules  : 1

Registered RTL       : 0
Simulation PASS      : 0
FPGA PASS            : 0
Completed Modules    : 0
```

소스 등록 진행률과 실제 검증 진행률은 구분하여 관리한다.

---

## 23. GitHub 관리 기준

### 23.1. Repository

| 항목 | 내용 |
|---|---|
| Repository | SangYoonKim1974/FACT |
| Branch | main |
| RTL Directory | rtl/peripheral |
| Simulation Directory | simulation/peripheral |
| Quartus Directory | quartus/peripheral_test |
| Test Result Directory | test_results/developer_b |

### 23.2. 개발 및 등록 절차

```mermaid
flowchart TD
    START["Development Start"]
    PULL["Git Pull"]
    DESIGN["RTL Design"]
    SIM["ModelSim Test"]
    COMP["Quartus Compilation"]
    BOARD["FPGA Board Test"]
    DOC["Test Result"]
    REVIEW["Review"]
    COMMIT["Git Commit"]
    PUSH["Git Push"]
    END["Shared Repository Updated"]

    START --> PULL
    PULL --> DESIGN
    DESIGN --> SIM
    SIM --> COMP
    COMP --> BOARD
    BOARD --> DOC
    DOC --> REVIEW
    REVIEW --> COMMIT
    COMMIT --> PUSH
    PUSH --> END
```

초기 설계 단계에서는 검증 전 RTL도
DRAFT 상태로 등록할 수 있다.

검증되지 않은 파일을 COMPLETE로 표시하지 않는다.

### 23.3. Git 명령어 예시

```bash
git status

git pull --rebase origin main

git add rtl/peripheral/FACT_TIMER.v

git diff --cached

git commit -m "feat: Add FACT_TIMER RTL V1.0"

git pull --rebase origin main

git push origin main

git status
```

### 23.4. Commit Message 예시

```text
docs: Add peripheral RTL README V1.0

feat: Add FACT_TIMER RTL V1.0

feat: Add FACT_STEP_MOTOR RTL V1.0

test: Add FACT_TIMER Testbench V1.0

test: Add FACT_STEP_MOTOR Testbench V1.0

test: Add peripheral ModelSim script

fix: Correct step motor direction control

docs: Add peripheral FPGA test result
```

### 23.5. 협업 관리 기준

- 작업 시작 전 Git Pull을 수행한다.
- Git Pull 전 작업 상태를 확인한다.
- Developer A와 B의 담당 파일을 구분한다.
- 동일한 파일을 동시에 수정하지 않는다.
- 인터페이스 변경은 공동 검토한다.
- 변경 파일만 선택하여 Commit한다.
- Force Push를 사용하지 않는다.
- 자동 생성 임시 파일은 GitHub 등록에서 제외한다.
- 외부 실습 소스는 공개 저장소 등록 권한을 확인한다.
- 검증 결과 및 변경 이력을 기록한다.

---

## 24. 개발 완료 기준

### 24.1. Definition of Done

각 Peripheral RTL 모듈은 다음 조건을 충족한 경우
개발 완료로 판단한다.

- [ ] RTL 설계 완료
- [ ] Verilog HDL 소스 작성 완료
- [ ] Port Definition 검토 완료
- [ ] Testbench 작성 완료
- [ ] ModelSim Script 작성 완료
- [ ] ModelSim 필수 Test Case PASS
- [ ] FAIL Count 0
- [ ] FPGA Test TOP 작성 완료
- [ ] Pin Assignment 확인 완료
- [ ] Clock 설정 확인 완료
- [ ] Quartus Compilation 성공
- [ ] 중요 Warning 및 Timing 검토 완료
- [ ] FPGA Download 성공
- [ ] 실제 보드 검증 완료
- [ ] RESET 검증 완료
- [ ] 예외 상황 검증 완료
- [ ] 테스트 결과 문서 작성 완료
- [ ] GitHub 등록 완료
- [ ] Developer A/B 공동 검토 완료

---

## 25. 확인 필요 사항

| No. | 확인 항목 | Status |
|---:|---|---|
| 1 | FPGA Device 모델명 | TBD |
| 2 | 시스템 클럭 주파수 | TBD |
| 3 | Clock Select SW 전체 주파수 | TBD |
| 4 | BUS SW Pin Assignment | TBD |
| 5 | KEY 입력 방식 및 Pin Assignment | TBD |
| 6 | KEY 및 BUS SW 신호 극성 | TBD |
| 7 | Step Motor Pin Assignment | TBD |
| 8 | Step Motor 물리적 CW/CCW 방향 | TBD |
| 9 | Step Motor 안전 정지 출력값 | TBD |
| 10 | Step Motor 허용 동작 속도 | TBD |
| 11 | PIEZO Pin Assignment | TBD |
| 12 | PIEZO 알림 주파수 및 시간 | TBD |
| 13 | LCD 또는 VFD 장치 사양 | TBD |
| 14 | LCD Pin Assignment | TBD |
| 15 | LCD 초기화 및 전송 타이밍 | TBD |
| 16 | LED Pin Assignment | TBD |
| 17 | LED 출력 극성 | TBD |
| 18 | 7-Segment 출력 극성 및 자리 순서 | TBD |
| 19 | FPGA I/O Standard | TBD |
| 20 | Developer A/B 인터페이스 승인 | TBD |

미확정 항목은 실제 보드와 기존 실습 프로젝트를
확인한 후 확정한다.

---

## 26. 향후 확장 계획

### Phase 1 — F.A.C.T. V1.0

- 버튼 기반 제품 감지
- 생산 수량 관리
- Step Motor 기반 이송 제어
- 7-Segment 수량 표시
- PIEZO 알림
- LCD 상태 표시
- UART 통신 연동

### Phase 2 — Sensor Integration

- 실제 제품 감지 센서 연동
- 센서 입력 인터페이스
- 제품 이송 상태 감지
- 생산 오류 감지

### Phase 3 — AI Integration

- PC 기반 AI 분석
- 영상 기반 제품 인식
- 생산 데이터 수집
- 생산량 및 오류 예측
- UART 기반 FPGA와 AI 시스템 연동

```mermaid
flowchart LR
    P1["Phase 1<br/>FPGA Control"]
    P2["Phase 2<br/>Sensor Integration"]
    P3["Phase 3<br/>AI Integration"]

    P1 --> P2
    P2 --> P3

    classDef phase1 fill:#DCFCE7,stroke:#16A34A,color:#000
    classDef future fill:#DBEAFE,stroke:#2563EB,color:#000

    class P1 phase1
    class P2,P3 future
```

Phase 2 및 Phase 3는 V1.0 개발 완료 이후
별도의 확장 개발 범위로 검토한다.

---

## 27. 관련 문서

### 27.1. 상위 README

- [F.A.C.T. Project README](../../README.md)
- [RTL Development README](../README.md)

### 27.2. 프로젝트 설계 문서

| Document | Link |
|---|---|
| Project Direction | [FACT_01](../../docs/FACT_01_Project_Direction.md) |
| Project Plan | [FACT_02](../../docs/FACT_02_Project_Plan.md) |
| Development WBS | [FACT_03](../../docs/FACT_03_Development_WBS.md) |
| System Requirements | [FACT_04](../../docs/FACT_04_System_Requirements.md) |
| System Test Scenarios | [FACT_04 Test](../../docs/FACT_04_System_Test_Scenarios.md) |
| System Architecture | [FACT_05](../../docs/FACT_05_System_Architecture.md) |
| Environment Checklist | [FACT_07](../../docs/FACT_07_Development_Environment_Checklist.md) |
| RTL Work Assignment | [FACT_08](../../docs/FACT_08_RTL_Work_Assignment.md) |
| RTL Interface Definition | [FACT_09](../../docs/FACT_09_RTL_Interface_Definition.md) |
| RTL Design Standard | [FACT_10](../../docs/FACT_10_RTL_Design_Standard.md) |
| RTL Verification Plan | [FACT_11](../../docs/FACT_11_RTL_Verification_Plan.md) |

### 27.3. RTL 개발 영역

- [Core RTL](../core/)
- [System RTL](../system/)
- [Communication RTL](../communication/)
- [Peripheral RTL](./)
- [Top-Level RTL](../top/)

---

## 28. 변경 이력

| Version | Date | Developer | Description |
|---|---|---|---|
| V1.0 | 2026.12.06 | Developer B Area | Initial Peripheral RTL Development README |

---

## F.A.C.T. Project

**FPGA-based Automation Control Technology**

Developer B — Peripheral & I/O Control

HBE-Combo III | Verilog HDL | Quartus II | ModelSim

---

**END OF DOCUMENT**
