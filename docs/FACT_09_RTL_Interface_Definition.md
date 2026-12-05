# F.A.C.T. V1.0 RTL 인터페이스 정의서

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

---

## 1. 문서 정보

| 항목 | 내용 |
|---|---|
| 프로젝트명 | F.A.C.T. |
| 프로젝트 버전 | V1.0 |
| 문서명 | RTL Interface Definition |
| 파일명 | FACT_09_RTL_Interface_Definition.md |
| 문서 버전 | V1.0 |
| 개발 단계 | DAY 1 — STEP 8 |
| 작성일 | 2026.12.05 |
| 개발 인원 | 2명 |
| FPGA Board | HBE-Combo III 2대 |
| RTL 개발 도구 | Quartus II 13.0.1 SP1 Web Edition |
| Simulation Tool | ModelSim |
| Design Language | Verilog-2001 HDL |
| Git Branch | main |
| 문서 상태 | 인터페이스 검토 및 승인 예정 |

---

## 2. 문서 작성 목적

본 문서는 F.A.C.T. V1.0 시스템을 구성하는
각 RTL 모듈의 인터페이스를 정의한다.

개발자 A와 개발자 B는 본 문서에 정의된
공통 인터페이스를 기준으로 독립적인 RTL 개발,
시뮬레이션 및 실제 FPGA 테스트를 수행한다.

개별 개발이 완료된 RTL 모듈은
공통 인터페이스를 통해 FACT_TOP에서 통합한다.

### 2.1. 주요 목표

- RTL 모듈별 Input 및 Output 정의
- 모듈별 Port 이름 표준화
- 데이터 Bit Width 정의
- Clock 및 RESET 기준 정의
- Pulse 및 Level 신호 구분
- 시스템 상태값 정의
- 명령 처리 우선순위 정의
- 모듈 간 데이터 전달 조건 정의
- UART 통신 인터페이스 정의
- 주변장치 제어 인터페이스 정의
- 독립 개발 및 테스트 지원
- 시스템 통합 오류 최소화

### 2.2. 적용 범위

본 문서는 F.A.C.T. V1.0의 모든 필수 RTL 모듈과
선택 RTL 모듈에 적용한다.

실제 FPGA Pin Assignment 및 전기적 특성은
HBE-Combo III 보드 사양을 확인한 후 확정한다.

---

## 3. 전체 RTL 인터페이스 구성도

### 3.1. Level 0 — 전체 시스템

```mermaid
flowchart TD
    BOARD["HBE-Combo III 입력장치"]
    PC["PC Terminal"]

    BOARD --> INPUT["FACT_INPUT_CTRL"]
    PC --> RX["FACT_UART_RX"]

    INPUT --> CMD["FACT_CMD_CTRL"]
    RX --> CMD

    CMD --> REG["FACT_REG"]
    CMD --> FSM["FACT_FSM"]

    REG --> ALU["FACT_ALU"]
    ALU --> REG
    ALU --> FSM
    REG --> FSM

    FSM --> REG

    REG --> SEG["FACT_SEG_CTRL"]
    REG --> LCD["FACT_LCD_CTRL"]

    FSM --> MOTOR["FACT_STEP_MOTOR"]
    FSM --> PIEZO["FACT_PIEZO_CTRL"]
    FSM --> LCD
    FSM --> LED["FACT_LED_CTRL"]

    REG --> STATUS["FACT_STATUS_TX"]
    FSM --> STATUS
    CMD --> STATUS

    STATUS --> TX["FACT_UART_TX"]
    TX --> PC

    TIMER["FACT_TIMER"]

    TIMER --> INPUT
    TIMER --> SEG
    TIMER --> MOTOR
    TIMER --> PIEZO
    TIMER --> LCD

    SEG --> SEG_HW["7-Segment"]
    MOTOR --> MOTOR_HW["Step Motor"]
    PIEZO --> PIEZO_HW["PIEZO"]
    LCD --> LCD_HW["Character LCD"]
    LED --> LED_HW["LED"]
```

### 3.2. Level 1 — 상세 인터페이스 바로가기

