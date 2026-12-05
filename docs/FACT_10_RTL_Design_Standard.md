# F.A.C.T. V1.0 RTL 설계 표준 정의서

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

---

## 1. 문서 정보

| 항목 | 내용 |
|---|---|
| 프로젝트명 | F.A.C.T. |
| 프로젝트 버전 | V1.0 |
| 문서명 | RTL Design Standard |
| 파일명 | FACT_10_RTL_Design_Standard.md |
| 문서 버전 | V1.0 |
| 개발 단계 | DAY 1 — STEP 9 |
| 작성일 | 2026.12.05 |
| 개발 인원 | 2명 |
| FPGA Board | HBE-Combo III 2대 |
| RTL Development Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim |
| Design Language | Verilog-2001 HDL |
| Git Branch | main |
| 문서 상태 | 공동 검토 및 승인 예정 |

---

## 2. 문서 작성 목적

본 문서는 F.A.C.T. V1.0 프로젝트의
RTL 개발 표준 및 코딩 규칙을 정의한다.

개발자 A와 개발자 B는 각각 독립적인
Quartus 개발환경 및 HBE-Combo III FPGA 보드를
이용하여 RTL 개발과 검증을 수행한다.

개발자별 RTL 구현 방식은 독립적으로 관리하되,
공통 인터페이스와 설계 표준은 동일하게 적용한다.

### 2.1. 주요 목표

- RTL 소스 코드 일관성 확보
- 개발자 간 설계 방식 표준화
- Verilog HDL 합성 호환성 확보
- Clock 및 RESET 구조 통일
- 비동기 입력 처리 안정성 확보
- FSM 및 Counter 설계 표준화
- RTL 모듈 재사용성 확보
- ModelSim 검증 편의성 확보
- FPGA 실제 보드 검증 지원
- 시스템 통합 오류 최소화
- GitHub 기반 개발 이력 관리
- 향후 기능 확장 및 유지보수 지원

### 2.2. 적용 범위

본 문서는 다음 개발 산출물에 적용한다.

- RTL Source Code
- Verilog Testbench
- Quartus Project
- FPGA Pin Assignment
- Timing Constraint
- Simulation Result
- FPGA Board Test Result
- RTL Development Log
- GitHub Commit

### 2.3. 개발 우선순위

| Priority | Design Goal |
|---:|---|
| 1 | 기능 정확성 |
| 2 | 동작 안정성 |
| 3 | 인터페이스 호환성 |
| 4 | 검증 편의성 |
| 5 | 소스 코드 가독성 |
| 6 | RTL 재사용성 |
| 7 | FPGA Resource 최적화 |
| 8 | 향후 AI 기능 확장성 |

F.A.C.T. V1.0에서는 기능 정확성과
시스템 안정성을 최우선으로 한다.

---

## 3. RTL 개발 표준 구성도

### 3.1. Level 0 — 전체 개발 절차

```mermaid
flowchart TD
    A["System Requirements"]
    B["RTL Work Assignment"]
    C["RTL Interface Definition"]
    D["RTL Design Standard"]

    A --> B --> C --> D

    D --> DEV_A["Developer A"]
    D --> DEV_B["Developer B"]

    DEV_A --> RTL_A["Core and Communication RTL"]
    DEV_B --> RTL_B["Peripheral and I/O RTL"]

    RTL_A --> SIM_A["ModelSim Verification"]
    RTL_B --> SIM_B["ModelSim Verification"]

    SIM_A --> FPGA_A["HBE-Combo III Board A"]
    SIM_B --> FPGA_B["HBE-Combo III Board B"]

    FPGA_A --> REVIEW_A["Module Review"]
    FPGA_B --> REVIEW_B["Module Review"]

    REVIEW_A --> GIT["GitHub main"]
    REVIEW_B --> GIT

    GIT --> TOP["FACT_TOP Integration"]
    TOP --> TEST["System Verification"]
    TEST --> FINAL["FACT V1.0"]
```

### 3.2. Level 1 — 설계 표준 바로가기

| No. | 설계 표준 | 상세 내용 |
|---:|---|---|
| 01 | 개발환경 표준 | [상세 보기](#std-01) |
| 02 | 프로젝트 및 폴더 관리 | [상세 보기](#std-02) |
| 03 | RTL 파일 명명 규칙 | [상세 보기](#std-03) |
| 04 | RTL Header 및 주석 | [상세 보기](#std-04) |
| 05 | Port 및 Signal 명명 규칙 | [상세 보기](#std-05) |
| 06 | Wire 및 Register | [상세 보기](#std-06) |
| 07 | Assignment 설계 표준 | [상세 보기](#std-07) |
| 08 | 조합논리 설계 | [상세 보기](#std-08) |
| 09 | 순차논리 설계 | [상세 보기](#std-09) |
| 10 | Clock 설계 | [상세 보기](#std-10) |
| 11 | RESET 설계 | [상세 보기](#std-11) |
| 12 | Clock Enable 설계 | [상세 보기](#std-12) |
| 13 | FSM 설계 | [상세 보기](#std-13) |
| 14 | Counter 설계 | [상세 보기](#std-14) |
| 15 | Parameter 설계 | [상세 보기](#std-15) |
| 16 | 비동기 입력 및 CDC | [상세 보기](#std-16) |
| 17 | Debounce 및 Edge Detection | [상세 보기](#std-17) |
| 18 | Latch 및 RTL 오류 방지 | [상세 보기](#std-18) |
| 19 | UART 설계 표준 | [상세 보기](#std-19) |
| 20 | 주변장치 설계 표준 | [상세 보기](#std-20) |
| 21 | TOP Module 설계 | [상세 보기](#std-21) |
| 22 | Quartus 합성 표준 | [상세 보기](#std-22) |
| 23 | Pin Assignment 및 Timing | [상세 보기](#std-23) |
| 24 | Testbench 설계 표준 | [상세 보기](#std-24) |
| 25 | RTL Source Template | [상세 보기](#std-25) |
| 26 | GitHub 형상 관리 | [상세 보기](#std-26) |
| 27 | RTL 코드 검토 | [상세 보기](#std-27) |
| 28 | RTL 개발 완료 기준 | [상세 보기](#std-28) |

---

<a name="std-01"></a>

## 4. 개발환경 표준

<details>
<summary><b>개발환경 표준 상세 보기</b></summary>

### 4.1. 공통 개발환경

| Item | Standard |
|---|---|
| FPGA Board | HBE-Combo III |
| Board Quantity | 2 |
| RTL Tool | Quartus II 13.0.1 SP1 Web Edition |
| Simulation | ModelSim |
| HDL | Verilog-2001 |
| Source Extension | .v |
| Testbench Extension | .v |
| Timing Constraint | .sdc |
| Quartus Setting | .qsf |
| Quartus Project | .qpf |
| Documentation | Markdown |
| Version Control | Git |
| Remote Repository | GitHub |
| Branch | main |
| Text Encoding | UTF-8 |

### 4.2. 개발자별 개발환경

| Item | Developer A | Developer B |
|---|---|---|
| Development PC | 독립 PC | 독립 PC |
| FPGA Board | Board A | Board B |
| Quartus Project | FACT_CORE_TEST | FACT_PERIPHERAL_TEST |
| RTL Development | 독립 개발 | 독립 개발 |
| Simulation | 개별 수행 | 개별 수행 |
| FPGA Test | 개별 수행 | 개별 수행 |
| GitHub Branch | main | main |
| Integration | 공동 검증 | 공동 검증 |

### 4.3. 개발환경 관리 원칙

- 각 개발자는 자신의 PC에서 RTL을 개발한다.
- 각 개발자는 자신의 FPGA 보드에서 테스트한다.
- 개발자별 Quartus 프로젝트는 독립적으로 관리한다.
- 검증된 RTL 및 테스트 결과를 GitHub에 등록한다.
- 동일한 RTL 파일을 두 개발자가 동시에 수정하지 않는다.
- 공통 인터페이스 변경은 사전 협의한다.
- 최종 통합 프로젝트는 별도로 관리한다.

</details>

---

<a name="std-02"></a>

## 5. 프로젝트 및 폴더 관리 표준

<details>
<summary><b>프로젝트 및 폴더 관리 상세 보기</b></summary>

### 5.1. GitHub Repository 구조

```text
FACT/
│
├── README.md
│
├── docs/
├── rtl/
├── simulation/
├── quartus/
├── test_results/
├── development_log/
├── presentation/
├── references/
├── images/
└── cadence/
```

### 5.2. RTL 폴더 구성 제안

```text
rtl/
│
├── common/
│   ├── FACT_RESET_SYNC.v
│   └── FACT_STATE_DEFS.vh
│
├── core/
│   ├── FACT_ALU.v
│   ├── FACT_REG.v
│   ├── FACT_FSM.v
│   └── FACT_CMD_CTRL.v
│
├── communication/
│   ├── FACT_UART_RX.v
│   ├── FACT_UART_TX.v
│   └── FACT_STATUS_TX.v
│
├── peripheral/
│   ├── FACT_INPUT_CTRL.v
│   ├── FACT_TIMER.v
│   ├── FACT_SEG_CTRL.v
│   ├── FACT_STEP_MOTOR.v
│   ├── FACT_PIEZO_CTRL.v
│   ├── FACT_LCD_CTRL.v
│   └── FACT_LED_CTRL.v
│
└── top/
    └── FACT_TOP.v
```

위 구조는 RTL 파일의 역할별 관리를 위한
권장 구조이며 최종 폴더 구성은 공동 협의한다.

FACT_RESET_SYNC.v 및 FACT_STATE_DEFS.vh는
공통 설계 일관성을 위한 추가 제안 파일이다.

### 5.3. Simulation 폴더 구성

```text
simulation/
│
├── core/
├── communication/
├── peripheral/
├── integration/
└── scripts/
```

### 5.4. Quartus 폴더 구성

```text
quartus/
│
├── developer_a/
│   └── FACT_CORE_TEST/
│
├── developer_b/
│   └── FACT_PERIPHERAL_TEST/
│
└── integration/
    └── FACT_TOP/
```

개별 Quartus 프로젝트는 우선 로컬에서 관리한다.

재현 가능한 개발환경 공유가 필요한 경우
QPF, QSF, SDC 및 필요한 소스 설정을 등록한다.

### 5.5. Test Result 폴더 구성

```text
test_results/
│
├── developer_a/
├── developer_b/
└── integration/
```

### 5.6. Development Log 폴더 구성

```text
development_log/
│
├── developer_a/
├── developer_b/
└── integration/
```

### 5.7. 관리 원칙

- RTL 소스의 기준 위치는 rtl/ 폴더이다.
- Quartus 프로젝트에서 RTL 원본을 참조하도록 한다.
- 동일한 RTL의 불필요한 복사본을 생성하지 않는다.
- 개발자별 테스트 결과를 구분하여 저장한다.
- 자동 생성 파일과 원본 소스 파일을 구분한다.
- 기존 폴더 구조 변경은 두 개발자가 협의한다.

</details>

---

<a name="std-03"></a>

## 6. RTL 파일 명명 규칙

<details>
<summary><b>RTL 파일 명명 규칙 상세 보기</b></summary>

### 6.1. 기본 명명 형식

```text
FACT_<FUNCTION>.v
```

### 6.2. RTL 파일 및 모듈명

| File Name | Module Name |
|---|---|
| FACT_ALU.v | FACT_ALU |
| FACT_REG.v | FACT_REG |
| FACT_FSM.v | FACT_FSM |
| FACT_CMD_CTRL.v | FACT_CMD_CTRL |
| FACT_UART_RX.v | FACT_UART_RX |
| FACT_UART_TX.v | FACT_UART_TX |
| FACT_STATUS_TX.v | FACT_STATUS_TX |
| FACT_INPUT_CTRL.v | FACT_INPUT_CTRL |
| FACT_TIMER.v | FACT_TIMER |
| FACT_SEG_CTRL.v | FACT_SEG_CTRL |
| FACT_STEP_MOTOR.v | FACT_STEP_MOTOR |
| FACT_PIEZO_CTRL.v | FACT_PIEZO_CTRL |
| FACT_LCD_CTRL.v | FACT_LCD_CTRL |
| FACT_LED_CTRL.v | FACT_LED_CTRL |
| FACT_TOP.v | FACT_TOP |

### 6.3. Testbench 명명 규칙

```text
TB_<RTL_MODULE>.v
```

예시:

```text
TB_FACT_ALU.v
TB_FACT_REG.v
TB_FACT_FSM.v
TB_FACT_UART_RX.v
TB_FACT_UART_TX.v
TB_FACT_STEP_MOTOR.v
TB_FACT_TOP.v
```

Testbench 내부 Module 이름도
파일 이름과 동일하게 작성한다.

### 6.4. 테스트용 TOP 명명 규칙

```text
FACT_ALU_TEST_TOP.v
FACT_UART_TEST_TOP.v
FACT_MOTOR_TEST_TOP.v
FACT_SEG_TEST_TOP.v
FACT_CORE_TEST_TOP.v
FACT_PERIPHERAL_TEST_TOP.v
```

개별 테스트용 TOP과 최종 FACT_TOP을 구분한다.

### 6.5. 파일 버전 관리

권장 방식:

```text
FACT_ALU.v
```

비권장 방식:

```text
FACT_ALU_V1.v
FACT_ALU_V2.v
FACT_ALU_FINAL.v
FACT_ALU_FINAL_REAL.v
```

소스 버전은 Header 및 Git Commit으로 관리한다.

이전 버전 확인은 Git History를 이용한다.

</details>

---

<a name="std-04"></a>

## 7. RTL Header 및 주석 표준

<details>
<summary><b>RTL Header 및 주석 상세 보기</b></summary>

### 7.1. 공통 Header

모든 RTL 소스 파일 상단에
다음 형식의 Header를 작성한다.

```verilog
/* =========================================================
 * Project     : F.A.C.T.
 * Description : FPGA-based Automation Control Technology
 * File Name   : FACT_ALU.v
 * Module Name : FACT_ALU
 * Version     : V1.0
 * Author      : Developer A
 * Date        : YYYY.MM.DD
 *
 * Board       : HBE-Combo III
 * Tool        : Quartus II 13.0.1 SP1
 * Language    : Verilog-2001
 *
 * Function
 * 1. Production Count Increment
 * 2. Target Count Comparison
 * 3. Overflow Prevention
 *
 * Reference
 * FACT_09_RTL_Interface_Definition.md
 * FACT_10_RTL_Design_Standard.md
 *
 * Revision History
 * V1.0 : Initial Implementation
 * ========================================================= */
```

### 7.2. RTL 소스 내부 구성 순서

```text
01. File Header
02. Module Declaration
03. Parameter Declaration
04. Input / Output Ports
05. Local Parameter
06. Internal Wire Declaration
07. Internal Register Declaration
08. Combinational Logic
09. Sequential Logic
10. Module Instantiation
11. End Module
```

ANSI Style Port Declaration을 사용하는 경우
Parameter와 Port는 Module 선언부에 작성한다.

### 7.3. 구분 주석

```verilog
// =====================================================
// 1. PARAMETER
// =====================================================

// =====================================================
// 2. INTERNAL SIGNAL
// =====================================================

// =====================================================
// 3. COMBINATIONAL LOGIC
// =====================================================

// =====================================================
// 4. SEQUENTIAL LOGIC
// =====================================================
```

### 7.4. 주석 작성 원칙

- 주요 기능을 설명한다.
- 설계 의도를 설명한다.
- 신호의 Active Level을 설명한다.
- 중요한 타이밍 조건을 설명한다.
- 특수한 예외 처리 조건을 설명한다.
- 소스 수정 시 관련 주석도 함께 수정한다.
- 기존 실습 소스를 활용한 경우 출처를 기록한다.

기존 실습 소스는 GitHub 공개 등록이 허용된
자료인지 확인한 후 활용한다.

</details>

---

<a name="std-05"></a>

## 8. Port 및 Signal 명명 규칙

<details>
<summary><b>Port 및 Signal 명명 규칙 상세 보기</b></summary>

### 8.1. Module 이름

대문자와 Underscore를 사용한다.

```verilog
FACT_ALU
FACT_FSM
FACT_UART_RX
FACT_STEP_MOTOR
```

### 8.2. 외부 FPGA Port

기존 보드 Port 이름을 유지한다.

```verilog
CLK
RESETN
RXD
TXD
SEG_COM
SEG_DATA
MOTOR_DATA
LCD_DATA
LCD_E
LCD_RS
LCD_RW
PIEZO
LED
```

### 8.3. 내부 Signal

소문자와 Underscore를 사용한다.

```verilog
current_count
target_count
system_state
motor_enable
motor_dir
count_update_en
```

### 8.4. Signal Suffix

| Suffix | Meaning | Example |
|---|---|---|
| _en | Enable | scan_en |
| _enable | Device Enable | motor_enable |
| _pulse | 1 Clock Pulse | done_pulse |
| _req | Request | status_req |
| _valid | Valid Data | rx_valid |
| _busy | Busy Status | tx_busy |
| _done | Completion | tx_done |
| _count | Count Data | current_count |
| _state | State Data | system_state |
| _next | Next Value | state_next |
| _prev | Previous Value | button_prev |
| _sync | Synchronized Signal | button_sync |
| _n | Active Low | reset_n |

### 8.5. Parameter 이름

대문자를 사용한다.

```verilog
CLK_FREQ_HZ
BAUD_RATE
MAX_COUNT
DEBOUNCE_CYCLES
MOTOR_STEP_HZ
```

### 8.6. Instance 이름

```text
u_<function>
```

예시:

```verilog
u_alu
u_reg
u_fsm
u_uart_rx
u_uart_tx
u_step_motor
```

### 8.7. Port 작성 기준

ANSI Style을 사용한다.

```verilog
module FACT_EXAMPLE (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire [3:0] data_in,
    input  wire       data_en,

    output reg  [3:0] data_out
);
```

공통 Port 이름 및 데이터 폭은
FACT_09에서 정의한 내용을 우선 적용한다.

</details>

---

<a name="std-06"></a>

## 9. Wire 및 Register 사용 표준

<details>
<summary><b>Wire 및 Register 상세 보기</b></summary>

### 9.1. Wire 사용

다음 용도로 wire를 사용한다.

- Continuous Assignment
- Module 간 연결
- Module Output 연결
- 조합논리 연결 신호

```verilog
wire target_valid;

assign target_valid = (target_count != 4'd0);
```

### 9.2. Register 사용

always Block 내부에서 값을 할당하는
신호는 reg로 선언한다.

```verilog
reg [3:0] current_count;

always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
        current_count <= 4'd0;
    else if (count_update_en)
        current_count <= next_count;
end
```

### 9.3. Wire 및 Register 구분

| Type | Assignment | Usage |
|---|---|---|
| wire | assign | Continuous Logic |
| wire | Module Output | Interconnection |
| reg | always @(*) | Procedural Combinational Logic |
| reg | always @(posedge CLK) | Sequential Logic |

reg 선언이 반드시 물리적인 Flip-Flop을
의미하는 것은 아니다.

합성되는 회로 구조는 always Block의
동작 방식에 따라 결정된다.

### 9.4. Implicit Net 방지

신호를 사용하기 전에 명시적으로 선언한다.

필요한 경우 다음 Directive를 사용한다.

```verilog
`default_nettype none
```

파일 마지막에는 다음과 같이 복원한다.

```verilog
`default_nettype wire
```

기존 IP 및 실습 소스와의 호환성은
Quartus와 ModelSim에서 확인한다.

### 9.5. Multiple Driver 방지

하나의 Register는 하나의 always Block에서
관리하는 것을 원칙으로 한다.

하나의 wire를 여러 Module Output에서
동시에 구동하지 않는다.

</details>

---

<a name="std-07"></a>

## 10. Assignment 설계 표준

<details>
<summary><b>Blocking 및 Non-blocking 상세 보기</b></summary>

### 10.1. Blocking Assignment

조합논리 always Block에서는
Blocking Assignment를 사용한다.

```verilog
always @(*)
begin
    result = data_a + data_b;
end
```

### 10.2. Non-blocking Assignment

순차논리 always Block에서는
Non-blocking Assignment를 사용한다.

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
        result <= 4'd0;
    else
        result <= data_in;
end
```

### 10.3. Continuous Assignment

```verilog
assign target_valid = (target_count != 4'd0);
```

### 10.4. 적용 기준

| Logic Type | Assignment |
|---|---|
| Combinational always | = |
| Sequential always | <= |
| Continuous Logic | assign |

### 10.5. 금지 사항

- 순차논리에서 불필요한 Blocking Assignment 사용
- 동일 신호에 Blocking과 Non-blocking 혼용
- 여러 always Block에서 동일 Register 갱신
- 합성 RTL에서 시간 지연을 위한 #delay 사용

</details>

---

<a name="std-08"></a>

## 11. 조합논리 설계 표준

<details>
<summary><b>Combinational Logic 상세 보기</b></summary>

### 11.1. 기본 구조

```verilog
always @(*)
begin
    result = 4'd0;

    case (select)
        2'b00: result = data_a;
        2'b01: result = data_b;
        2'b10: result = data_a + data_b;
        2'b11: result = data_a - data_b;

        default: result = 4'd0;
    endcase
end
```

위 코드는 4-bit 연산 예시이며
범위를 초과하는 결과는 잘릴 수 있다.

실제 수량 연산에는 FACT_ALU의
포화 연산 정책을 적용한다.

### 11.2. 기본값 설정

always Block 시작 시
필요한 Output에 기본값을 설정한다.

모든 실행 경로에서 Output 값이
결정되도록 작성한다.

### 11.3. Sensitivity List

다음 방식을 사용한다.

```verilog
always @(*)
```

수동 Sensitivity List 누락에 따른
Simulation 불일치를 방지한다.

### 11.4. case 문 작성 기준

- default 구문을 작성한다.
- 상태 및 명령값을 명확하게 정의한다.
- 불필요한 casex 사용을 금지한다.
- X 또는 Z 값을 정상 데이터로 처리하지 않는다.

### 11.5. 적용 대상

- FACT_ALU
- FSM Next State Logic
- FSM Output Decode
- 7-Segment Decoder
- LED Decoder
- UART Command Decode

</details>

---

<a name="std-09"></a>

## 12. 순차논리 설계 표준

<details>
<summary><b>Sequential Logic 상세 보기</b></summary>

### 12.1. 기본 구조

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        data_reg <= 4'd0;
    end
    else
    begin
        if (data_en)
            data_reg <= data_in;
    end
end
```

### 12.2. 설계 원칙

- 공통 CLK의 Rising Edge를 사용한다.
- Active Low RESETN을 사용한다.
- Non-blocking Assignment를 사용한다.
- RESET 초기값을 명확하게 정의한다.
- Enable이 비활성화되면 기존 값을 유지한다.
- Register 갱신 우선순위를 명확하게 정의한다.

### 12.3. Register 우선순위

```text
Hardware RESET
    >
Logical RESET
    >
Valid Update
    >
Hold
```

### 12.4. 적용 대상

- FACT_REG
- FACT_FSM State Register
- FACT_TIMER
- FACT_UART_RX
- FACT_UART_TX
- FACT_INPUT_CTRL
- FACT_STEP_MOTOR
- FACT_PIEZO_CTRL
- FACT_LCD_CTRL

</details>

---

<a name="std-10"></a>

## 13. Clock 설계 표준

<details>
<summary><b>Clock Design 상세 보기</b></summary>

### 13.1. Single Clock Domain

F.A.C.T. V1.0에서는 하나의 공통 시스템
Clock을 사용하는 구조를 기본으로 한다.

```mermaid
flowchart TD
    CLK["System CLK"]

    CLK --> CORE["Core RTL"]
    CLK --> UART["UART RTL"]
    CLK --> TIMER["FACT_TIMER"]
    CLK --> INPUT["Input Controller"]
    CLK --> SEG["7-Segment Controller"]
    CLK --> MOTOR["Step Motor Controller"]
    CLK --> PIEZO["PIEZO Controller"]
    CLK --> LCD["LCD Controller"]

    TIMER --> INPUT
    TIMER --> SEG
    TIMER --> MOTOR
    TIMER --> PIEZO
    TIMER --> LCD
```

FACT_TIMER에서 각 장치로 전달하는 신호는
새로운 Clock이 아닌 Clock Enable이다.

### 13.2. Clock 주파수

| Item | Value |
|---|---|
| System Clock Frequency | TBD |
| Clock Select SW | TBD |
| Clock Source | HBE-Combo III |
| Clock Edge | Rising Edge |

실제 Clock 주파수는 보드 사양과
Clock Select SW 설정을 확인한 후 확정한다.

### 13.3. 권장 방식

```verilog
always @(posedge CLK)
begin
    if (tick_en)
        counter <= counter + 1'b1;
end
```

### 13.4. 비권장 방식

```verilog
always @(posedge counter[10])
begin
    // Derived Clock
end
```

```verilog
assign gated_clk = CLK & enable;
```

일반 RTL Logic으로 생성한 Clock을
새로운 Clock으로 사용하는 방식을 지양한다.

### 13.5. Clock 관리 원칙

- 두 개발자는 동일한 시스템 Clock 기준을 사용한다.
- Clock Select SW 설정을 테스트 결과에 기록한다.
- 실제 Clock 주파수와 RTL Parameter를 일치시킨다.
- Clock Enable을 이용하여 장치별 속도를 제어한다.
- 실제 Clock 기준으로 Timing Constraint를 작성한다.

</details>

---

<a name="std-11"></a>

## 14. RESET 설계 표준

<details>
<summary><b>RESET Design 상세 보기</b></summary>

### 14.1. RESET 종류

| RESET | Signal | Function |
|---|---|---|
| Hardware RESET | RESETN | 전체 RTL 초기화 |
| Logical RESET | cmd_reset | 생산 작업 초기화 |

### 14.2. Hardware RESET

Active Low RESET을 사용한다.

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        current_count <= 4'd0;
    end
    else
    begin
        // Normal Operation
    end
end
```

### 14.3. RESET 동기화

외부 RESET은 비동기적으로 활성화하고,
RESET 해제는 시스템 Clock에 동기화하는
방식을 권장한다.

```verilog
module FACT_RESET_SYNC (
    input  wire CLK,
    input  wire RESETN,
    output wire resetn_sync
);

    reg [1:0] reset_ff;

    always @(posedge CLK or negedge RESETN)
    begin
        if (!RESETN)
            reset_ff <= 2'b00;
        else
            reset_ff <= {reset_ff[0], 1'b1};
    end

    assign resetn_sync = reset_ff[1];

endmodule
```

### 14.4. RESET 연결 구조

```mermaid
flowchart LR
    A["Board RESETN"]
    B["FACT_RESET_SYNC"]
    C["resetn_sync"]

    A --> B --> C

    C --> CORE["Core RTL"]
    C --> UART["UART RTL"]
    C --> PERIPHERAL["Peripheral RTL"]
```

공통 RESET 동기화 모듈을 사용할 경우
FACT_TOP에서 한 번 생성하고
각 하위 모듈의 RESETN에 연결한다.

### 14.5. Logical RESET

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
        current_count <= 4'd0;
    else if (cmd_reset)
        current_count <= 4'd0;
    else if (count_update_en)
        current_count <= next_count;
end
```

Logical RESET은 Clock에 동기화된
일반 제어 신호로 처리한다.

Logical RESET으로 UART 통신 모듈 전체를
초기화하지 않는다.

### 14.6. RESET 초기값

| Signal | Initial Value |
|---|---|
| system_state | IDLE |
| current_count | 4'd0 |
| target_count | 4'd0 |
| motor_dir | 1'b0 |
| motor_enable | 1'b0 |
| done_pulse | 1'b0 |
| error_pulse | 1'b0 |
| TXD | 1'b1 |
| Step Motor | 안전 정지값 |
| PIEZO | 무음 |
| LCD | 초기화 상태 |

실제 주변장치 비활성 출력값은
보드의 Active Level을 확인한 후 확정한다.

</details>

---

<a name="std-12"></a>

## 15. Clock Enable 설계 표준

<details>
<summary><b>Clock Enable 상세 보기</b></summary>

### 15.1. 공통 Clock Enable

| Signal | Function |
|---|---|
| debounce_en | 입력 샘플링 |
| scan_en | 7-Segment Scan |
| motor_step_en | Step Motor Step |
| piezo_tick_en | PIEZO Timing |
| lcd_tick_en | LCD Timing |

### 15.2. Enable 생성 구조

```mermaid
flowchart LR
    CLK["System CLK"]
    CNT["Counter"]
    CMP["Terminal Count"]
    EN["1 Clock Enable"]

    CLK --> CNT --> CMP --> EN
```

### 15.3. 기본 구현 예시

```verilog
module FACT_TICK_EXAMPLE #(
    parameter integer DIV_COUNT = 100
)(
    input  wire CLK,
    input  wire RESETN,
    output reg  tick_en
);

    localparam integer COUNTER_WIDTH =
        (DIV_COUNT <= 1) ? 1 : $clog2(DIV_COUNT);

    reg [COUNTER_WIDTH-1:0] counter;

    always @(posedge CLK or negedge RESETN)
    begin
        if (!RESETN)
        begin
            counter <= {COUNTER_WIDTH{1'b0}};
            tick_en <= 1'b0;
        end
        else
        begin
            tick_en <= 1'b0;

            if (counter == DIV_COUNT - 1)
            begin
                counter <= {COUNTER_WIDTH{1'b0}};
                tick_en <= 1'b1;
            end
            else
            begin
                counter <= counter + 1'b1;
            end
        end
    end

endmodule
```

위 예시의 $clog2는 Verilog-2001 기본 표준에
포함되지 않으므로 실제 프로젝트에서는
Quartus 및 ModelSim 지원 여부를 확인한다.

엄격한 Verilog-2001 호환성이 필요한 경우
사용자 정의 Constant Function 또는
명시적인 Counter Width를 사용한다.

### 15.4. Enable 주기 계산

```text
DIV_COUNT = CLK_FREQ_HZ / TICK_FREQ_HZ
```

조건:

```text
CLK_FREQ_HZ > 0

TICK_FREQ_HZ > 0

TICK_FREQ_HZ <= CLK_FREQ_HZ

DIV_COUNT >= 1
```

정수 나눗셈에 따른 실제 주파수 오차를 확인한다.

DIV_COUNT가 1이면 매 Clock마다
Enable이 활성화되는 동작으로 처리한다.

### 15.5. 설계 원칙

- Enable은 시스템 Clock 기준으로 생성한다.
- Enable을 새로운 Clock으로 사용하지 않는다.
- Counter의 최대 범위를 확인한다.
- RESET 시 Counter를 초기화한다.
- 시간 관련 Parameter를 문서화한다.

</details>

---

<a name="std-13"></a>

## 16. FSM 설계 표준

<details>
<summary><b>Finite State Machine 상세 보기</b></summary>

### 16.1. 시스템 상태

| State | Value |
|---|---|
| IDLE | 3'b000 |
| RUN | 3'b001 |
| STOP | 3'b010 |
| DONE | 3'b011 |
| ERROR | 3'b100 |

FACT_09에서 정의한 상태값을 유지한다.

### 16.2. FSM 기본 구조

FSM은 다음 세 영역으로 구분하는 것을 권장한다.

```mermaid
flowchart LR
    A["Input Command"]
    B["Next State Logic"]
    C["State Register"]
    D["Output Logic"]

    A --> B
    B --> C
    C --> B
    C --> D
    A --> D
```

### 16.3. State Definition

```verilog
localparam [2:0] STATE_IDLE  = 3'b000;
localparam [2:0] STATE_RUN   = 3'b001;
localparam [2:0] STATE_STOP  = 3'b010;
localparam [2:0] STATE_DONE  = 3'b011;
localparam [2:0] STATE_ERROR = 3'b100;

reg [2:0] state_next;
```

### 16.4. State Register

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
        system_state <= STATE_IDLE;
    else
        system_state <= state_next;
end
```

### 16.5. Next State Logic

```verilog
always @(*)
begin
    state_next = system_state;

    if (cmd_reset)
    begin
        state_next = STATE_IDLE;
    end
    else if (cmd_error)
    begin
        state_next = STATE_ERROR;
    end
    else
    begin
        case (system_state)

            STATE_IDLE:
            begin
                if (cmd_start && !cmd_stop &&
                    target_valid && !target_reached)
                    state_next = STATE_RUN;
            end

            STATE_RUN:
            begin
                if (cmd_stop)
                    state_next = STATE_STOP;
                else if (target_reached)
                    state_next = STATE_DONE;
                else if (cmd_product &&
                         target_valid &&
                         next_reached)
                    state_next = STATE_DONE;
            end

            STATE_STOP:
            begin
                if (target_reached)
                    state_next = STATE_DONE;
                else if (cmd_start && !cmd_stop &&
                         target_valid)
                    state_next = STATE_RUN;
            end

            STATE_DONE:
            begin
                state_next = STATE_DONE;
            end

            STATE_ERROR:
            begin
                state_next = STATE_ERROR;
            end

            default:
            begin
                state_next = STATE_ERROR;
            end

        endcase
    end
end
```

위 코드는 FSM 구조 설명을 위한 예시이다.

STOP 상태에서 이미 목표에 도달한 경우의 처리와
잘못된 상태값에서 ERROR로 복귀하는 정책은
FACT_09와 함께 공동 검토 후 확정한다.

### 16.6. Output Logic

```verilog
assign motor_enable =
    (system_state == STATE_RUN);

assign config_en =
    (system_state == STATE_IDLE);

assign count_update_en =
    (system_state == STATE_RUN) &&
    cmd_product &&
    target_valid &&
    !target_reached &&
    !cmd_reset &&
    !cmd_error &&
    !cmd_stop;
```

### 16.7. State Entry Pulse

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        done_pulse  <= 1'b0;
        error_pulse <= 1'b0;
    end
    else
    begin
        done_pulse <=
            (system_state != STATE_DONE) &&
            (state_next == STATE_DONE);

        error_pulse <=
            (system_state != STATE_ERROR) &&
            (state_next == STATE_ERROR);
    end
end
```

### 16.8. FSM 명령 우선순위

| Priority | Command |
|---:|---|
| 1 | Hardware RESET |
| 2 | Logical RESET |
| 3 | ERROR |
| 4 | STOP |
| 5 | Product Count / Target Completion |
| 6 | START |
| 7 | Hold |

### 16.9. FSM 설계 원칙

- 상태값은 FACT_09와 일치해야 한다.
- State Register와 Next State Logic을 구분한다.
- Next State Logic에는 기본값을 설정한다.
- 정의되지 않은 상태값을 처리한다.
- ERROR 상태에서는 모터 운전을 차단한다.
- DONE 상태에서는 추가 생산 수량 증가를 차단한다.
- STOP 상태에서는 생산 수량을 유지한다.
- 최종 제품 감지와 DONE 전이를 동일 Edge에서 처리한다.
- 완료 및 오류 이벤트는 상태 진입 시 1 Clock 발생시킨다.

</details>

---

<a name="std-14"></a>

## 17. Counter 설계 표준

<details>
<summary><b>Counter Design 상세 보기</b></summary>

### 17.1. Counter 종류

| Counter | Usage |
|---|---|
| Production Counter | 생산 수량 |
| Timer Counter | Clock Enable |
| Scan Counter | 7-Segment Scan |
| Step Counter | Step Motor Sequence |
| Baud Counter | UART Timing |
| Bit Counter | UART Data Bit |
| Debounce Counter | 버튼 안정화 |
| LCD Counter | LCD Timing |
| PIEZO Counter | 알림음 제어 |

### 17.2. Counter Bit Width

Counter의 최대값을 표현할 수 있는
충분한 Bit Width를 사용한다.

| Maximum Value | Minimum Width |
|---:|---:|
| 1 | 1-bit |
| 3 | 2-bit |
| 7 | 3-bit |
| 15 | 4-bit |
| 255 | 8-bit |
| 1023 | 10-bit |
| 65535 | 16-bit |

### 17.3. Production Count

생산 수량은 4-bit를 사용한다.

```verilog
wire [3:0] next_count;

assign next_count =
    (current_count == 4'd15) ?
    4'd15 : current_count + 4'd1;
```

### 17.4. Saturation Counter

```text
12 → 13 → 14 → 15 → 15
```

생산 수량은 최대값 15에서 유지한다.

### 17.5. Wrap-around Counter

```text
0 → 1 → 2 → 3 → 0
```

Wrap-around는 다음 기능에 사용할 수 있다.

- 7-Segment Scan Index
- Step Motor Sequence Index
- Timer Counter
- UART Bit Index

### 17.6. Counter 설계 원칙

- Counter 초기값을 정의한다.
- 최대값 및 최소값을 정의한다.
- 증가 및 감소 조건을 정의한다.
- Overflow 및 Underflow를 확인한다.
- Counter Bit Width를 확인한다.
- Saturation과 Wrap-around를 구분한다.
- 불필요하게 큰 Counter 사용을 지양한다.

</details>

---

<a name="std-15"></a>

## 18. Parameter 및 Localparam 설계 표준

<details>
<summary><b>Parameter Design 상세 보기</b></summary>

### 18.1. Parameter 사용

외부 Module에서 변경할 수 있는
설정값에 Parameter를 사용한다.

```verilog
parameter integer CLK_FREQ_HZ = 0;
parameter integer BAUD_RATE   = 9600;
```

CLK_FREQ_HZ = 0은 미확정 표시이다.

실제 합성 및 Simulation 전에
유효한 Clock 주파수를 지정해야 한다.

0을 사용한 나눗셈이나 잘못된 Counter 범위가
발생하지 않도록 구현 단계에서 검증한다.

### 18.2. Localparam 사용

외부에서 변경하지 않는 내부 상수에
localparam을 사용한다.

```verilog
localparam [2:0] STATE_IDLE = 3'b000;
localparam [2:0] STATE_RUN  = 3'b001;

localparam [3:0] MAX_COUNT = 4'd15;
```

### 18.3. Parameter 전달

```verilog
FACT_UART_RX #(
    .CLK_FREQ_HZ(CLK_FREQ_HZ),
    .BAUD_RATE  (BAUD_RATE)
) u_uart_rx (
    .CLK        (CLK),
    .RESETN     (RESETN),
    .RXD        (RXD),
    .rx_data    (rx_data),
    .rx_valid   (rx_valid),
    .rx_busy    (rx_busy),
    .rx_error   (rx_error)
);
```

### 18.4. Magic Number 방지

비권장 방식:

```verilog
if (counter == 49999)
```

권장 방식:

```verilog
if (counter == DIV_COUNT - 1)
```

### 18.5. 공통 상태값 관리

상태값의 일관성을 확보하기 위해
공통 Header 파일을 사용할 수 있다.

```text
rtl/common/FACT_STATE_DEFS.vh
```

예시:

```verilog
`ifndef FACT_STATE_DEFS_VH
`define FACT_STATE_DEFS_VH

`define FACT_STATE_IDLE  3'b000
`define FACT_STATE_RUN   3'b001
`define FACT_STATE_STOP  3'b010
`define FACT_STATE_DONE  3'b011
`define FACT_STATE_ERROR 3'b100

`endif
```

공통 Header 사용 여부 및 Include Path는
두 개발자가 협의하여 확정한다.

</details>

---

<a name="std-16"></a>

## 19. 비동기 입력 및 CDC 설계 표준

<details>
<summary><b>Asynchronous Input 및 CDC 상세 보기</b></summary>

### 19.1. 비동기 입력 대상

- Push Button
- BUS Switch
- UART RXD
- 외부 센서 입력
- 외부 제어 입력

### 19.2. Synchronizer 구조

```mermaid
flowchart LR
    A["Asynchronous Input"]
    B["Flip-Flop 1"]
    C["Flip-Flop 2"]
    D["Synchronized Signal"]

    A --> B --> C --> D
```

### 19.3. 2-Stage Synchronizer

```verilog
reg sync_ff1;
reg sync_ff2;

always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        sync_ff1 <= 1'b0;
        sync_ff2 <= 1'b0;
    end
    else
    begin
        sync_ff1 <= async_input;
        sync_ff2 <= sync_ff1;
    end
end

assign input_sync = sync_ff2;
```

위 초기값은 Active High 일반 입력의 예시이다.

UART RXD는 Idle High이므로
동기화 Register 초기값을 1로 설정한다.

### 19.4. Multi-bit Input

BUS Switch와 같은 Multi-bit 입력은
각 Bit의 동기화만으로 데이터 일관성이
보장되지 않는다.

동기화 이후 일정 시간 동안 전체 Bus 값이
안정적으로 유지되는지 확인한 후 반영한다.

### 19.5. CDC 설계 원칙

- 비동기 입력을 FSM에 직접 연결하지 않는다.
- 2단 Synchronizer를 기본으로 적용한다.
- Synchronizer 첫 번째 단계의 출력을
  일반 제어 Logic에 직접 사용하지 않는다.
- 짧은 비동기 Pulse는 유실될 수 있으므로
  필요한 경우 별도의 Pulse 전달 구조를 적용한다.
- Multi-bit 데이터 일관성을 확인한다.
- 비동기 입력의 실제 Active Level을 확인한다.

2단 Synchronizer는 Metastability 발생 위험을
줄이는 구조이며 위험을 완전히 제거하지는 않는다.

</details>

---

<a name="std-17"></a>

## 20. Debounce 및 Edge Detection 설계 표준

<details>
<summary><b>Debounce 및 Edge Detection 상세 보기</b></summary>

### 20.1. 입력 처리 구조

```mermaid
flowchart LR
    A["Physical Button"]
    B["Synchronizer"]
    C["Debounce"]
    D["Edge Detection"]
    E["1 Clock Pulse"]

    A --> B --> C --> D --> E
```

### 20.2. Debounce 기준

| Item | Proposed Value |
|---|---|
| Sampling Frequency | 1000 Hz |
| Sampling Period | 1 ms |
| Stable Time | 20 ms |
| Stable Samples | 20 |

실제 보드 버튼 특성에 따라 조정한다.

### 20.3. Edge Detection

Active High로 정규화된 버튼 신호의 예시이다.

```verilog
reg button_prev;

always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
        button_prev <= 1'b0;
    else
        button_prev <= button_stable;
end

assign button_pulse =
    button_stable & ~button_prev;
```

### 20.4. 버튼 Pulse 조건

```text
Button Stable : 0 0 1 1 1 0 0 1 1
Button Pulse  : 0 0 1 0 0 0 0 1 0
```

### 20.5. RESET 해제 시 입력 보호

RESET 해제 시 버튼이 이미 눌려 있는 경우
해당 입력으로 즉시 START가 발생하지 않도록 한다.

버튼이 정상적으로 해제된 것을 확인한 후
새로운 버튼 입력을 허용하는 구조를 적용한다.

### 20.6. 검증 항목

- 버튼 1회 입력 시 Pulse 1회 발생
- 버튼 장시간 입력 시 반복 Pulse 없음
- 버튼 해제 후 재입력 가능
- 짧은 채터링 입력 제거
- RESET 해제 시 오동작 방지
- 두 개 이상 버튼 동시 입력 처리

</details>

---

<a name="std-18"></a>

## 21. Latch 및 RTL 오류 방지 표준

<details>
<summary><b>RTL 오류 방지 상세 보기</b></summary>

### 21.1. Latch 발생 방지

비권장 코드:

```verilog
always @(*)
begin
    if (enable)
        result = data_in;
end
```

enable이 0인 경우 result가 정의되지 않아
Latch가 추론될 수 있다.

권장 코드:

```verilog
always @(*)
begin
    result = 4'd0;

    if (enable)
        result = data_in;
end
```

### 21.2. Multiple Driver 방지

하나의 Register를 여러 always Block에서
동시에 할당하지 않는다.

### 21.3. Bit Width 불일치 방지

```verilog
reg [3:0] current_count;

current_count <= 4'd0;
```

상수의 Bit Width를 명확하게 작성한다.

### 21.4. Arithmetic Overflow 방지

Carry가 필요한 연산은
확장된 Bit Width를 사용한다.

```verilog
wire [4:0] sum_ext;

assign sum_ext =
    {1'b0, data_a} + {1'b0, data_b};
```

### 21.5. Signed 및 Unsigned 구분

- 기본 생산 수량은 Unsigned로 사용한다.
- Signed 연산이 필요한 경우 명시적으로 선언한다.
- Signed와 Unsigned의 혼합 연산을 주의한다.
- 비교 연산의 Bit Width를 확인한다.

### 21.6. 금지 및 주의 사항

| Item | Policy |
|---|---|
| Unintended Latch | 금지 |
| Multiple Driver | 금지 |
| Undeclared Signal | 금지 |
| Combinational Loop | 금지 |
| Uncontrolled Overflow | 금지 |
| Internal Gated Clock | 지양 |
| Unverified CDC | 금지 |
| Unconnected Required Port | 금지 |
| Unsized Arithmetic Constant | 지양 |
| casex | 지양 |
| Unnecessary Delay Statement | 합성 RTL에서 금지 |

</details>

---

<a name="std-19"></a>

## 22. UART 설계 표준

<details>
<summary><b>UART Design 상세 보기</b></summary>

### 22.1. UART 기본 설정

| Item | Value |
|---|---|
| Baud Rate | 9600 bps |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1 |
| Flow Control | None |
| Bit Order | LSB First |
| Idle Level | High |

위 설정은 FACT_09의 제안값을 기준으로 한다.

### 22.2. UART Frame

```text
Idle   Start      Data Bits          Stop

  1      0     D0 D1 D2 D3 D4 D5 D6 D7   1
```

### 22.3. UART RX 설계 기준

- RXD에 2단 Synchronizer를 적용한다.
- Start Bit를 검출한다.
- Start Bit 중앙에서 유효성을 확인한다.
- 각 Data Bit의 중앙에서 데이터를 샘플링한다.
- LSB First 방식으로 수신한다.
- Stop Bit를 확인한다.
- 정상 Frame에 대해서만 rx_valid를 발생시킨다.
- 잘못된 Frame은 폐기하고 rx_error를 발생시킨다.

### 22.4. UART TX 설계 기준

- Idle 상태에서 TXD를 High로 유지한다.
- tx_busy가 0일 때만 새 요청을 수락한다.
- tx_start 수락 시 tx_data를 저장한다.
- Start Bit를 출력한다.
- 8-bit Data를 순차적으로 출력한다.
- Stop Bit 전체 전송 시간을 확보한다.
- 전송 완료 후 tx_done을 발생시킨다.

### 22.5. UART Timing 계산

```text
CLKS_PER_BIT = CLK_FREQ_HZ / BAUD_RATE
```

실제 구현에서는 정수 분주 오차를 검토한다.

```text
Actual Baud Rate =
    CLK_FREQ_HZ / CLKS_PER_BIT
```

Clock 주파수와 Baud Rate가 확정되면
실제 통신 오차를 계산하고 검증한다.

### 22.6. UART Handshake

```mermaid
sequenceDiagram
    participant CTRL as Status Controller
    participant TX as UART TX

    CTRL->>TX: tx_data
    CTRL->>TX: tx_start
    TX-->>CTRL: tx_busy = 1
    TX-->>CTRL: tx_busy = 0
    TX-->>CTRL: tx_done
```

### 22.7. UART 물리적 연결

FPGA UART Logic Level과
RS-232 전압 Level은 서로 다르다.

HBE-Combo III의 RS-232 Transceiver 및
실제 연결 회로를 확인한다.

RS-232 전압 신호를 FPGA I/O에
직접 연결하지 않는다.

</details>

---

<a name="std-20"></a>

## 23. 주변장치 RTL 설계 표준

<details>
<summary><b>Peripheral RTL Design 상세 보기</b></summary>

### 23.1. 7-Segment

대상 모듈:

```text
FACT_SEG_CTRL.v
```

설계 기준:

- 8자리 Multiplexing
- Clock Enable 기반 Scan
- 현재 수량 4자리 표시
- 목표 수량 4자리 표시
- 숫자 Decoder와 Scan Logic 구분
- 실제 Segment Active Level 확인
- 실제 COM Active Level 확인
- 자리 전환 시 Ghosting 방지

표시 예시:

```text
Current Count    Target Count

0 0 0 3          0 0 1 0
```

### 23.2. Step Motor

대상 모듈:

```text
FACT_STEP_MOTOR.v
```

설계 기준:

- Half-Step 8상 Sequence 우선 적용
- motor_step_en 기반 Step 제어
- motor_enable 기반 운전 제어
- motor_dir 기반 방향 제어
- STOP, DONE, ERROR 상태에서 정지
- RESET 시 안전 정지
- 실제 코일 비활성값 확인

Half-Step Sequence:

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

기존 HBE-Combo III 실습 결과를 참고하되
FACT 시스템에서 다시 검증한다.

motor_enable이 비활성화되면
다음 motor_step_en을 기다리지 않고
안전 정지 출력으로 전환하도록 설계한다.

### 23.3. PIEZO

대상 모듈:

```text
FACT_PIEZO_CTRL.v
```

설계 기준:

- DONE 및 ERROR 알림음 구분
- 이벤트 Pulse를 내부 상태로 저장
- Clock Enable 기반 시간 제어
- 알림음 지속 시간 관리
- ERROR 알림 우선 처리
- RESET 시 무음 처리

### 23.4. Character LCD

대상 모듈:

```text
FACT_LCD_CTRL.v
```

설계 기준:

- LCD 초기화 Sequence 적용
- Command와 Character Data 구분
- Enable Pulse Width 확보
- Data Setup/Hold Time 확보
- 명령별 대기시간 확보
- 표시 데이터 Snapshot 적용
- 상태 변경 시 화면 갱신
- 불필요한 Clear Display 반복 방지

실제 LCD 또는 VFD 규격을 확인한 후
초기화 명령과 표시 주소를 확정한다.

### 23.5. LED

대상 모듈:

```text
FACT_LED_CTRL.v
```

설계 기준:

- 시스템 상태 표시
- 모터 운전 상태 표시
- 모터 회전 방향 표시
- 실제 Active Level 확인
- 선택 기능으로 관리

</details>

---

<a name="std-21"></a>

## 24. TOP Module 설계 표준

<details>
<summary><b>TOP Module Design 상세 보기</b></summary>

### 24.1. TOP Module 역할

FACT_TOP은 다음 역할을 수행한다.

- 외부 FPGA Port 정의
- 공통 Clock 연결
- 공통 RESET 연결
- 내부 Signal 선언
- 하위 RTL Module 연결
- 공통 Parameter 전달
- 주변장치 출력 연결

### 24.2. TOP 설계 구조

```mermaid
flowchart TD
    TOP["FACT_TOP"]

    TOP --> CORE["System Core"]
    TOP --> COMM["UART Communication"]
    TOP --> INPUT["Input Controller"]
    TOP --> TIMER["Timer"]
    TOP --> PERIPHERAL["Peripheral Controller"]

    CORE --> ALU["FACT_ALU"]
    CORE --> REG["FACT_REG"]
    CORE --> FSM["FACT_FSM"]
    CORE --> CMD["FACT_CMD_CTRL"]

    COMM --> RX["FACT_UART_RX"]
    COMM --> TX["FACT_UART_TX"]
    COMM --> STATUS["FACT_STATUS_TX"]

    PERIPHERAL --> SEG["FACT_SEG_CTRL"]
    PERIPHERAL --> MOTOR["FACT_STEP_MOTOR"]
    PERIPHERAL --> PIEZO["FACT_PIEZO_CTRL"]
    PERIPHERAL --> LCD["FACT_LCD_CTRL"]
    PERIPHERAL --> LED["FACT_LED_CTRL"]
```

### 24.3. Named Port Mapping

```verilog
FACT_ALU u_alu (
    .current_count  (current_count),
    .target_count   (target_count),
    .next_count     (next_count),
    .target_valid   (target_valid),
    .target_reached (target_reached),
    .next_reached   (next_reached),
    .overflow       (overflow)
);
```

### 24.4. Positional Port Mapping

다음 방식은 지양한다.

```verilog
FACT_ALU u_alu (
    current_count,
    target_count,
    next_count,
    target_valid,
    target_reached,
    next_reached,
    overflow
);
```

### 24.5. TOP Module 관리 원칙

- FACT_09 인터페이스를 준수한다.
- Module Instance 이름을 통일한다.
- Port Width를 확인한다.
- 공통 Parameter를 전달한다.
- 필요한 모든 입력을 연결한다.
- 미사용 Output은 의도적으로 처리한다.
- 하위 Module의 기능을 TOP에서 중복 구현하지 않는다.
- 실제 보드 입력 구조에 필요한 변환 Logic을 구분한다.

### 24.6. 통합 담당

| Role | Owner |
|---|---|
| FACT_TOP 작성 | Developer A |
| FACT_TOP 검토 | Developer B |
| Integration Testbench | Developer B |
| Integration Pin Assignment | Developer A |
| Final Board Test | Developer A/B |

</details>

---

<a name="std-22"></a>

## 25. Quartus 합성 표준

<details>
<summary><b>Quartus Synthesis 상세 보기</b></summary>

### 25.1. 개발 도구

```text
Quartus II 13.0.1 SP1 Web Edition
```

### 25.2. HDL 호환성

Verilog-2001을 기본으로 한다.

다음 기능은 기본 RTL에서 사용하지 않는다.

- SystemVerilog logic
- always_ff
- always_comb
- always_latch
- typedef enum
- SystemVerilog interface
- SystemVerilog package

필요한 경우 도구 호환성을 확인하고
공동 설계 표준을 변경한 후 적용한다.

### 25.3. 합성 RTL과 Testbench 구분

다음 항목은 일반 합성 RTL에서 사용하지 않는다.

```verilog
#10;
$display("TEST");
$monitor(...);
$finish;
$stop;
```

위 기능은 Testbench에서 사용한다.

initial 구문은 일부 FPGA 초기화 용도로
합성될 수 있으나 본 프로젝트의 일반
제어 Register는 RESET으로 초기화한다.

ROM 초기화와 같은 예외는 별도로 검토한다.

### 25.4. Quartus Compilation 확인

| Check Item | Acceptance Criteria |
|---|---|
| Analysis & Synthesis | Successful |
| Fitter | Successful |
| Assembler | Successful |
| Compilation Error | 0 |
| Critical Warning | 검토 및 해결 |
| Unintended Latch | 0 |
| Multiple Driver | 0 |
| Pin Conflict | 0 |
| Required Timing | 충족 |

### 25.5. Warning 관리

Warning 개수만으로 RTL 품질을 판단하지 않는다.

각 Warning의 원인과 영향을 검토한다.

특히 다음 Warning을 확인한다.

- Truncated Value
- Width Mismatch
- Inferred Latch
- Multiple Driver
- Unconnected Port
- Unused Signal
- Missing Clock Constraint
- Timing Requirement Not Met
- Pin Assignment Warning

의도적으로 허용한 Warning은
테스트 결과 또는 개발 로그에 기록한다.

### 25.6. Resource 확인

| Resource | Check |
|---|---|
| Logic Elements | 사용량 확인 |
| Registers | 사용량 확인 |
| Memory Bits | 사용량 확인 |
| I/O Pins | 사용량 확인 |
| PLL | 사용 여부 확인 |
| Timing Slack | 요구조건 충족 확인 |

V1.0에서는 기능 정확성을 우선하되
불필요한 Resource 사용을 방지한다.

</details>

---

<a name="std-23"></a>

## 26. Pin Assignment 및 Timing Constraint

<details>
<summary><b>Pin Assignment 및 Timing 상세 보기</b></summary>

### 26.1. Pin Assignment 관리

Pin Assignment는 QSF 파일로 관리한다.

기존 실습에서 확인한 예시:

```tcl
set_location_assignment PIN_N2 -to CLK
set_location_assignment PIN_C5 -to RESETN
```

7-Segment 예시:

```tcl
set_location_assignment PIN_T7 -to SEG_COM[0]
set_location_assignment PIN_U1 -to SEG_COM[1]
```

실제 Tcl 명령에서 대괄호가 포함된
Port 이름을 직접 사용할 경우
다음과 같이 중괄호로 보호한다.

```tcl
set_location_assignment PIN_T7 -to {SEG_COM[0]}
set_location_assignment PIN_U1 -to {SEG_COM[1]}
```

### 26.2. Pin Assignment 확인 사항

- FPGA Device 모델
- FPGA Package
- Clock Pin
- RESET Pin
- Input Pin
- Output Pin
- I/O Standard
- Active Level
- Pin 중복
- 보드 회로 연결

확인되지 않은 Pin 번호를 임의로 지정하지 않는다.

### 26.3. Timing Constraint

Timing Constraint는 SDC 파일로 관리한다.

```text
FACT.sdc
```

기본 Clock Constraint 형식:

```tcl
create_clock -name SYS_CLK \
    -period <CONFIRMED_PERIOD_NS> \
    [get_ports {CLK}]
```

CONFIRMED_PERIOD_NS는 실제 수치로 변경한다.

### 26.4. Clock Period 계산

```text
Clock Period(ns) =
    1,000,000,000 / CLK_FREQ_HZ
```

계산 예시:

| Clock Frequency | Clock Period |
|---|---:|
| 1 MHz | 1000 ns |
| 10 MHz | 100 ns |
| 25 MHz | 40 ns |
| 50 MHz | 20 ns |

위 값은 계산 예시이며
HBE-Combo III의 실제 Clock 주파수를
의미하지 않는다.

### 26.5. Timing 검증

- Setup Timing 확인
- Hold Timing 확인
- Clock Constraint 확인
- Unconstrained Path 확인
- RESET Recovery/Removal 확인
- 비동기 입력 동기화 구조 확인

Timing 오류를 숨기기 위해
False Path를 임의로 추가하지 않는다.

### 26.6. 관리 담당

| Item | Owner |
|---|---|
| Developer A Test Project | Developer A |
| Developer B Test Project | Developer B |
| Integration QSF | Developer A |
| Integration SDC | Developer A |
| Integration Review | Developer B |

</details>

---

<a name="std-24"></a>

## 27. Testbench 설계 표준

<details>
<summary><b>Testbench Design 상세 보기</b></summary>

### 27.1. Testbench 명명 규칙

```text
TB_FACT_<FUNCTION>.v
```

### 27.2. Time Scale

```verilog
`timescale 1ns/1ps
```

### 27.3. Clock 생성

```verilog
localparam integer CLK_PERIOD_NS = 20;

initial
begin
    CLK = 1'b0;
end

always #(CLK_PERIOD_NS / 2)
begin
    CLK = ~CLK;
end
```

20ns는 Simulation 설명용 예시이다.

실제 시스템 검증 시 확정된 Clock 주파수와
RTL Parameter를 일치시킨다.

### 27.4. DUT 연결

```verilog
FACT_ALU DUT (
    .current_count  (current_count),
    .target_count   (target_count),
    .next_count     (next_count),
    .target_valid   (target_valid),
    .target_reached (target_reached),
    .next_reached   (next_reached),
    .overflow       (overflow)
);
```

### 27.5. Testbench 구성 순서

```text
01. Time Scale
02. Module Declaration
03. Parameter
04. Input Register
05. Output Wire
06. DUT Instantiation
07. Clock Generation
08. Test Task
09. Test Scenario
10. PASS / FAIL Check
11. Final Result
12. Simulation Finish
```

### 27.6. Self-checking Testbench

예상값과 실제값을 비교하여
자동으로 PASS 또는 FAIL을 출력한다.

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

### 27.7. Simulation Race 방지

순차논리 DUT의 입력 변경은
Clock Sampling Edge와 분리한다.

예시:

```verilog
@(negedge CLK);
data_in = 4'd5;
data_en = 1'b1;

@(posedge CLK);
#1;

if (data_out !== 4'd5)
    $display("[FAIL] Register Update");
```

#1은 Testbench에서 Non-blocking Assignment
갱신 이후 결과를 확인하기 위한 예시이다.

### 27.8. 기본 검증 항목

- RESET
- Normal Operation
- Boundary Value
- Invalid Input
- Maximum Value
- Minimum Value
- Simultaneous Input
- Repeated Input
- Long Duration Input
- State Transition
- Overflow Prevention
- Error Recovery

### 27.9. Simulation 종료

```verilog
$display("================================");
$display("FACT TEST RESULT");
$display("PASS : %0d", pass_count);
$display("FAIL : %0d", fail_count);
$display("================================");

$finish;
```

필요한 경우 Timeout을 추가하여
Simulation이 무한 대기하지 않도록 한다.

### 27.10. Testbench 관리 원칙

- RTL 소스와 Testbench를 분리한다.
- Testbench를 합성 대상에 포함하지 않는다.
- Waveform 확인과 자동 결과 검증을 병행한다.
- 예상값과 실제값을 기록한다.
- FAIL 발생 시 원인을 분석한다.
- 수정 후 기존 테스트를 다시 실행한다.

상세 검증 시나리오는
FACT_11_RTL_Verification_Plan.md에서 정의한다.

</details>

---

<a name="std-25"></a>

## 28. RTL Source Code Template

<details>
<summary><b>공통 RTL 및 Testbench Template 상세 보기</b></summary>

### 28.1. 조합논리 RTL Template

```verilog
/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_COMB_TEMPLATE.v
 * Module Name : FACT_COMB_TEMPLATE
 * Version     : V1.0
 * Author      : Developer A/B
 * Date        : YYYY.MM.DD
 *
 * Board       : HBE-Combo III
 * Tool        : Quartus II 13.0.1 SP1
 * Language    : Verilog-2001
 * ========================================================= */

module FACT_COMB_TEMPLATE (
    input  wire [3:0] data_a,
    input  wire [3:0] data_b,
    input  wire       select,

    output reg  [3:0] result
);

    // =====================================================
    // 1. COMBINATIONAL LOGIC
    // =====================================================

    always @(*)
    begin
        result = 4'd0;

        case (select)
            1'b0: result = data_a;
            1'b1: result = data_b;

            default: result = 4'd0;
        endcase
    end

endmodule
```

### 28.2. 순차논리 RTL Template

```verilog
/* =========================================================
 * Project     : F.A.C.T.
 * File Name   : FACT_SEQ_TEMPLATE.v
 * Module Name : FACT_SEQ_TEMPLATE
 * Version     : V1.0
 * Author      : Developer A/B
 * Date        : YYYY.MM.DD
 *
 * Board       : HBE-Combo III
 * Tool        : Quartus II 13.0.1 SP1
 * Language    : Verilog-2001
 * ========================================================= */

module FACT_SEQ_TEMPLATE (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       data_en,
    input  wire [3:0] data_in,

    output reg  [3:0] data_out
);

    // =====================================================
    // 1. SEQUENTIAL LOGIC
    // =====================================================

    always @(posedge CLK or negedge RESETN)
    begin
        if (!RESETN)
        begin
            data_out <= 4'd0;
        end
        else
        begin
            if (data_en)
                data_out <= data_in;
        end
    end

endmodule
```

### 28.3. Testbench Template

```verilog
`timescale 1ns/1ps

module TB_FACT_SEQ_TEMPLATE;

    // =====================================================
    // 1. PARAMETER
    // =====================================================

    localparam integer CLK_PERIOD_NS = 20;

    // =====================================================
    // 2. INPUT / OUTPUT
    // =====================================================

    reg CLK;
    reg RESETN;

    reg       data_en;
    reg [3:0] data_in;

    wire [3:0] data_out;

    integer pass_count;
    integer fail_count;

    // =====================================================
    // 3. DUT
    // =====================================================

    FACT_SEQ_TEMPLATE DUT (
        .CLK      (CLK),
        .RESETN   (RESETN),
        .data_en  (data_en),
        .data_in  (data_in),
        .data_out (data_out)
    );

    // =====================================================
    // 4. CLOCK
    // =====================================================

    initial
    begin
        CLK = 1'b0;
    end

    always #(CLK_PERIOD_NS / 2)
    begin
        CLK = ~CLK;
    end

    // =====================================================
    // 5. CHECK TASK
    // =====================================================

    task check_result;

        input [3:0] expected_value;

        begin

            if (data_out === expected_value)
            begin
                pass_count = pass_count + 1;

                $display(
                    "[PASS] Expected=%d Actual=%d",
                    expected_value,
                    data_out
                );
            end
            else
            begin
                fail_count = fail_count + 1;

                $display(
                    "[FAIL] Expected=%d Actual=%d",
                    expected_value,
                    data_out
                );
            end

        end

    endtask

    // =====================================================
    // 6. TEST SCENARIO
    // =====================================================

    initial
    begin

        RESETN = 1'b0;

        data_en = 1'b0;
        data_in = 4'd0;

        pass_count = 0;
        fail_count = 0;

        $display("================================");
        $display("FACT RTL TEMPLATE TEST START");
        $display("================================");

        // Test 1 : Hardware RESET

        repeat (2) @(posedge CLK);
        #1;

        check_result(4'd0);

        @(negedge CLK);
        RESETN = 1'b1;

        // Test 2 : Register Update

        @(negedge CLK);

        data_en = 1'b1;
        data_in = 4'd5;

        @(posedge CLK);
        #1;

        check_result(4'd5);

        // Test 3 : Register Hold

        @(negedge CLK);

        data_en = 1'b0;
        data_in = 4'd9;

        @(posedge CLK);
        #1;

        check_result(4'd5);

        // Test 4 : Maximum Value

        @(negedge CLK);

        data_en = 1'b1;
        data_in = 4'd15;

        @(posedge CLK);
        #1;

        check_result(4'd15);

        // Test 5 : Hardware RESET

        @(negedge CLK);

        RESETN = 1'b0;
        data_en = 1'b0;

        @(posedge CLK);
        #1;

        check_result(4'd0);

        // Final Result

        $display("================================");
        $display("FACT RTL TEMPLATE TEST RESULT");
        $display("PASS : %0d", pass_count);
        $display("FAIL : %0d", fail_count);
        $display("================================");

        if (fail_count == 0)
            $display("FINAL RESULT : PASS");
        else
            $display("FINAL RESULT : FAIL");

        $finish;

    end

    // =====================================================
    // 7. SIMULATION TIMEOUT
    // =====================================================

    initial
    begin
        #10000;

        $display("[FAIL] Simulation Timeout");
        $finish;
    end

endmodule
```

### 28.4. 예상 Simulation 결과

```text
================================
FACT RTL TEMPLATE TEST START
================================

[PASS] Expected= 0 Actual= 0
[PASS] Expected= 5 Actual= 5
[PASS] Expected= 5 Actual= 5
[PASS] Expected=15 Actual=15
[PASS] Expected= 0 Actual= 0

================================
FACT RTL TEMPLATE TEST RESULT
PASS : 5
FAIL : 0
================================

FINAL RESULT : PASS
```

위 결과는 설계 예시에 대한 예상 결과이며
실제 ModelSim 실행 결과는 아니다.

</details>

---

<a name="std-26"></a>

## 29. GitHub 형상 관리 표준

<details>
<summary><b>GitHub Version Control 상세 보기</b></summary>

### 29.1. Repository 관리

| Item | Value |
|---|---|
| Repository | FACT |
| Branch | main |
| Developer | A/B |
| Development | Independent |
| Verification | Independent |
| Source Registration | After Verification |
| Integration | Shared |

### 29.2. 개발자별 작업 절차

```mermaid
flowchart TD
    A["Git Pull"]
    B["Independent RTL Development"]
    C["Quartus Compilation"]
    D["ModelSim Simulation"]
    E["FPGA Board Test"]
    F{"All Tests Passed?"}
    G["Debug and Modify"]
    H["Prepare Test Results"]
    I["Git Add"]
    J["Git Commit"]
    K["Git Pull Rebase"]
    L["Git Push"]
    M["GitHub main"]

    A --> B --> C --> D --> E --> F

    F -->|FAIL| G --> B

    F -->|PASS| H --> I --> J --> K --> L --> M
```

순수 조합논리 또는 내부 제어 모듈은
테스트용 TOP이나 통합 테스트를 이용하여
실제 보드 검증을 수행할 수 있다.

### 29.3. 개발 시작 전

```bash
git status
git pull --rebase origin main
```

작업 중인 변경사항이 있는 경우
먼저 안전하게 저장하거나 정리한 후 Pull한다.

### 29.4. 개발 완료 후

Developer A 예시:

```bash
git status

git add rtl/core/FACT_ALU.v

git add simulation/core/TB_FACT_ALU.v

git add test_results/developer_a/FACT_ALU_Test_Result.md

git diff --cached

git commit -m "feat: Implement FACT ALU V1.0"

git pull --rebase origin main

git push origin main

git status
```

Developer B 예시:

```bash
git status

git add rtl/peripheral/FACT_STEP_MOTOR.v

git add simulation/peripheral/TB_FACT_STEP_MOTOR.v

git add test_results/developer_b/FACT_STEP_MOTOR_Test_Result.md

git diff --cached

git commit -m "feat: Implement FACT step motor V1.0"

git pull --rebase origin main

git push origin main

git status
```

위 파일 경로는 권장 폴더 구조가
확정된 경우에 적용한다.

### 29.5. Commit Message 규칙

| Prefix | Description |
|---|---|
| feat | 신규 기능 개발 |
| fix | RTL 오류 수정 |
| test | Testbench 및 테스트 결과 |
| docs | 문서 작성 및 수정 |
| refactor | 내부 구조 개선 |
| chore | 개발환경 및 설정 관리 |

예시:

```text
feat: Implement FACT ALU V1.0

feat: Implement FACT step motor V1.0

test: Add FACT ALU simulation results

test: Add FACT motor board test results

fix: Correct FACT UART RX timing

docs: Update FACT RTL interface definition

chore: Update FACT Quartus settings
```

### 29.6. Git 충돌 방지

- 개발자별 RTL 파일 소유권을 준수한다.
- 동일한 파일을 동시에 수정하지 않는다.
- 공통 파일 수정 전 상대 개발자와 협의한다.
- 작업 시작 전 최신 main을 반영한다.
- Push 전 최신 main을 다시 반영한다.
- git add . 사용보다 담당 파일의 명시적 등록을 권장한다.
- 충돌 발생 시 상대 개발자의 변경사항을 임의로 삭제하지 않는다.
- git push --force를 사용하지 않는다.

Rebase 중 충돌이 발생하면
원인을 확인하고 공동 협의하여 해결한다.

### 29.7. GitHub 등록 대상

| File Type | Registration |
|---|---|
| RTL .v | 필수 |
| Header .vh | 해당 시 필수 |
| Testbench .v | 필수 |
| ModelSim .do | 권장 |
| Quartus .qpf | 프로젝트 공유 시 |
| Quartus .qsf | 프로젝트 공유 시 |
| Timing .sdc | 필수 또는 해당 시 |
| Memory .mif | 사용 시 필수 |
| Memory .hex | 사용 시 필수 |
| IP Configuration | 사용 시 필수 |
| Test Result .md | 필수 |
| Test Result .csv | 해당 시 |
| Waveform Screenshot | 권장 |
| Board Test Image | 권장 |
| Development Log | 권장 |
| README.md | 필수 또는 해당 시 |

### 29.8. 자동 생성 파일 관리

다음 파일 및 폴더는 일반적으로
GitHub 등록 대상에서 제외한다.

```text
db/
incremental_db/
output_files/
work/
*.wlf
*.qws
*.bak
*.tmp
```

FPGA 다운로드 파일인 SOF 및 POF는
일상적인 RTL Commit에 포함하지 않는 것을 권장한다.

최종 배포용 파일은 필요한 경우
별도 Release 또는 합의된 폴더에서 관리한다.

### 29.9. .gitignore 예시

```gitignore
# Quartus generated files
db/
incremental_db/
output_files/
*.qws
*.sof
*.pof

# ModelSim generated files
work/
*.wlf
transcript
modelsim.ini

# Temporary files
*.bak
*.tmp
*~

# Operating system files
Thumbs.db
Desktop.ini
.DS_Store
```

기존 .gitignore가 있는 경우
내용을 확인하고 필요한 항목만 추가한다.

재현에 필요한 IP 파일, 메모리 초기화 파일,
사용자 정의 Simulation Script는 제외하지 않는다.

### 29.10. 공개 Repository 주의사항

- 비밀번호를 등록하지 않는다.
- SSH Private Key를 등록하지 않는다.
- 개인 인증 Token을 등록하지 않는다.
- 공개가 허용되지 않은 실습 자료를 등록하지 않는다.
- 소스 코드 및 테스트 이미지에 민감한 정보가
  포함되지 않았는지 확인한다.

</details>

---

<a name="std-27"></a>

## 30. RTL 코드 검토 표준

<details>
<summary><b>RTL Code Review 상세 보기</b></summary>

### 30.1. 공통 코드 검토

- [ ] 파일명과 Module 이름 일치
- [ ] RTL Header 작성
- [ ] Verilog-2001 호환성 확인
- [ ] FACT_09 Port 정의 일치
- [ ] Input/Output 방향 일치
- [ ] Data Bit Width 일치
- [ ] Parameter 정의 확인
- [ ] Internal Signal 명명 규칙 준수
- [ ] Named Port Mapping 적용
- [ ] 불필요한 Magic Number 제거

### 30.2. Clock 및 RESET 검토

- [ ] 공통 CLK 사용
- [ ] RESETN Active Low 확인
- [ ] RESET 초기값 확인
- [ ] Logical RESET 동작 확인
- [ ] Clock Enable 사용
- [ ] 내부 Gated Clock 미사용
- [ ] 비동기 입력 동기화 확인
- [ ] RESET 해제 동기화 확인

### 30.3. Logic 검토

- [ ] 조합논리 Blocking Assignment
- [ ] 순차논리 Non-blocking Assignment
- [ ] case default 작성
- [ ] Latch 발생 없음
- [ ] Multiple Driver 없음
- [ ] Combinational Loop 없음
- [ ] Overflow 처리 확인
- [ ] Counter Bit Width 확인
- [ ] FSM 상태 전이 확인
- [ ] 명령 우선순위 확인

### 30.4. Simulation 검토

- [ ] Testbench 작성
- [ ] RESET Test PASS
- [ ] Normal Test PASS
- [ ] Boundary Test PASS
- [ ] Invalid Input Test PASS
- [ ] Simultaneous Input Test PASS
- [ ] Expected/Actual 비교
- [ ] Simulation FAIL 0
- [ ] Simulation 결과 저장

### 30.5. FPGA 검토

- [ ] Quartus Compilation 성공
- [ ] Compilation Error 0
- [ ] Critical Warning 검토
- [ ] Timing Constraint 확인
- [ ] Pin Assignment 확인
- [ ] FPGA Download 성공
- [ ] 실제 보드 기능 정상
- [ ] RESET 정상
- [ ] 테스트 결과 기록

모듈 특성상 단독 FPGA 테스트가 어려운 경우
테스트용 TOP 또는 통합 테스트 결과를 사용한다.

### 30.6. GitHub 검토

- [ ] 담당 RTL 파일 확인
- [ ] Testbench 등록
- [ ] Test Result 등록
- [ ] Commit Message 확인
- [ ] 최신 main 반영
- [ ] GitHub Push 성공
- [ ] Working Tree Clean 확인

</details>

---

<a name="std-28"></a>

## 31. RTL 개발 완료 기준

<details>
<summary><b>Definition of Done 상세 보기</b></summary>

### 31.1. 개발 단계

```mermaid
flowchart TD
    A["Interface Review"]
    B["RTL Implementation"]
    C["Quartus Compilation"]
    D["ModelSim Verification"]
    E["FPGA Verification"]
    F["Code Review"]
    G["Test Result Documentation"]
    H["GitHub Registration"]
    I["Module Complete"]

    A --> B --> C --> D --> E
    E --> F --> G --> H --> I
```

### 31.2. 완료 기준

| No. | Acceptance Criteria | Required |
|---:|---|---|
| 01 | FACT_09 인터페이스 준수 | Yes |
| 02 | FACT_10 설계 표준 준수 | Yes |
| 03 | RTL Source 작성 완료 | Yes |
| 04 | Testbench 작성 완료 | Yes |
| 05 | Quartus Compilation 성공 | Yes |
| 06 | Compilation Error 0 | Yes |
| 07 | 주요 Warning 검토 완료 | Yes |
| 08 | ModelSim Test PASS | Yes |
| 09 | 필수 Test FAIL 0 | Yes |
| 10 | FPGA 기능 검증 | Yes |
| 11 | RESET 검증 | Yes |
| 12 | 테스트 결과 작성 | Yes |
| 13 | GitHub RTL 등록 | Yes |
| 14 | GitHub Testbench 등록 | Yes |
| 15 | GitHub Test Result 등록 | Yes |
| 16 | 코드 검토 완료 | Yes |

실제 보드 검증이 아직 불가능한 모듈은
FPGA 검증 대기 상태로 기록한다.

모든 필수 검증이 완료되기 전에는
최종 COMPLETE로 처리하지 않는다.

### 31.3. 개발 상태 정의

| Status | Description |
|---|---|
| PENDING | 개발 대기 |
| IN_PROGRESS | RTL 개발 진행 |
| COMPILE_PASS | Quartus Compilation 완료 |
| SIM_PASS | ModelSim 검증 완료 |
| FPGA_PENDING | 실제 보드 검증 대기 |
| FPGA_PASS | 실제 보드 검증 완료 |
| REVIEW | 코드 검토 진행 |
| COMPLETE | 모든 완료 기준 충족 |
| FAIL | 검증 실패 |
| BLOCKED | 선행 조건 또는 환경 문제 |

### 31.4. 개발자 A 모듈 상태표

| ID | Module | Status |
|---|---|---|
| A-01 | FACT_ALU | PENDING |
| A-02 | FACT_REG | PENDING |
| A-03 | FACT_FSM | PENDING |
| A-04 | FACT_CMD_CTRL | PENDING |
| A-05 | FACT_UART_RX | PENDING |
| A-06 | FACT_UART_TX | PENDING |
| A-07 | FACT_STATUS_TX | PENDING |
| A-08 | FACT_TOP | PENDING |

### 31.5. 개발자 B 모듈 상태표

| ID | Module | Status |
|---|---|---|
| B-01 | FACT_INPUT_CTRL | PENDING |
| B-02 | FACT_TIMER | PENDING |
| B-03 | FACT_SEG_CTRL | PENDING |
| B-04 | FACT_STEP_MOTOR | PENDING |
| B-05 | FACT_PIEZO_CTRL | PENDING |
| B-06 | FACT_LCD_CTRL | PENDING |
| B-07 | FACT_LED_CTRL | OPTIONAL |
| B-08 | TB_FACT_TOP | PENDING |

TB_FACT_TOP은 Testbench이므로
합성 및 FPGA Download 대상이 아니다.

통합 RTL의 Simulation 검증 완료를
기준으로 관리한다.

</details>

---

## 32. RTL 설계 표준 변경 관리

### 32.1. 변경 관리 원칙

1. 공통 설계 표준을 임의로 변경하지 않는다.
2. 변경 필요성을 개발자 A/B가 협의한다.
3. FACT_10 문서를 먼저 수정한다.
4. 관련 RTL 및 Testbench를 수정한다.
5. 수정된 기능을 재검증한다.
6. GitHub에 변경 이력을 등록한다.

### 32.2. 변경 절차

```mermaid
flowchart TD
    A["Standard Change Request"]
    B["Developer A/B Review"]
    C{"Approved?"}
    D["Keep Current Standard"]
    E["Update FACT_10"]
    F["Update RTL"]
    G["Update Testbench"]
    H["Re-verification"]
    I["GitHub Commit"]

    A --> B --> C

    C -->|NO| D

    C -->|YES| E --> F --> G --> H --> I
```

### 32.3. 변경 이력

| Change ID | Item | Before | After | Status |
|---|---|---|---|---|
| STD-CHG-001 | | | | |
| STD-CHG-002 | | | | |
| STD-CHG-003 | | | | |

---

## 33. 공동 개발 승인 체크리스트

### 33.1. 개발자 A

- [ ] RTL 명명 규칙 확인
- [ ] 공통 Port 정의 확인
- [ ] Clock 및 RESET 설계 확인
- [ ] FSM 설계 표준 확인
- [ ] Counter 설계 표준 확인
- [ ] UART 설계 표준 확인
- [ ] TOP Module 설계 표준 확인
- [ ] Testbench 표준 확인
- [ ] GitHub 등록 규칙 확인

### 33.2. 개발자 B

- [ ] RTL 명명 규칙 확인
- [ ] 공통 Port 정의 확인
- [ ] Clock Enable 설계 확인
- [ ] 비동기 입력 처리 확인
- [ ] Debounce 설계 확인
- [ ] Step Motor 설계 표준 확인
- [ ] 7-Segment 설계 표준 확인
- [ ] PIEZO 설계 표준 확인
- [ ] LCD 설계 표준 확인
- [ ] Testbench 표준 확인
- [ ] GitHub 등록 규칙 확인

### 33.3. 공통 승인 사항

- [ ] FPGA Device 확정
- [ ] 시스템 Clock 확정
- [ ] Clock Select SW 확정
- [ ] RESET 방식 확정
- [ ] RTL 폴더 구조 확정
- [ ] 개발자별 파일 소유권 확정
- [ ] 공통 Header 사용 여부 확정
- [ ] 공통 RESET Synchronizer 사용 여부 확정
- [ ] Quartus 프로젝트 관리 방식 확정
- [ ] Testbench 작성 기준 확정
- [ ] GitHub 등록 기준 확정
- [ ] RTL 개발 착수 승인

### 33.4. 승인 기록

| Item | Developer A | Developer B |
|---|---|---|
| Name | TBD | TBD |
| Design Standard Review | PENDING | PENDING |
| Interface Review | PENDING | PENDING |
| Development Approval | PENDING | PENDING |
| Approval Date | TBD | TBD |

---

## 34. 미확정 사항 관리

| ID | Item | Owner | Status |
|---|---|---|---|
| STD-TBD-001 | 실제 시스템 Clock 주파수 | A/B | PENDING |
| STD-TBD-002 | Clock Select SW 설정 | A/B | PENDING |
| STD-TBD-003 | FPGA Device 모델 | A/B | PENDING |
| STD-TBD-004 | RTL 세부 폴더 구조 | A/B | PENDING |
| STD-TBD-005 | 공통 RESET Module | A/B | PENDING |
| STD-TBD-006 | 공통 State Header | A/B | PENDING |
| STD-TBD-007 | UART Baud Rate | A | PENDING |
| STD-TBD-008 | Debounce Time | B | PENDING |
| STD-TBD-009 | Motor Step Rate | B | PENDING |
| STD-TBD-010 | LCD/VFD Timing | B | PENDING |
| STD-TBD-011 | FPGA Pin Assignment | A/B | PENDING |
| STD-TBD-012 | Quartus/ModelSim 예제 검증 | A/B | PENDING |
| STD-TBD-013 | GitHub 공개 자료 사용 권한 | A/B | PENDING |

미확정 사항은 실제 보드 및 개발환경을
확인한 후 확정한다.

---

## 35. 다음 개발 단계

```mermaid
flowchart TD
    A["FACT_07<br/>Development Environment"]
    B["FACT_08<br/>RTL Work Assignment"]
    C["FACT_09<br/>RTL Interface Definition"]
    D["FACT_10<br/>RTL Design Standard"]
    E["FACT_11<br/>RTL Verification Plan"]

    A --> B --> C --> D --> E

    E --> REVIEW["Developer A/B Final Review"]

    REVIEW --> DEV_A["Developer A"]
    REVIEW --> DEV_B["Developer B"]

    DEV_A --> A1["FACT_ALU"]
    DEV_A --> A2["FACT_REG"]

    DEV_B --> B1["FACT_INPUT_CTRL"]
    DEV_B --> B2["FACT_TIMER"]

    A1 --> TEST_A["Independent Verification"]
    A2 --> TEST_A

    B1 --> TEST_B["Independent Verification"]
    B2 --> TEST_B

    TEST_A --> GIT["GitHub main"]
    TEST_B --> GIT

    GIT --> NEXT["Next RTL Modules"]
    NEXT --> TOP["FACT_TOP Integration"]
```

### 후속 문서

| No. | Document | Status |
|---|---|---|
| 11 | FACT_11_RTL_Verification_Plan.md | 예정 |

---

## 36. 관련 문서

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

---

## 37. 문서 변경 이력

| Version | Date | Description | Author |
|---|---|---|---|
| V1.0 | 2026.12.05 | RTL 설계 표준 정의서 최초 작성 | FACT Team |

---

**F.A.C.T. Development Team**

FPGA-based Automation Control Technology

F.A.C.T. V1.0