| No. | 인터페이스 영역 | 상세 내용 |
|---:|---|---|
| 01 | 공통 Clock 및 RESET | [상세 보기](#if-01) |
| 02 | 공통 데이터 및 상태값 | [상세 보기](#if-02) |
| 03 | 개발자 A/B 공통 인터페이스 | [상세 보기](#if-03) |
| 04 | FACT_ALU | [상세 보기](#if-04) |
| 05 | FACT_REG | [상세 보기](#if-05) |
| 06 | FACT_FSM | [상세 보기](#if-06) |
| 07 | FACT_CMD_CTRL | [상세 보기](#if-07) |
| 08 | FACT_UART_RX | [상세 보기](#if-08) |
| 09 | FACT_UART_TX | [상세 보기](#if-09) |
| 10 | FACT_STATUS_TX | [상세 보기](#if-10) |
| 11 | FACT_INPUT_CTRL | [상세 보기](#if-11) |
| 12 | FACT_TIMER | [상세 보기](#if-12) |
| 13 | FACT_SEG_CTRL | [상세 보기](#if-13) |
| 14 | FACT_STEP_MOTOR | [상세 보기](#if-14) |
| 15 | FACT_PIEZO_CTRL | [상세 보기](#if-15) |
| 16 | FACT_LCD_CTRL | [상세 보기](#if-16) |
| 17 | FACT_LED_CTRL | [상세 보기](#if-17) |
| 18 | FACT_TOP | [상세 보기](#if-18) |
| 19 | UART 통신 프로토콜 | [상세 보기](#if-19) |
| 20 | 시스템 동작 타이밍 | [상세 보기](#if-20) |
| 21 | FPGA Pin Assignment | [상세 보기](#if-21) |
| 22 | 인터페이스 검증 및 승인 | [상세 보기](#if-22) |

---

<a name="if-01"></a>

## 4. 공통 Clock 및 RESET 인터페이스

<details>
<summary><b>공통 Clock 및 RESET 상세 보기</b></summary>

### 4.1. 공통 신호

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | Active Low 하드웨어 RESET |
| reset_pulse | Internal | 1 | 논리적 RESET 요청 |

### 4.2. Clock 설계 기준

모든 순차논리 RTL 모듈은 공통 CLK를 사용한다.

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        // Hardware reset
    end
    else
    begin
        // Sequential logic
    end
end
```

조합논리 모듈은 다음 방식을 사용한다.

```verilog
always @(*)
begin
    // Combinational logic
end
```

### 4.3. Clock Enable 설계 기준

주변장치의 동작 주기는 별도의 내부 Clock을
생성하기보다 Clock Enable 신호를 이용한다.

```verilog
always @(posedge CLK or negedge RESETN)
begin
    if (!RESETN)
    begin
        counter <= 0;
    end
    else if (tick_en)
    begin
        counter <= counter + 1'b1;
    end
end
```

### 4.4. Clock 주파수

| 항목 | 설정값 | 상태 |
|---|---|---|
| System Clock | CLK_FREQ_HZ | TBD |
| UART Baud Rate | 9600 bps | 제안 |
| Button Debounce | 20 ms | 제안 |
| 7-Segment Scan | 1 ms/digit | 제안 |
| Step Motor Step Rate | 50~100 steps/s | 초기 테스트 제안 |
| LCD Timing | 장치 사양 기준 | TBD |
| PIEZO Frequency | 알림 종류별 설정 | 제안 |

실제 Clock 주파수는 HBE-Combo III의
Clock Select SW 설정과 보드 사양을 확인한 후 확정한다.

모든 시간 관련 Parameter는 실제 Clock 주파수에
맞게 계산되어야 한다.

### 4.5. 하드웨어 RESET

| RESETN | Function |
|---|---|
| 0 | Hardware RESET |
| 1 | Normal Operation |

하드웨어 RESET은 모든 순차논리 모듈을
초기 상태로 복귀시킨다.

RESET 해제 시에는 공통 Clock에 동기화하여
Reset Recovery/Removal 문제를 방지하는 방식을 권장한다.

### 4.6. 논리적 RESET

논리적 RESET은 버튼 또는 UART 명령으로 발생한다.

```text
Button D
    |
    v
FACT_INPUT_CTRL
    |
    v
FACT_CMD_CTRL
    |
    v
cmd_reset
    |
    +--> FACT_REG
    +--> FACT_FSM
    +--> FACT_PIEZO_CTRL
```

논리적 RESET은 생산 작업을 초기화하기 위한 신호이다.

UART 통신 모듈 자체를 초기화하지 않으므로
RESET 명령 이후에도 PC 통신이 가능해야 한다.

### 4.7. RESET 초기값

| Data / Signal | Initial Value |
|---|---|
| system_state | IDLE |
| current_count | 4'd0 |
| target_count | 4'd0 |
| motor_dir | 1'b0 |
| motor_enable | 1'b0 |
| done_pulse | 1'b0 |
| error_pulse | 1'b0 |
| UART TXD | 1'b1 |
| PIEZO | 무음 |
| Step Motor | 정지 |

목표 수량 0은 미설정 상태를 의미한다.

목표 수량이 0인 상태에서는 START를 허용하지 않는다.

</details>

---

<a name="if-02"></a>

## 5. 공통 데이터 및 상태값 정의

<details>
<summary><b>공통 데이터 및 상태값 상세 보기</b></summary>

### 5.1. 데이터 폭

| Data | Width | Range |
|---|---:|---|
| Current Count | 4-bit | 0~15 |
| Target Count | 4-bit | 0~15 |
| Valid Target | 4-bit | 1~15 |
| Motor Direction | 1-bit | 0~1 |
| System State | 3-bit | 0~7 |
| UART Data | 8-bit | 0~255 |
| Segment Data | 8-bit | 8개 출력 |
| Segment COM | 8-bit | 8자리 선택 |
| Step Motor Data | 4-bit | 4상 출력 |
| LCD Data | 8-bit | 문자 및 명령 |

### 5.2. 시스템 상태 정의

| State | Binary | Decimal | Description |
|---|---|---:|---|
| IDLE | 3'b000 | 0 | 작업 대기 |
| RUN | 3'b001 | 1 | 생산 진행 |
| STOP | 3'b010 | 2 | 일시 정지 |
| DONE | 3'b011 | 3 | 생산 완료 |
| ERROR | 3'b100 | 4 | 오류 발생 |
| Reserved | 3'b101 | 5 | 미사용 |
| Reserved | 3'b110 | 6 | 미사용 |
| Reserved | 3'b111 | 7 | 미사용 |

### 5.3. Verilog 상태값 정의

```verilog
localparam [2:0] STATE_IDLE  = 3'b000;
localparam [2:0] STATE_RUN   = 3'b001;
localparam [2:0] STATE_STOP  = 3'b010;
localparam [2:0] STATE_DONE  = 3'b011;
localparam [2:0] STATE_ERROR = 3'b100;
```

동일한 상태값을 사용하는 모든 RTL 모듈은
위 정의와 일치해야 한다.

### 5.4. 모터 방향 정의

| motor_dir | Direction |
|---|---|
| 1'b0 | CW |
| 1'b1 | CCW |

실제 모터 회전 방향이 위 정의와 반대인 경우
FACT_STEP_MOTOR 내부의 Step Sequence를 조정한다.

다른 RTL 모듈의 방향 정의는 변경하지 않는다.

### 5.5. 신호 종류

| Type | Description |
|---|---|
| Pulse | CLK 기준 1주기 동안 활성화 |
| Level | 해당 조건이 유지되는 동안 활성화 |
| Data | 지정된 Bit Width의 데이터 |
| Serial | 직렬 통신 신호 |
| Clock | 시스템 Clock |
| Reset | 초기화 신호 |

### 5.6. 신호 이름 규칙

| Suffix | Meaning | Example |
|---|---|---|
| _pulse | 1 Clock 이벤트 | start_pulse |
| _en | 동작 허용 | scan_en |
| _enable | 장치 동작 허용 | motor_enable |
| _req | 요청 신호 | motor_dir_req |
| _valid | 유효 데이터 | rx_valid |
| _busy | 처리 중 | tx_busy |
| _done | 처리 완료 | tx_done |
| _count | 수량 데이터 | current_count |
| _state | 상태 데이터 | system_state |
| _error | 오류 신호 | rx_error |
| _n | Active Low | signal_n |

기존 보드 Port인 CLK 및 RESETN은
기존 실습 소스와의 호환성을 위해 유지한다.

</details>

---

<a name="if-03"></a>

## 6. 개발자 A/B 공통 인터페이스

<details>
<summary><b>개발자 간 데이터 전달 인터페이스 상세 보기</b></summary>

### 6.1. 인터페이스 구성도

```mermaid
flowchart LR
    B["Developer B<br/>Peripheral & I/O"]
    A["Developer A<br/>System Core"]

    B -->|start_pulse| A
    B -->|stop_pulse| A
    B -->|reset_pulse| A
    B -->|product_pulse| A
    B -->|error_event| A
    B -->|target_value 4-bit| A
    B -->|motor_dir_req| A

    A -->|current_count 4-bit| B
    A -->|target_count 4-bit| B
    A -->|system_state 3-bit| B
    A -->|motor_enable| B
    A -->|motor_dir| B
    A -->|done_pulse| B
    A -->|error_pulse| B
    A -->|cmd_reset| B
```

### 6.2. 개발자 B에서 A로 전달

| Signal | Width | Type | Source |
|---|---:|---|---|
| start_pulse | 1 | Pulse | FACT_INPUT_CTRL |
| stop_pulse | 1 | Pulse | FACT_INPUT_CTRL |
| reset_pulse | 1 | Pulse | FACT_INPUT_CTRL |
| product_pulse | 1 | Pulse | FACT_INPUT_CTRL |
| error_event | 1 | Pulse | FACT_INPUT_CTRL |
| target_value | 4 | Data | FACT_INPUT_CTRL |
| motor_dir_req | 1 | Level | FACT_INPUT_CTRL |

### 6.3. 개발자 A에서 B로 전달

| Signal | Width | Type | Source |
|---|---:|---|---|
| current_count | 4 | Data | FACT_REG |
| target_count | 4 | Data | FACT_REG |
| motor_dir | 1 | Level | FACT_REG |
| system_state | 3 | Data | FACT_FSM |
| motor_enable | 1 | Level | FACT_FSM |
| done_pulse | 1 | Pulse | FACT_FSM |
| error_pulse | 1 | Pulse | FACT_FSM |
| cmd_reset | 1 | Pulse | FACT_CMD_CTRL |

### 6.4. 데이터 소유권

| Data | Owner Module |
|---|---|
| current_count | FACT_REG |
| target_count | FACT_REG |
| motor_dir | FACT_REG |
| system_state | FACT_FSM |
| motor_enable | FACT_FSM |
| 입력 이벤트 | FACT_INPUT_CTRL |
| 통합 명령 | FACT_CMD_CTRL |

하나의 신호를 여러 RTL 모듈에서 동시에
구동하지 않는다.

</details>

---

<a name="if-04"></a>

## 7. FACT_ALU 인터페이스

<details>
<summary><b>A-01 — FACT_ALU 상세 보기</b></summary>

### 7.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_ALU |
| File | FACT_ALU.v |
| Owner | Developer A |
| Logic Type | Combinational |
| Reference | CH2_ALU.v |

### 7.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| current_count | Input | 4 | 현재 생산 수량 |
| target_count | Input | 4 | 목표 생산 수량 |
| next_count | Output | 4 | 증가 예정 수량 |
| target_valid | Output | 1 | 목표 수량 유효 여부 |
| target_reached | Output | 1 | 현재 목표 도달 여부 |
| next_reached | Output | 1 | 다음 수량 목표 도달 여부 |
| overflow | Output | 1 | 최대 수량 도달 여부 |

### 7.3. Verilog Port 선언

```verilog
module FACT_ALU (
    input  wire [3:0] current_count,
    input  wire [3:0] target_count,

    output wire [3:0] next_count,
    output wire       target_valid,
    output wire       target_reached,
    output wire       next_reached,
    output wire       overflow
);

// RTL implementation

endmodule
```

### 7.4. 연산 정의

| Output | Condition |
|---|---|
| next_count | current_count + 1 |
| next_count | 현재 수량이 15이면 15 유지 |
| target_valid | target_count != 0 |
| target_reached | 유효한 목표이며 current_count >= target_count |
| next_reached | 유효한 목표이며 next_count >= target_count |
| overflow | current_count == 15 |

### 7.5. 연산 예시

| Current | Target | Next | Valid | Reached | Next Reached |
|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 1 | 0 | 0 | 0 |
| 0 | 5 | 1 | 1 | 0 | 0 |
| 3 | 5 | 4 | 1 | 0 | 0 |
| 4 | 5 | 5 | 1 | 0 | 1 |
| 5 | 5 | 6 | 1 | 1 | 1 |
| 15 | 15 | 15 | 1 | 1 | 1 |

### 7.6. 설계 주의사항

ALU는 실제 생산 수량을 저장하지 않는다.

실제 수량 갱신 여부는 FACT_FSM에서 결정하고,
FACT_REG에서 저장한다.

최대값 15 이후 0으로 돌아가는 Wrap-around를 방지한다.

</details>

---

<a name="if-05"></a>

## 8. FACT_REG 인터페이스

<details>
<summary><b>A-02 — FACT_REG 상세 보기</b></summary>

### 8.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_REG |
| File | FACT_REG.v |
| Owner | Developer A |
| Logic Type | Sequential |

### 8.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| cmd_reset | Input | 1 | 논리적 RESET |
| count_update_en | Input | 1 | 수량 갱신 허용 |
| config_en | Input | 1 | 설정값 갱신 허용 |
| next_count | Input | 4 | ALU 증가 예정 수량 |
| target_value | Input | 4 | 목표 수량 입력 |
| motor_dir_req | Input | 1 | 방향 설정값 |
| dir_update_en | Input | 1 | 방향 설정 갱신 요청 |
| current_count | Output | 4 | 현재 생산 수량 |
| target_count | Output | 4 | 저장된 목표 수량 |
| motor_dir | Output | 1 | 저장된 모터 방향 |

### 8.3. Verilog Port 선언

```verilog
module FACT_REG (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       cmd_reset,
    input  wire       count_update_en,
    input  wire       config_en,

    input  wire [3:0] next_count,
    input  wire [3:0] target_value,

    input  wire       motor_dir_req,
    input  wire       dir_update_en,

    output reg  [3:0] current_count,
    output reg  [3:0] target_count,
    output reg        motor_dir
);

// RTL implementation

endmodule
```

### 8.4. 동작 조건

| Condition | Operation |
|---|---|
| RESETN = 0 | 전체 Register 초기화 |
| cmd_reset = 1 | 생산 정보 및 설정 초기화 |
| count_update_en = 1 | current_count에 next_count 저장 |
| config_en = 1 | target_value 저장 |
| config_en = 1 및 dir_update_en = 1 | motor_dir_req 저장 |
| 그 외 | 기존 값 유지 |

### 8.5. 설정값 변경 기준

목표 수량과 모터 방향은 IDLE 상태에서만 변경한다.

RUN, STOP, DONE, ERROR 상태에서는
설정값을 유지한다.

논리적 RESET 이후 IDLE 상태로 복귀하면
목표 수량 및 방향을 다시 설정할 수 있다.

### 8.6. 처리 우선순위

```text
Hardware RESET
    >
Logical RESET
    >
Register Update
    >
Hold
```

</details>

---

<a name="if-06"></a>

## 9. FACT_FSM 인터페이스

<details>
<summary><b>A-03 — FACT_FSM 상세 보기</b></summary>

### 9.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_FSM |
| File | FACT_FSM.v |
| Owner | Developer A |
| Logic Type | FSM |

### 9.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| cmd_start | Input | 1 | START 명령 |
| cmd_stop | Input | 1 | STOP 명령 |
| cmd_reset | Input | 1 | RESET 명령 |
| cmd_product | Input | 1 | 제품 감지 명령 |
| cmd_error | Input | 1 | 오류 이벤트 |
| target_valid | Input | 1 | 목표 수량 유효 |
| target_reached | Input | 1 | 현재 목표 도달 |
| next_reached | Input | 1 | 다음 수량 목표 도달 |
| system_state | Output | 3 | 현재 시스템 상태 |
| motor_enable | Output | 1 | 모터 운전 허용 |
| count_update_en | Output | 1 | 수량 갱신 허용 |
| config_en | Output | 1 | 설정값 변경 허용 |
| done_pulse | Output | 1 | 생산 완료 이벤트 |
| error_pulse | Output | 1 | 오류 발생 이벤트 |

### 9.3. Verilog Port 선언

```verilog
module FACT_FSM (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       cmd_start,
    input  wire       cmd_stop,
    input  wire       cmd_reset,
    input  wire       cmd_product,
    input  wire       cmd_error,

    input  wire       target_valid,
    input  wire       target_reached,
    input  wire       next_reached,

    output reg  [2:0] system_state,

    output wire       motor_enable,
    output wire       count_update_en,
    output wire       config_en,

    output reg        done_pulse,
    output reg        error_pulse
);

// RTL implementation

endmodule
```

### 9.4. 상태 전이 구성도

```mermaid
stateDiagram-v2
    [*] --> IDLE

    IDLE --> RUN: START and Valid Target
    RUN --> STOP: STOP
    STOP --> RUN: START

    RUN --> DONE: Target Reached

    IDLE --> ERROR: ERROR Event
    RUN --> ERROR: ERROR Event
    STOP --> ERROR: ERROR Event
    DONE --> ERROR: ERROR Event

    RUN --> IDLE: RESET
    STOP --> IDLE: RESET
    DONE --> IDLE: RESET
    ERROR --> IDLE: RESET
```

### 9.5. 상태 전이 조건

| Current State | Condition | Next State |
|---|---|---|
| Any | Hardware RESET | IDLE |
| Any | cmd_reset | IDLE |
| Any | cmd_error | ERROR |
| IDLE | Valid START | RUN |
| IDLE | Invalid Target START | IDLE |
| RUN | STOP | STOP |
| RUN | Target Reached | DONE |
| RUN | Product and Next Reached | DONE |
| STOP | START and Valid Target | RUN |
| DONE | START | DONE |
| ERROR | START | ERROR |
| Any | 해당 조건 없음 | Hold |

### 9.6. 상태별 출력

| State | Motor Enable | Config Enable | Product Count |
|---|---:|---:|---|
| IDLE | 0 | 1 | Disabled |
| RUN | 1 | 0 | Enabled |
| STOP | 0 | 0 | Disabled |
| DONE | 0 | 0 | Disabled |
| ERROR | 0 | 0 | Disabled |

### 9.7. 수량 증가 조건

수량 갱신은 다음 조건을 모두 만족해야 한다.

```text
system_state == RUN
cmd_product == 1
target_valid == 1
target_reached == 0
cmd_reset == 0
cmd_error == 0
cmd_stop == 0
```

count_update_en은 위 조건에 따라
현재 Clock Edge에서 FACT_REG가 수량을
갱신할 수 있도록 생성한다.

### 9.8. 생산 완료 이벤트

현재 수량이 4이고 목표 수량이 5인 경우:

```text
Current Count = 4
Target Count  = 5

Product Event
    |
    v
ALU Next Count = 5
    |
    v
next_reached = 1
    |
    +--> FACT_REG : Count = 5
    |
    +--> FACT_FSM : DONE
    |
    +--> Motor Enable = 0
    |
    +--> done_pulse = 1
```

최종 제품 감지 이벤트를 처리하는 동일한 Clock Edge에서
수량 저장 및 DONE 상태 전이가 이루어져야 한다.

### 9.9. 명령 우선순위

| Priority | Command |
|---:|---|
| 1 | Hardware RESET |
| 2 | Logical RESET |
| 3 | ERROR |
| 4 | STOP |
| 5 | Product Count / Target Completion |
| 6 | START |
| 7 | Hold |

STOP과 제품 감지가 동시에 발생하면
STOP을 우선 처리하며 수량을 증가시키지 않는다.

ERROR와 START가 동시에 발생하면
ERROR를 우선 처리한다.

### 9.10. 이벤트 Pulse 기준

done_pulse는 DONE 상태로 최초 진입할 때
1 Clock 동안 발생한다.

error_pulse는 ERROR 상태로 최초 진입할 때
1 Clock 동안 발생한다.

해당 상태가 유지되는 동안 반복 발생하지 않는다.

</details>

---

<a name="if-07"></a>

## 10. FACT_CMD_CTRL 인터페이스

<details>
<summary><b>A-04 — FACT_CMD_CTRL 상세 보기</b></summary>

### 10.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_CMD_CTRL |
| File | FACT_CMD_CTRL.v |
| Owner | Developer A |

### 10.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| start_pulse | Input | 1 | 보드 START |
| stop_pulse | Input | 1 | 보드 STOP |
| reset_pulse | Input | 1 | 보드 RESET |
| product_pulse | Input | 1 | 보드 제품 감지 |
| error_event | Input | 1 | 보드 오류 이벤트 |
| motor_dir_req | Input | 1 | 보드 방향 설정 |
| rx_data | Input | 8 | UART 수신 데이터 |
| rx_valid | Input | 1 | UART 수신 완료 |
| system_state | Input | 3 | 현재 시스템 상태 |
| cmd_start | Output | 1 | 통합 START |
| cmd_stop | Output | 1 | 통합 STOP |
| cmd_reset | Output | 1 | 통합 RESET |
| cmd_product | Output | 1 | 통합 제품 감지 |
| cmd_error | Output | 1 | 통합 오류 |
| dir_value | Output | 1 | 통합 방향 설정값 |
| dir_update_en | Output | 1 | 방향 설정 갱신 요청 |
| status_req | Output | 1 | 상태 조회 요청 |

### 10.3. Verilog Port 선언

```verilog
module FACT_CMD_CTRL (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       start_pulse,
    input  wire       stop_pulse,
    input  wire       reset_pulse,
    input  wire       product_pulse,
    input  wire       error_event,

    input  wire       motor_dir_req,

    input  wire [7:0] rx_data,
    input  wire       rx_valid,

    input  wire [2:0] system_state,

    output reg        cmd_start,
    output reg        cmd_stop,
    output reg        cmd_reset,
    output reg        cmd_product,
    output reg        cmd_error,

    output reg        dir_value,
    output reg        dir_update_en,
    output reg        status_req
);

// RTL implementation

endmodule
```

### 10.4. UART 명령어 정의

| Command | HEX | Output |
|---|---|---|
| S | 8'h53 | cmd_start |
| P | 8'h50 | cmd_stop |
| R | 8'h52 | cmd_reset |
| C | 8'h43 | cmd_product |
| F | 8'h46 | dir_value = 0 |
| B | 8'h42 | dir_value = 1 |
| Q | 8'h51 | status_req |

### 10.5. 명령 처리 기준

- 버튼 및 UART 명령을 공통 명령으로 변환한다.
- 동일한 종류의 동시 이벤트는 하나로 처리한다.
- 명령 출력은 1 Clock Pulse로 생성한다.
- 최종 상태 변경 우선순위는 FACT_FSM에서 적용한다.
- 정의되지 않은 UART 명령은 무시한다.
- CR 및 LF 문자는 무시한다.
- 방향 변경은 IDLE 상태에서만 허용한다.

### 10.6. 모터 방향 설정 충돌 방지

BUS Switch 방향값과 UART 방향 명령이
서로 충돌하지 않도록 다음 기준을 적용한다.

- IDLE 진입 시 BUS Switch 방향값을 반영한다.
- IDLE 상태에서 BUS Switch 값이 변경되면 반영한다.
- UART F 또는 B 명령이 수신되면 방향을 변경한다.
- BUS Switch 값이 변경되지 않는 동안 UART 설정을 유지한다.
- 동일 Clock에 방향 Switch 변경과 UART 명령이 발생하면
  UART 명령을 우선한다.
- RUN, STOP, DONE, ERROR 상태에서는 방향 변경을 무시한다.

dir_update_en은 유효한 방향 변경 요청이
발생할 때만 활성화한다.

</details>

---

<a name="if-08"></a>

## 11. FACT_UART_RX 인터페이스

<details>
<summary><b>A-05 — FACT_UART_RX 상세 보기</b></summary>

### 11.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_UART_RX |
| File | FACT_UART_RX.v |
| Owner | Developer A |
| Reference | 기존 CH3_RS232 RX |

### 11.2. Parameter 정의

| Parameter | Description |
|---|---|
| CLK_FREQ_HZ | 실제 시스템 Clock 주파수 |
| BAUD_RATE | UART 통신 속도 |

### 11.3. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| RXD | Input | 1 | UART 수신 |
| rx_data | Output | 8 | 수신 데이터 |
| rx_valid | Output | 1 | 정상 수신 완료 Pulse |
| rx_busy | Output | 1 | 수신 진행 상태 |
| rx_error | Output | 1 | Framing Error Pulse |

### 11.4. Verilog Port 선언

```verilog
module FACT_UART_RX #(
    parameter integer CLK_FREQ_HZ = 0,
    parameter integer BAUD_RATE   = 9600
)(
    input  wire       CLK,
    input  wire       RESETN,
    input  wire       RXD,

    output reg  [7:0] rx_data,
    output reg        rx_valid,
    output reg        rx_busy,
    output reg        rx_error
);

// RTL implementation

endmodule
```

CLK_FREQ_HZ의 0은 미확정 상태를 나타내는 값이다.

실제 구현 및 Compilation 전에 반드시
유효한 Clock 주파수로 설정해야 한다.

### 11.5. UART 수신 설정

| Item | Value |
|---|---|
| Baud Rate | 9600 bps |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1 |
| Bit Order | LSB First |
| Idle Level | High |

### 11.6. 수신 동작

```mermaid
flowchart TD
    A["RX Idle"]
    B["Start Bit Detect"]
    C["Start Bit Validation"]
    D["Receive 8 Data Bits"]
    E["Stop Bit Check"]
    F{"Valid Frame?"}
    G["rx_valid Pulse"]
    H["rx_error Pulse"]

    A --> B --> C --> D --> E --> F
    F -->|YES| G --> A
    F -->|NO| H --> A
```

RXD는 비동기 입력이므로
2단 Flip-Flop 동기화를 적용한다.

Stop Bit가 정상인 경우에만 rx_valid를 발생시킨다.

UART Framing Error는 V1.0에서 통신 오류로 처리하며,
자동으로 생산 시스템 ERROR 상태를 발생시키지 않는다.

</details>

---

<a name="if-09"></a>

## 12. FACT_UART_TX 인터페이스

<details>
<summary><b>A-06 — FACT_UART_TX 상세 보기</b></summary>

### 12.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_UART_TX |
| File | FACT_UART_TX.v |
| Owner | Developer A |
| Reference | 기존 CH3_RS232 TX |

### 12.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| tx_data | Input | 8 | 송신 데이터 |
| tx_start | Input | 1 | 송신 시작 Pulse |
| TXD | Output | 1 | UART 송신 |
| tx_busy | Output | 1 | 송신 진행 상태 |
| tx_done | Output | 1 | 송신 완료 Pulse |

### 12.3. Verilog Port 선언

```verilog
module FACT_UART_TX #(
    parameter integer CLK_FREQ_HZ = 0,
    parameter integer BAUD_RATE   = 9600
)(
    input  wire       CLK,
    input  wire       RESETN,

    input  wire [7:0] tx_data,
    input  wire       tx_start,

    output reg        TXD,
    output reg        tx_busy,
    output reg        tx_done
);

// RTL implementation

endmodule
```

### 12.4. 송신 조건

| tx_start | tx_busy | Operation |
|---|---|---|
| 0 | 0 | Idle |
| 1 | 0 | Accept Data and Start |
| 0 | 1 | Continue Transmission |
| 1 | 1 | Ignore New Request |

tx_start가 유효한 Clock Edge에서
tx_data를 내부 Register에 저장한다.

tx_busy가 활성화된 동안에는
새로운 데이터를 받지 않는다.

### 12.5. UART Frame

```text
Idle   Start       Data Bits        Stop

  1      0     D0 D1 D2 D3 D4 D5 D6 D7   1
```

### 12.6. 송신 완료 기준

Stop Bit의 전체 전송 시간이 완료된 후
tx_busy를 해제하고 tx_done을 1 Clock 발생시킨다.

</details>

---

<a name="if-10"></a>

## 13. FACT_STATUS_TX 인터페이스

<details>
<summary><b>A-07 — FACT_STATUS_TX 상세 보기</b></summary>

### 13.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_STATUS_TX |
| File | FACT_STATUS_TX.v |
| Owner | Developer A |

### 13.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| status_req | Input | 1 | 상태 조회 요청 |
| current_count | Input | 4 | 현재 수량 |
| target_count | Input | 4 | 목표 수량 |
| system_state | Input | 3 | 시스템 상태 |
| motor_dir | Input | 1 | 모터 방향 |
| tx_busy | Input | 1 | UART 송신 진행 |
| tx_done | Input | 1 | UART 송신 완료 |
| tx_data | Output | 8 | 송신 문자 |
| tx_start | Output | 1 | 송신 시작 |
| status_busy | Output | 1 | 상태 응답 진행 |

### 13.3. Verilog Port 선언

```verilog
module FACT_STATUS_TX (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       status_req,

    input  wire [3:0] current_count,
    input  wire [3:0] target_count,
    input  wire [2:0] system_state,
    input  wire       motor_dir,

    input  wire       tx_busy,
    input  wire       tx_done,

    output reg  [7:0] tx_data,
    output reg        tx_start,
    output reg        status_busy
);

// RTL implementation

endmodule
```

### 13.4. 응답 형식

```text
STATE=RUN,CNT=03,TGT=10,DIR=F
```

응답 문자열 마지막에는 CR 및 LF를 추가한다.

```text
0x0D 0x0A
```

### 13.5. 상태 응답 데이터

| State | ASCII Text |
|---|---|
| IDLE | IDLE |
| RUN | RUN |
| STOP | STOP |
| DONE | DONE |
| ERROR | ERROR |

| Motor Direction | ASCII Text |
|---|---|
| CW | F |
| CCW | B |

### 13.6. 데이터 일관성

status_req를 수락하는 시점에
현재 수량, 목표 수량, 상태 및 방향을
내부 Snapshot Register에 저장한다.

응답 전송 도중 생산 수량이 변경되더라도
해당 응답은 최초 Snapshot 데이터를 사용한다.

### 13.7. 송신 Handshake

```mermaid
flowchart TD
    A["Status Request"]
    B["Capture Snapshot"]
    C["Prepare ASCII Character"]
    D{"tx_busy == 0?"}
    E["tx_start Pulse"]
    F["Wait for tx_done"]
    G{"Last Character?"}
    H["Response Complete"]

    A --> B --> C --> D
    D -->|NO| D
    D -->|YES| E --> F --> G
    G -->|NO| C
    G -->|YES| H
```

tx_start는 1 Clock 동안만 활성화한다.

다음 문자는 tx_done을 확인한 후 준비한다.

응답 진행 중 새로운 상태 조회 요청은
V1.0에서는 무시한다.

</details>

---

<a name="if-11"></a>

## 14. FACT_INPUT_CTRL 인터페이스

<details>
<summary><b>B-01 — FACT_INPUT_CTRL 상세 보기</b></summary>

### 14.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_INPUT_CTRL |
| File | FACT_INPUT_CTRL.v |
| Owner | Developer B |

### 14.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| debounce_en | Input | 1 | 입력 샘플링 Enable |
| KEY_START | Input | 1 | START 버튼 |
| KEY_STOP | Input | 1 | STOP 버튼 |
| KEY_PRODUCT | Input | 1 | 제품 감지 버튼 |
| KEY_ERROR | Input | 1 | 오류 버튼 |
| KEY_RESET | Input | 1 | 논리적 RESET 버튼 |
| BUS_SW | Input | 8 | BUS Switch |
| start_pulse | Output | 1 | START 이벤트 |
| stop_pulse | Output | 1 | STOP 이벤트 |
| product_pulse | Output | 1 | 제품 감지 이벤트 |
| error_event | Output | 1 | 오류 이벤트 |
| reset_pulse | Output | 1 | RESET 이벤트 |
| target_value | Output | 4 | 목표 수량 |
| motor_dir_req | Output | 1 | 방향 설정 |

### 14.3. Verilog Port 선언

```verilog
module FACT_INPUT_CTRL (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       debounce_en,

    input  wire       KEY_START,
    input  wire       KEY_STOP,
    input  wire       KEY_PRODUCT,
    input  wire       KEY_ERROR,
    input  wire       KEY_RESET,

    input  wire [7:0] BUS_SW,

    output reg        start_pulse,
    output reg        stop_pulse,
    output reg        product_pulse,
    output reg        error_event,
    output reg        reset_pulse,

    output reg  [3:0] target_value,
    output reg        motor_dir_req
);

// RTL implementation

endmodule
```

### 14.4. 버튼 배정 초안

| Board Button | Logical Port | Function |
|---|---|---|
| Button 1 | KEY_START | START |
| Button 2 | KEY_STOP | STOP |
| Button 3 | KEY_PRODUCT | 제품 감지 |
| Button 4 | KEY_ERROR | 오류 발생 |
| Button D | KEY_RESET | 논리적 RESET |

실제 버튼이 Key Matrix 구조인 경우에는
별도의 Key Scan 로직을 적용한다.

위 Port는 논리적인 버튼 인터페이스이며,
실제 FPGA Pin과 일대일 대응한다고 가정하지 않는다.

### 14.5. BUS Switch 배정

| Board Switch | Logical Bit | Function |
|---|---|---|
| BUS SW1 | BUS_SW[0] | Target Bit 0 |
| BUS SW2 | BUS_SW[1] | Target Bit 1 |
| BUS SW3 | BUS_SW[2] | Target Bit 2 |
| BUS SW4 | BUS_SW[3] | Target Bit 3 |
| BUS SW5 | BUS_SW[4] | Motor Direction |
| BUS SW6 | BUS_SW[5] | Reserved |
| BUS SW7 | BUS_SW[6] | Reserved |
| BUS SW8 | BUS_SW[7] | Reserved |

### 14.6. 입력 처리 구성

```mermaid
flowchart LR
    A["Physical Input"]
    B["Synchronizer"]
    C["Debounce"]
    D["Edge Detection"]
    E["1 Clock Pulse"]

    A --> B --> C --> D --> E
```

### 14.7. 버튼 처리 기준

- 비동기 입력은 2단 동기화를 적용한다.
- 버튼 채터링을 제거한다.
- 버튼 1회 입력당 Pulse 1개를 생성한다.
- 버튼을 계속 누르고 있어도 반복 Pulse를 생성하지 않는다.
- 버튼 해제 후 재입력을 허용한다.
- RESET 해제 시 눌린 버튼에 의한 오동작을 방지한다.

### 14.8. BUS Switch 처리 기준

BUS Switch 데이터는 동기화 및 안정화 후 사용한다.

여러 Bit가 동시에 변경될 수 있으므로
일정 시간 동안 동일한 값이 유지된 경우에만
새로운 target_value를 출력하도록 한다.

실제 Switch Bit 순서와 Active Level은
보드 테스트를 통해 확인한다.

</details>

---

<a name="if-12"></a>

## 15. FACT_TIMER 인터페이스

<details>
<summary><b>B-02 — FACT_TIMER 상세 보기</b></summary>

### 15.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_TIMER |
| File | FACT_TIMER.v |
| Owner | Developer B |
| Reference | CH3_TIME.v |

### 15.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| debounce_en | Output | 1 | 입력 샘플링 Enable |
| scan_en | Output | 1 | 7-Segment Scan Enable |
| motor_step_en | Output | 1 | Motor Step Enable |
| piezo_tick_en | Output | 1 | PIEZO 시간 기준 |
| lcd_tick_en | Output | 1 | LCD 시간 기준 |

### 15.3. Parameter 정의

| Parameter | Proposed Value |
|---|---|
| CLK_FREQ_HZ | TBD |
| DEBOUNCE_TICK_HZ | 1000 |
| SEG_SCAN_HZ | 1000 |
| MOTOR_STEP_HZ | 100 |
| PIEZO_TICK_HZ | 10000 |
| LCD_TICK_HZ | 1000000 |

모든 값은 실제 보드 Clock과 장치 사양에 따라
조정할 수 있다.

### 15.4. Verilog Port 선언

```verilog
module FACT_TIMER #(
    parameter integer CLK_FREQ_HZ      = 0,
    parameter integer DEBOUNCE_TICK_HZ = 1000,
    parameter integer SEG_SCAN_HZ      = 1000,
    parameter integer MOTOR_STEP_HZ    = 100,
    parameter integer PIEZO_TICK_HZ    = 10000,
    parameter integer LCD_TICK_HZ      = 1000000
)(
    input  wire CLK,
    input  wire RESETN,

    output reg  debounce_en,
    output reg  scan_en,
    output reg  motor_step_en,
    output reg  piezo_tick_en,
    output reg  lcd_tick_en
);

// RTL implementation

endmodule
```

### 15.5. Enable 생성 기준

```text
DIV_COUNT = CLK_FREQ_HZ / TICK_FREQ_HZ
```

Counter가 DIV_COUNT - 1에 도달하면
Enable Pulse를 1 Clock 생성한다.

정수 나눗셈에 따른 주기 오차를 검토해야 한다.

TICK_FREQ_HZ는 0보다 커야 하며
CLK_FREQ_HZ보다 클 수 없다.

### 15.6. 설계 주의사항

PIEZO의 실제 음파 주파수는
FACT_PIEZO_CTRL 내부에서 생성한다.

LCD의 Enable Pulse 폭과 명령 대기시간은
FACT_LCD_CTRL 내부에서 제어한다.

FACT_TIMER는 각 장치의 공통 시간 기준을 제공한다.

</details>

---

<a name="if-13"></a>

## 16. FACT_SEG_CTRL 인터페이스

<details>
<summary><b>B-03 — FACT_SEG_CTRL 상세 보기</b></summary>

### 16.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_SEG_CTRL |
| File | FACT_SEG_CTRL.v |
| Owner | Developer B |
| Reference | CH3_SEG_DISP.v |

### 16.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| scan_en | Input | 1 | Scan Enable |
| current_count | Input | 4 | 현재 생산 수량 |
| target_count | Input | 4 | 목표 생산 수량 |
| SEG_COM | Output | 8 | 자리 선택 |
| SEG_DATA | Output | 8 | Segment 출력 |

### 16.3. Verilog Port 선언

```verilog
module FACT_SEG_CTRL (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       scan_en,

    input  wire [3:0] current_count,
    input  wire [3:0] target_count,

    output reg  [7:0] SEG_COM,
    output reg  [7:0] SEG_DATA
);

// RTL implementation

endmodule
```

### 16.4. 표시 구조

```text
+-----------------+-----------------+
|  Current Count  |  Target Count   |
+-----------------+-----------------+
| 0   0   0   3   | 0   0   1   0   |
+-----------------+-----------------+
  1   2   3   4     5   6   7   8
```

### 16.5. 표시 예시

| Current | Target | Display |
|---:|---:|---|
| 0 | 0 | 0000 0000 |
| 0 | 5 | 0000 0005 |
| 3 | 10 | 0003 0010 |
| 10 | 10 | 0010 0010 |
| 15 | 15 | 0015 0015 |

### 16.6. Scan 기준

- 한 번에 한 자리만 활성화한다.
- 8자리를 순차적으로 Scan한다.
- 자리 변경 시 Ghosting을 방지한다.
- Segment 데이터와 COM 출력의 타이밍을 일치시킨다.
- 실제 출력 극성과 자리 순서를 확인한다.

SEG_COM 및 SEG_DATA의 Active Level은
기존 정상 동작한 HBE-Combo III 실습 소스를
기준으로 검증한 후 적용한다.

</details>

---

<a name="if-14"></a>

## 17. FACT_STEP_MOTOR 인터페이스

<details>
<summary><b>B-04 — FACT_STEP_MOTOR 상세 보기</b></summary>

### 17.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_STEP_MOTOR |
| File | FACT_STEP_MOTOR.v |
| Owner | Developer B |
| Reference | CH3_STEP.v |

### 17.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| motor_step_en | Input | 1 | Step Enable |
| motor_enable | Input | 1 | 운전 허용 |
| motor_dir | Input | 1 | 회전 방향 |
| MOTOR_DATA | Output | 4 | 모터 제어 출력 |

### 17.3. Verilog Port 선언

```verilog
module FACT_STEP_MOTOR (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       motor_step_en,
    input  wire       motor_enable,
    input  wire       motor_dir,

    output reg  [3:0] MOTOR_DATA
);

// RTL implementation

endmodule
```

### 17.4. 동작 정의

| Enable | Direction | Operation |
|---|---|---|
| 0 | X | STOP |
| 1 | 0 | CW |
| 1 | 1 | CCW |

### 17.5. Half-Step Sequence

기존 CH3_STEP Half-Step 테스트 결과를 참고하여
다음 8상 Sequence를 우선 적용한다.

| Step Index | Motor Data |
|---:|---|
| 0 | 1100 |
| 1 | 0100 |
| 2 | 0110 |
| 3 | 0010 |
| 4 | 0011 |
| 5 | 0001 |
| 6 | 1001 |
| 7 | 1000 |

정회전 및 역회전은 Step Index의
증가 또는 감소로 구현한다.

실제 CW 및 CCW 방향은 보드에서 확인한다.

### 17.6. 정지 조건

motor_enable이 0인 경우에는
motor_step_en과 관계없이 정지해야 한다.

하드웨어 RESET, STOP, DONE, ERROR 상태에서
모터가 계속 구동되지 않아야 한다.

정지 시 코일 비활성화 출력값은
실제 모터 구동 회로의 Active Level을 확인한 후 확정한다.

4'b0000을 무조건 안전한 정지값으로 가정하지 않는다.

</details>

---

<a name="if-15"></a>

## 18. FACT_PIEZO_CTRL 인터페이스

<details>
<summary><b>B-05 — FACT_PIEZO_CTRL 상세 보기</b></summary>

### 18.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_PIEZO_CTRL |
| File | FACT_PIEZO_CTRL.v |
| Owner | Developer B |

### 18.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| cmd_reset | Input | 1 | 논리적 RESET |
| piezo_tick_en | Input | 1 | 시간 기준 Enable |
| done_pulse | Input | 1 | 완료 이벤트 |
| error_pulse | Input | 1 | 오류 이벤트 |
| PIEZO | Output | 1 | PIEZO 출력 |

### 18.3. Verilog Port 선언

```verilog
module FACT_PIEZO_CTRL (
    input  wire CLK,
    input  wire RESETN,

    input  wire cmd_reset,
    input  wire piezo_tick_en,

    input  wire done_pulse,
    input  wire error_pulse,

    output reg  PIEZO
);

// RTL implementation

endmodule
```

### 18.4. 알림음 정의 초안

| Event | Frequency | Duration | Pattern |
|---|---:|---:|---|
| DONE | 1000 Hz | 500 ms | 1회 |
| ERROR | 500 Hz | 200 ms ON/OFF | 3회 |

주파수 및 지속 시간은
실제 PIEZO 동작 확인 후 조정한다.

### 18.5. 처리 우선순위

```text
Hardware RESET
    >
Logical RESET
    >
ERROR Alarm
    >
DONE Alarm
    >
Silence
```

ERROR 이벤트가 완료음 출력 중 발생하면
완료음을 중단하고 오류 경보음을 출력한다.

이벤트가 1 Clock만 발생하더라도
내부 상태와 Counter를 이용하여
정해진 시간 동안 알림음을 유지한다.

</details>

---

<a name="if-16"></a>

## 19. FACT_LCD_CTRL 인터페이스

<details>
<summary><b>B-06 — FACT_LCD_CTRL 상세 보기</b></summary>

### 19.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_LCD_CTRL |
| File | FACT_LCD_CTRL.v |
| Owner | Developer B |

### 19.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| lcd_tick_en | Input | 1 | LCD Timing Enable |
| system_state | Input | 3 | 시스템 상태 |
| current_count | Input | 4 | 현재 수량 |
| target_count | Input | 4 | 목표 수량 |
| LCD_E | Output | 1 | LCD Enable |
| LCD_RS | Output | 1 | Register Select |
| LCD_RW | Output | 1 | Read/Write Select |
| LCD_DATA | Output | 8 | LCD Data |

### 19.3. Verilog Port 선언

```verilog
module FACT_LCD_CTRL (
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       lcd_tick_en,

    input  wire [2:0] system_state,
    input  wire [3:0] current_count,
    input  wire [3:0] target_count,

    output reg        LCD_E,
    output reg        LCD_RS,
    output wire       LCD_RW,
    output reg  [7:0] LCD_DATA
);

// RTL implementation

endmodule
```

### 19.4. LCD 제어 기준

8-bit Parallel Interface와
Write-only 동작을 우선 적용한다.

| Signal | Value | Function |
|---|---|---|
| LCD_RS | 0 | Command |
| LCD_RS | 1 | Character Data |
| LCD_RW | 0 | Write |
| LCD_E | Pulse | Data Transfer |

LCD_RW를 0으로 고정하는 경우
Busy Flag를 읽을 수 없으므로
장치 사양에 맞는 명령 대기시간을 확보한다.

### 19.5. 상태별 표시

| State | LINE 1 | LINE 2 |
|---|---|---|
| IDLE | FACT READY | CNT:00 TGT:05 |
| RUN | FACT RUNNING | CNT:03 TGT:05 |
| STOP | FACT STOPPED | CNT:03 TGT:05 |
| DONE | FACT COMPLETE | CNT:05 TGT:05 |
| ERROR | FACT ERROR | CHECK SYSTEM |

16문자 2행 LCD를 가정한 표시 예시이다.

실제 LCD 또는 VFD 장치의 규격을 확인한 후
초기화 명령 및 표시 주소를 확정한다.

### 19.6. 화면 갱신 기준

- 하드웨어 RESET 이후 LCD 초기화를 수행한다.
- 상태 및 수량 변경을 감지한다.
- 표시 데이터를 Snapshot으로 저장한다.
- 문자 전송 도중 데이터가 변경되어도
  현재 전송 데이터의 일관성을 유지한다.
- 전송 완료 후 최신 데이터로 다시 갱신한다.
- 불필요한 Clear Display 반복을 방지한다.

</details>

---

<a name="if-17"></a>

## 20. FACT_LED_CTRL 인터페이스

<details>
<summary><b>B-07 — FACT_LED_CTRL 상세 보기</b></summary>

### 20.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_LED_CTRL |
| File | FACT_LED_CTRL.v |
| Owner | Developer B |
| Priority | Optional |

### 20.2. Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| system_state | Input | 3 | 시스템 상태 |
| motor_enable | Input | 1 | 모터 운전 상태 |
| motor_dir | Input | 1 | 모터 방향 |
| LED | Output | 8 | LED 표시 |

### 20.3. Verilog Port 선언

```verilog
module FACT_LED_CTRL (
    input  wire [2:0] system_state,
    input  wire       motor_enable,
    input  wire       motor_dir,

    output reg  [7:0] LED
);

// RTL implementation

endmodule
```

### 20.4. LED 기능 배정 초안

| LED | Function |
|---|---|
| LED[0] | IDLE |
| LED[1] | RUN |
| LED[2] | STOP |
| LED[3] | DONE |
| LED[4] | ERROR |
| LED[5] | Motor Enable |
| LED[6] | CW |
| LED[7] | CCW |

LED[6] 및 LED[7]은 모터 운전 중에만
회전 방향을 표시하도록 한다.

실제 LED Active Level은 보드 테스트 후 확정한다.

</details>

---

<a name="if-18"></a>

## 21. FACT_TOP 인터페이스

<details>
<summary><b>A-08 — FACT_TOP 상세 보기</b></summary>

### 21.1. 모듈 정보

| 항목 | 내용 |
|---|---|
| Module | FACT_TOP |
| File | FACT_TOP.v |
| Owner | Developer A |
| Reviewer | Developer B |
| Testbench Owner | Developer B |

### 21.2. 논리적 외부 Port 정의

| Port | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | 시스템 Clock |
| RESETN | Input | 1 | 하드웨어 RESET |
| KEY_START | Input | 1 | START |
| KEY_STOP | Input | 1 | STOP |
| KEY_PRODUCT | Input | 1 | 제품 감지 |
| KEY_ERROR | Input | 1 | 오류 발생 |
| KEY_RESET | Input | 1 | 논리적 RESET |
| BUS_SW | Input | 8 | 설정 Switch |
| RXD | Input | 1 | UART RX |
| TXD | Output | 1 | UART TX |
| SEG_COM | Output | 8 | Segment 자리 선택 |
| SEG_DATA | Output | 8 | Segment 데이터 |
| MOTOR_DATA | Output | 4 | Step Motor |
| PIEZO | Output | 1 | PIEZO |
| LCD_E | Output | 1 | LCD Enable |
| LCD_RS | Output | 1 | LCD Register Select |
| LCD_RW | Output | 1 | LCD Read/Write |
| LCD_DATA | Output | 8 | LCD 데이터 |
| LED | Output | 8 | LED — 선택 |

### 21.3. Verilog Port 선언 초안

```verilog
module FACT_TOP #(
    parameter integer CLK_FREQ_HZ = 0,
    parameter integer BAUD_RATE   = 9600
)(
    input  wire       CLK,
    input  wire       RESETN,

    input  wire       KEY_START,
    input  wire       KEY_STOP,
    input  wire       KEY_PRODUCT,
    input  wire       KEY_ERROR,
    input  wire       KEY_RESET,

    input  wire [7:0] BUS_SW,

    input  wire       RXD,
    output wire       TXD,

    output wire [7:0] SEG_COM,
    output wire [7:0] SEG_DATA,

    output wire [3:0] MOTOR_DATA,
    output wire       PIEZO,

    output wire       LCD_E,
    output wire       LCD_RS,
    output wire       LCD_RW,
    output wire [7:0] LCD_DATA,

    output wire [7:0] LED
);

// Internal wire declarations

// RTL module instantiation

endmodule
```

위 선언은 논리적 TOP 인터페이스이다.

실제 Key Matrix, 보드 Clock 및 외부 장치 구조에 따라
물리적 FPGA Port를 수정할 수 있다.

### 21.4. 주요 내부 신호

```verilog
wire start_pulse;
wire stop_pulse;
wire reset_pulse;
wire product_pulse;
wire error_event;

wire cmd_start;
wire cmd_stop;
wire cmd_reset;
wire cmd_product;
wire cmd_error;

wire [3:0] target_value;
wire [3:0] current_count;
wire [3:0] target_count;
wire [3:0] next_count;

wire target_valid;
wire target_reached;
wire next_reached;
wire overflow;

wire motor_dir_req;
wire dir_value;
wire dir_update_en;

wire motor_enable;
wire motor_dir;

wire count_update_en;
wire config_en;

wire [2:0] system_state;

wire done_pulse;
wire error_pulse;

wire debounce_en;
wire scan_en;
wire motor_step_en;
wire piezo_tick_en;
wire lcd_tick_en;

wire [7:0] rx_data;
wire rx_valid;
wire rx_busy;
wire rx_error;

wire [7:0] tx_data;
wire tx_start;
wire tx_busy;
wire tx_done;

wire status_req;
wire status_busy;
```

### 21.5. 모듈 Instance 이름

| Module | Instance Name |
|---|---|
| FACT_ALU | u_alu |
| FACT_REG | u_reg |
| FACT_FSM | u_fsm |
| FACT_CMD_CTRL | u_cmd_ctrl |
| FACT_UART_RX | u_uart_rx |
| FACT_UART_TX | u_uart_tx |
| FACT_STATUS_TX | u_status_tx |
| FACT_INPUT_CTRL | u_input_ctrl |
| FACT_TIMER | u_timer |
| FACT_SEG_CTRL | u_seg_ctrl |
| FACT_STEP_MOTOR | u_step_motor |
| FACT_PIEZO_CTRL | u_piezo_ctrl |
| FACT_LCD_CTRL | u_lcd_ctrl |
| FACT_LED_CTRL | u_led_ctrl |

### 21.6. 모듈 연결 방식

Port 연결은 Named Port Mapping을 사용한다.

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

FACT_CMD_CTRL의 dir_value는
FACT_REG의 motor_dir_req에 연결한다.

```verilog
.motor_dir_req(dir_value)
```

Positional Port Mapping은
모듈 통합 오류 방지를 위해 사용하지 않는 것을 권장한다.

### 21.7. 주요 신호 연결표

| Source Module | Output | Destination Module |
|---|---|---|
| INPUT_CTRL | start_pulse | CMD_CTRL |
| INPUT_CTRL | stop_pulse | CMD_CTRL |
| INPUT_CTRL | reset_pulse | CMD_CTRL |
| INPUT_CTRL | product_pulse | CMD_CTRL |
| INPUT_CTRL | error_event | CMD_CTRL |
| INPUT_CTRL | target_value | REG |
| INPUT_CTRL | motor_dir_req | CMD_CTRL |
| UART_RX | rx_data | CMD_CTRL |
| UART_RX | rx_valid | CMD_CTRL |
| CMD_CTRL | cmd_start | FSM |
| CMD_CTRL | cmd_stop | FSM |
| CMD_CTRL | cmd_reset | FSM, REG, PIEZO_CTRL |
| CMD_CTRL | cmd_product | FSM |
| CMD_CTRL | cmd_error | FSM |
| CMD_CTRL | dir_value | REG |
| CMD_CTRL | dir_update_en | REG |
| CMD_CTRL | status_req | STATUS_TX |
| REG | current_count | ALU, SEG_CTRL, LCD_CTRL, STATUS_TX |
| REG | target_count | ALU, SEG_CTRL, LCD_CTRL, STATUS_TX |
| REG | motor_dir | STEP_MOTOR, LED_CTRL, STATUS_TX |
| ALU | next_count | REG |
| ALU | target_valid | FSM |
| ALU | target_reached | FSM |
| ALU | next_reached | FSM |
| FSM | count_update_en | REG |
| FSM | config_en | REG |
| FSM | motor_enable | STEP_MOTOR, LED_CTRL |
| FSM | system_state | CMD_CTRL, LCD_CTRL, LED_CTRL, STATUS_TX |
| FSM | done_pulse | PIEZO_CTRL |
| FSM | error_pulse | PIEZO_CTRL |
| TIMER | debounce_en | INPUT_CTRL |
| TIMER | scan_en | SEG_CTRL |
| TIMER | motor_step_en | STEP_MOTOR |
| TIMER | piezo_tick_en | PIEZO_CTRL |
| TIMER | lcd_tick_en | LCD_CTRL |
| STATUS_TX | tx_data | UART_TX |
| STATUS_TX | tx_start | UART_TX |
| UART_TX | tx_busy | STATUS_TX |
| UART_TX | tx_done | STATUS_TX |

overflow, rx_busy, rx_error 및 status_busy는
테스트 및 진단 목적으로 관찰할 수 있다.

LED_CTRL을 구현하지 않는 경우에는
LED 출력에 보드 기준 비활성값을 연결한다.

</details>

---

<a name="if-19"></a>

## 22. UART 통신 프로토콜

<details>
<summary><b>PC와 FPGA 사이의 통신 규격 상세 보기</b></summary>

### 22.1. 통신 설정

| Item | Value |
|---|---|
| Communication | UART / RS-232 |
| Baud Rate | 9600 bps |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1 |
| Flow Control | None |
| Encoding | ASCII |
| Mode | Full Duplex |

### 22.2. PC에서 FPGA로 전송

| Command | HEX | Function |
|---|---|---|
| S | 53 | START |
| P | 50 | STOP |
| R | 52 | RESET |
| C | 43 | 제품 감지 |
| F | 46 | 정회전 설정 |
| B | 42 | 역회전 설정 |
| Q | 51 | 상태 조회 |

V1.0에서는 대문자 ASCII 명령만 사용한다.

목표 수량 설정은 BUS Switch를 이용한다.

### 22.3. FPGA에서 PC로 전송

상태 조회 명령 Q에 대한 응답:

```text
STATE=IDLE,CNT=00,TGT=05,DIR=F
```

```text
STATE=RUN,CNT=03,TGT=05,DIR=F
```

```text
STATE=STOP,CNT=03,TGT=05,DIR=F
```

```text
STATE=DONE,CNT=05,TGT=05,DIR=F
```

```text
STATE=ERROR,CNT=03,TGT=05,DIR=F
```

각 응답 문자열 끝에 CR/LF를 추가한다.

### 22.4. 통신 예시

```mermaid
sequenceDiagram
    participant PC
    participant RX as FACT_UART_RX
    participant CMD as FACT_CMD_CTRL
    participant CORE as System Core
    participant TX as FACT_UART_TX

    PC->>RX: S
    RX->>CMD: rx_data / rx_valid
    CMD->>CORE: cmd_start

    PC->>RX: C
    RX->>CMD: rx_data / rx_valid
    CMD->>CORE: cmd_product

    PC->>RX: Q
    RX->>CMD: rx_data / rx_valid
    CMD->>CORE: status_req
    CORE->>TX: Status Response
    TX-->>PC: STATE=RUN,CNT=01,TGT=05,DIR=F
```

### 22.5. 오류 처리

| Condition | Operation |
|---|---|
| Undefined Command | Ignore |
| CR/LF | Ignore |
| Invalid Start Bit | Discard Frame |
| Invalid Stop Bit | rx_error 발생 |
| TX Busy | 새 송신 요청 차단 |
| Status Busy | 추가 Q 요청 무시 |
| ERROR State START | 운전 차단 |
| DONE State START | 운전 차단 |

### 22.6. 물리적 통신 주의사항

FPGA UART 논리 신호와 RS-232 전압 신호는
동일하지 않다.

반드시 HBE-Combo III 보드의
RS-232 Transceiver 및 연결 구조를 확인한다.

RS-232 전압 신호를 FPGA 일반 I/O에
직접 연결하지 않는다.

</details>

---

<a name="if-20"></a>

## 23. 시스템 동작 타이밍

<details>
<summary><b>주요 동작 타이밍 상세 보기</b></summary>

### 23.1. Pulse 신호 기준

```text
Clock Cycle     T0  T1  T2  T3  T4

start_pulse      0   1   0   0   0
```

Pulse 신호는 1 Clock 동안만 활성화한다.

### 23.2. START 동작

다음 표는 FACT_FSM 입력 기준이다.

각 열은 해당 Rising Edge 직후의 상태를 의미하며,
cmd_start는 해당 Edge에서 샘플링되는 값이다.

| Signal | T0 | T1 | T2 |
|---|---:|---:|---:|
| cmd_start | 0 | 1 | 0 |
| target_valid | 1 | 1 | 1 |
| system_state | IDLE | RUN | RUN |
| motor_enable | 0 | 1 | 1 |

### 23.3. 생산 수량 증가

| Signal | T0 | T1 | T2 | T3 |
|---|---:|---:|---:|---:|
| cmd_product | 0 | 1 | 0 | 1 |
| current_count | 0 | 1 | 1 | 2 |
| system_state | RUN | RUN | RUN | RUN |

### 23.4. 목표 수량 도달

목표 수량 5개인 경우:

| Signal | T0 | T1 | T2 |
|---|---:|---:|---:|
| cmd_product | 0 | 1 | 0 |
| current_count | 4 | 5 | 5 |
| target_count | 5 | 5 | 5 |
| system_state | RUN | DONE | DONE |
| motor_enable | 1 | 0 | 0 |
| done_pulse | 0 | 1 | 0 |

### 23.5. STOP 동작

| Signal | T0 | T1 | T2 |
|---|---:|---:|---:|
| cmd_stop | 0 | 1 | 0 |
| current_count | 3 | 3 | 3 |
| system_state | RUN | STOP | STOP |
| motor_enable | 1 | 0 | 0 |

### 23.6. 오류 발생

| Signal | T0 | T1 | T2 |
|---|---:|---:|---:|
| cmd_error | 0 | 1 | 0 |
| system_state | RUN | ERROR | ERROR |
| motor_enable | 1 | 0 | 0 |
| error_pulse | 0 | 1 | 0 |

### 23.7. 동시 명령 처리

| START | STOP | PRODUCT | ERROR | RESET | Result |
|---:|---:|---:|---:|---:|---|
| 1 | 0 | 0 | 0 | 0 | START |
| 1 | 1 | 0 | 0 | 0 | STOP 우선 |
| 0 | 1 | 1 | 0 | 0 | STOP, 수량 유지 |
| 0 | 0 | 1 | 1 | 0 | ERROR, 수량 유지 |
| 1 | 0 | 0 | 1 | 0 | ERROR |
| X | X | X | X | 1 | RESET |

위 결과는 현재 상태에서 허용되는 동작을
전제로 한다.

예를 들어 IDLE 상태에서 STOP이 입력되면
IDLE 상태를 유지한다.

### 23.8. START와 설정값의 관계

START 명령은 FACT_REG에 이미 저장된
target_count를 기준으로 판단한다.

BUS Switch 설정값이 안정화되고 Register에
저장된 이후 START를 입력해야 한다.

설정값 변경과 START가 동일 Clock에 발생하는 경우
기존 저장값을 기준으로 처리한다.

### 23.9. 전체 시스템 동작 순서

```mermaid
sequenceDiagram
    participant USER as User
    participant INPUT as Input Controller
    participant CMD as Command Controller
    participant REG as Register
    participant ALU
    participant FSM
    participant MOTOR as Step Motor
    participant DISP as Display
    participant PIEZO

    USER->>INPUT: Set Target
    INPUT->>REG: target_value

    USER->>INPUT: START
    INPUT->>CMD: start_pulse
    CMD->>FSM: cmd_start
    FSM->>MOTOR: motor_enable = 1

    USER->>INPUT: Product Detect
    INPUT->>CMD: product_pulse
    CMD->>FSM: cmd_product

    REG->>ALU: current_count / target_count
    ALU->>REG: next_count
    ALU->>FSM: next_reached
    FSM->>REG: count_update_en

    REG->>DISP: Updated Count

    FSM->>MOTOR: motor_enable = 0
    FSM->>PIEZO: done_pulse
    FSM->>DISP: DONE
```

위 Sequence는 마지막 제품 감지로
목표 수량에 도달하는 경우를 나타낸다.

</details>

---

<a name="if-21"></a>

## 24. FPGA Pin Assignment

<details>
<summary><b>HBE-Combo III FPGA Pin Assignment 상세 보기</b></summary>

### 24.1. Pin Assignment 관리 기준

개별 테스트 프로젝트의 Pin Assignment는
각 개발자가 관리한다.

최종 통합 프로젝트의 Pin Assignment는
개발자 A가 작성하고 개발자 B가 검토한다.

### 24.2. 기존 실습 확인 Pin

| Port | FPGA Pin | Status |
|---|---|---|
| CLK | PIN_N2 | 기존 실습 확인 |
| RESETN | PIN_C5 | 기존 실습 확인 |
| SEG_COM[0] | PIN_T7 | 기존 실습 확인 |
| SEG_COM[1] | PIN_U1 | 기존 실습 확인 |
| SEG_COM[2] | PIN_U2 | 기존 실습 확인 |
| SEG_COM[3] | PIN_U3 | 기존 실습 확인 |
| SEG_COM[4] | PIN_R6 | 기존 실습 확인 |
| SEG_COM[5] | PIN_R7 | 기존 실습 확인 |
| SEG_COM[6] | PIN_T2 | 기존 실습 확인 |
| SEG_COM[7] | PIN_T3 | 기존 실습 확인 |
| SEG_DATA[0] | PIN_T4 | 기존 실습 확인 |
| SEG_DATA[1] | PIN_P7 | 기존 실습 확인 |
| SEG_DATA[2] | PIN_R2 | 기존 실습 확인 |
| SEG_DATA[3] | PIN_R3 | 기존 실습 확인 |
| SEG_DATA[4] | PIN_R4 | 기존 실습 확인 |
| SEG_DATA[5] | PIN_R5 | 기존 실습 확인 |
| SEG_DATA[6] | PIN_P5 | 기존 실습 확인 |
| SEG_DATA[7] | PIN_P6 | 기존 실습 확인 |

위 Pin 정보는 기존 HBE-Combo III 실습에서
사용한 설정을 참고한 것이다.

F.A.C.T. 통합 프로젝트 적용 전
두 보드의 FPGA Device 및 Pin 정보를 재확인한다.

### 24.3. 추가 확인 필요 Pin

| Port | FPGA Pin | Status |
|---|---|---|
| KEY_START | TBD | 확인 필요 |
| KEY_STOP | TBD | 확인 필요 |
| KEY_PRODUCT | TBD | 확인 필요 |
| KEY_ERROR | TBD | 확인 필요 |
| KEY_RESET | TBD | 확인 필요 |
| BUS_SW[7:0] | TBD | 확인 필요 |
| MOTOR_DATA[3:0] | TBD | 확인 필요 |
| PIEZO | TBD | 확인 필요 |
| LCD_E | TBD | 확인 필요 |
| LCD_RS | TBD | 확인 필요 |
| LCD_RW | TBD | 확인 필요 |
| LCD_DATA[7:0] | TBD | 확인 필요 |
| RXD | TBD | 확인 필요 |
| TXD | TBD | 확인 필요 |
| LED[7:0] | TBD | 선택 |

### 24.4. Pin Assignment 확인 항목

- [ ] FPGA Device 정확한 모델 확인
- [ ] FPGA Package 확인
- [ ] CLK Pin 확인
- [ ] RESETN Pin 확인
- [ ] 실제 Clock 주파수 확인
- [ ] Key Matrix 구조 확인
- [ ] BUS Switch Bit 순서 확인
- [ ] 7-Segment Pin 확인
- [ ] Step Motor Pin 확인
- [ ] PIEZO Pin 확인
- [ ] LCD 또는 VFD Pin 확인
- [ ] UART RX/TX Pin 확인
- [ ] LED Pin 확인
- [ ] I/O Standard 확인
- [ ] Active High/Low 확인
- [ ] Pin 중복 여부 확인
- [ ] 두 보드의 동일 사양 여부 확인

### 24.5. Timing Constraint

실제 Clock 주파수가 확정되면
FACT.sdc에 Clock Constraint를 작성한다.

기본 형식:

```tcl
create_clock -name SYS_CLK \
    -period <CONFIRMED_PERIOD_NS> \
    [get_ports {CLK}]
```

Clock Period는 다음 식을 이용한다.

```text
Clock Period(ns) = 1,000,000,000 / CLK_FREQ_HZ
```

CONFIRMED_PERIOD_NS는 실제 수치로 변경해야 한다.

비동기 입력과 RESET에 대한 Timing Constraint는
동기화 회로 구조를 확인한 후 적용한다.

</details>

---

<a name="if-22"></a>

## 25. 인터페이스 검증 및 승인

<details>
<summary><b>인터페이스 검증 기준 상세 보기</b></summary>

### 25.1. 개발자 A 확인 사항

- [ ] FACT_ALU Port 확인
- [ ] FACT_REG Port 확인
- [ ] FACT_FSM Port 확인
- [ ] FACT_CMD_CTRL Port 확인
- [ ] FACT_UART_RX Port 확인
- [ ] FACT_UART_TX Port 확인
- [ ] FACT_STATUS_TX Port 확인
- [ ] FACT_TOP Port 확인
- [ ] 데이터 Bit Width 확인
- [ ] 상태 전이 조건 확인
- [ ] 명령 우선순위 확인
- [ ] UART Handshake 확인
- [ ] Register 갱신 타이밍 확인
- [ ] 모듈 간 연결표 확인

### 25.2. 개발자 B 확인 사항

- [ ] FACT_INPUT_CTRL Port 확인
- [ ] FACT_TIMER Port 확인
- [ ] FACT_SEG_CTRL Port 확인
- [ ] FACT_STEP_MOTOR Port 확인
- [ ] FACT_PIEZO_CTRL Port 확인
- [ ] FACT_LCD_CTRL Port 확인
- [ ] FACT_LED_CTRL Port 확인
- [ ] 공통 Clock Enable 확인
- [ ] 버튼 Pulse 생성 기준 확인
- [ ] 모터 방향 기준 확인
- [ ] 모터 정지 출력 확인
- [ ] Segment 출력 극성 확인
- [ ] LCD Timing 확인
- [ ] 통합 Testbench 인터페이스 확인

### 25.3. 공통 확인 사항

- [ ] CLK 주파수 확정
- [ ] RESETN 동작 확정
- [ ] 논리적 RESET 동작 확정
- [ ] 상태값 정의 확정
- [ ] 목표 수량 초기값 확정
- [ ] 목표 수량 설정 방식 확정
- [ ] Pulse 신호 정의 확정
- [ ] Level 신호 정의 확정
- [ ] 데이터 Bit Width 확정
- [ ] 모터 방향 정의 확정
- [ ] UART Baud Rate 확정
- [ ] UART 응답 형식 확정
- [ ] LCD 표시 형식 확정
- [ ] PIEZO 알림음 확정
- [ ] FPGA Pin Assignment 확정

### 25.4. 인터페이스 검증표

| ID | Interface | Owner | Status |
|---|---|---|---|
| IF-001 | Common Clock | A/B | PENDING |
| IF-002 | RESET | A/B | PENDING |
| IF-003 | ALU | A | PENDING |
| IF-004 | REG | A | PENDING |
| IF-005 | FSM | A | PENDING |
| IF-006 | CMD_CTRL | A | PENDING |
| IF-007 | UART_RX | A | PENDING |
| IF-008 | UART_TX | A | PENDING |
| IF-009 | STATUS_TX | A | PENDING |
| IF-010 | INPUT_CTRL | B | PENDING |
| IF-011 | TIMER | B | PENDING |
| IF-012 | SEG_CTRL | B | PENDING |
| IF-013 | STEP_MOTOR | B | PENDING |
| IF-014 | PIEZO_CTRL | B | PENDING |
| IF-015 | LCD_CTRL | B | PENDING |
| IF-016 | LED_CTRL | B | OPTIONAL |
| IF-017 | FACT_TOP | A/B | PENDING |
| IF-018 | Pin Assignment | A/B | PENDING |

### 25.5. 최종 승인

| 항목 | Developer A | Developer B |
|---|---|---|
| 담당자 | TBD | TBD |
| Port 정의 검토 | PENDING | PENDING |
| Clock/RESET 검토 | PENDING | PENDING |
| 공통 인터페이스 검토 | PENDING | PENDING |
| 개발 착수 승인 | PENDING | PENDING |
| 승인일 | TBD | TBD |

</details>

---

## 26. 인터페이스 변경 관리

### 26.1. 변경 관리 원칙

1. 담당 RTL의 내부 구현은 개발자가 관리한다.
2. 공통 Port 이름을 임의로 변경하지 않는다.
3. 공통 데이터 폭을 임의로 변경하지 않는다.
4. 상태값을 임의로 변경하지 않는다.
5. 인터페이스 변경은 두 개발자가 협의한다.
6. FACT_09 문서를 먼저 수정한다.
7. 변경된 RTL 및 Testbench를 재검증한다.
8. GitHub에 변경 이력을 등록한다.

### 26.2. 변경 절차

```mermaid
flowchart TD
    A["Interface Change Request"]
    B["Developer A/B Review"]
    C{"Approved?"}
    D["Keep Current Interface"]
    E["Update FACT_09"]
    F["Update RTL"]
    G["Update Testbench"]
    H["Module Verification"]
    I["GitHub Commit"]
    J["Integration Verification"]

    A --> B --> C
    C -->|NO| D
    C -->|YES| E --> F --> G --> H --> I --> J
```

### 26.3. 변경 이력 관리표

| Change ID | Module | Signal | Before | After | Status |
|---|---|---|---|---|---|
| CHG-001 | | | | | |
| CHG-002 | | | | | |
| CHG-003 | | | | | |

---

## 27. 개발자별 RTL 개발 착수 기준

### 27.1. 개발자 A

| Priority | Module | Interface |
|---:|---|---|
| 1 | FACT_ALU | Section 7 |
| 2 | FACT_REG | Section 8 |
| 3 | FACT_FSM | Section 9 |
| 4 | FACT_UART_TX | Section 12 |
| 5 | FACT_UART_RX | Section 11 |
| 6 | FACT_CMD_CTRL | Section 10 |
| 7 | FACT_STATUS_TX | Section 13 |
| 8 | FACT_TOP | Section 21 |

### 27.2. 개발자 B

| Priority | Module | Interface |
|---:|---|---|
| 1 | FACT_INPUT_CTRL | Section 14 |
| 2 | FACT_TIMER | Section 15 |
| 3 | FACT_SEG_CTRL | Section 16 |
| 4 | FACT_STEP_MOTOR | Section 17 |
| 5 | FACT_PIEZO_CTRL | Section 18 |
| 6 | FACT_LCD_CTRL | Section 19 |
| 7 | FACT_LED_CTRL | Section 20 |
| 8 | TB_FACT_TOP | Section 21 |

FACT_INPUT_CTRL 및 FACT_TIMER는
서로의 Enable 및 Pulse 인터페이스를 먼저 확인한 후
병렬적으로 구현할 수 있다.

---

## 28. 미확정 사항 관리

| ID | Item | Owner | Status |
|---|---|---|---|
| TBD-001 | FPGA Device 모델 | A/B | PENDING |
| TBD-002 | 시스템 Clock 주파수 | A/B | PENDING |
| TBD-003 | Clock Select SW 설정 | A/B | PENDING |
| TBD-004 | Key Matrix 구조 | B | PENDING |
| TBD-005 | BUS Switch Active Level | B | PENDING |
| TBD-006 | Motor 정지 출력값 | B | PENDING |
| TBD-007 | 7-Segment 출력 극성 | B | PENDING |
| TBD-008 | LCD/VFD 장치 규격 | B | PENDING |
| TBD-009 | PIEZO 주파수 및 시간 | B | PENDING |
| TBD-010 | UART Baud Rate | A | PENDING |
| TBD-011 | UART 실제 Pin | A | PENDING |
| TBD-012 | 전체 Pin Assignment | A/B | PENDING |
| TBD-013 | I/O Standard | A/B | PENDING |
| TBD-014 | RESET 및 초기 설정 정책 | A/B | PENDING |
| TBD-015 | 인터페이스 최종 승인 | A/B | PENDING |

미확정 사항은 실제 보드 및 기존 실습 자료를
확인한 후 본 문서에 반영한다.

확정되지 않은 Pin 및 Clock 값을
임의로 적용하지 않는다.

---

## 29. 다음 개발 단계

```mermaid
flowchart TD
    A["FACT_07<br/>Development Environment"]
    B["FACT_08<br/>RTL Work Assignment"]
    C["FACT_09<br/>RTL Interface Definition"]
    D["FACT_10<br/>RTL Design Standard"]
    E["FACT_11<br/>RTL Verification Plan"]

    A --> B --> C --> D --> E

    E --> F["Developer A"]
    E --> G["Developer B"]

    F --> A1["FACT_ALU"]
    F --> A2["FACT_REG"]

    G --> B1["FACT_INPUT_CTRL"]
    G --> B2["FACT_TIMER"]

    A1 --> V1["Independent Verification"]
    A2 --> V1

    B1 --> V2["Independent Verification"]
    B2 --> V2

    V1 --> GIT["GitHub main"]
    V2 --> GIT

    GIT --> NEXT["Next RTL Modules"]
    NEXT --> TOP["FACT_TOP Integration"]
```

### 후속 문서

| No. | Document | Status |
|---|---|---|
| 10 | FACT_10_RTL_Design_Standard.md | 예정 |
| 11 | FACT_11_RTL_Verification_Plan.md | 예정 |

---

## 30. 관련 문서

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

---

## 31. 문서 변경 이력

| Version | Date | Description | Author |
|---|---|---|---|
| V1.0 | 2026.12.05 | RTL 인터페이스 정의서 최초 작성 | FACT Team |

---

**F.A.C.T. Development Team**

FPGA-based Automation Control Technology

F.A.C.T. V1.0
