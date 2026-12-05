# F.A.C.T. V1.0 RTL 업무 분장 정의서

> FPGA-based Automation Control Technology
>
> FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

---

## 1. 문서 정보

| 항목 | 내용 |
|---|---|
| 프로젝트명 | F.A.C.T. |
| 프로젝트 버전 | V1.0 |
| 문서명 | RTL Work Assignment |
| 파일명 | FACT_08_RTL_Work_Assignment.md |
| 문서 버전 | V1.0 |
| 개발 단계 | DAY 1 — STEP 7 |
| 작성일 | 2026.12.05 |
| 개발 인원 | 2명 |
| 개발 기간 | 10일 |
| FPGA 보드 | HBE-Combo III 2대 |
| RTL 개발 도구 | Quartus II 13.0.1 SP1 Web Edition |
| 시뮬레이션 도구 | ModelSim |
| 설계 언어 | Verilog HDL |
| 개발 방식 | 독립 개발 및 병렬 테스트 |
| 문서 관리 | GitHub Markdown |
| Git Branch | main |
| 문서 상태 | 세부 업무 분장 검토 예정 |

---

## 2. 문서 작성 목적

본 문서는 F.A.C.T. V1.0 프로젝트의 RTL 개발을
효율적으로 진행하기 위해 개발자 A와 개발자 B의
업무 범위, 담당 RTL 모듈, 개발 순서, 검증 방법,
소스 코드 관리 및 시스템 통합 기준을 정의한다.

두 개발자는 각각 HBE-Combo III FPGA 보드 1대를
사용하여 독립적으로 RTL 개발 및 테스트를 수행한다.

개별 검증이 완료된 RTL 소스 코드와 테스트 결과는
GitHub에 등록하여 공유하며, 최종적으로 각 모듈을
통합하여 F.A.C.T. V1.0 시스템을 완성한다.

### 2.1. 주요 목표

- 개발자별 업무 범위 명확화
- RTL 모듈별 담당자 지정
- 독립적인 Quartus 개발환경 운영
- FPGA 보드 2대 기반 병렬 개발
- 개발자 간 작업 의존성 최소화
- 기존 Verilog 소스 코드 재사용
- 모듈별 독립 Testbench 작성
- ModelSim 기능 검증
- 실제 FPGA 보드 검증
- GitHub 기반 소스 및 테스트 결과 공유
- 시스템 통합 오류 최소화
- 10일 이내 F.A.C.T. V1.0 완성

### 2.2. 개발 범위

F.A.C.T. V1.0은 다음 기능을 우선 구현한다.

- 생산 수량 관리
- 목표 생산 수량 설정
- 생산 수량 연산 및 비교
- 시스템 상태 제어
- Step Motor 제어
- 7-Segment 생산 수량 표시
- PIEZO 완료 및 오류 알림
- Character LCD 상태 표시
- RS-232 PC 통신
- 제품 감지 모의 입력
- 오류 발생 모의 입력

AI 기능 및 실제 외부 센서를 이용한 자동 제품 감지는
V1.0 완성 이후 확장 기능으로 검토한다.

---

## 3. 전체 RTL 업무 분장 구성도

### 3.1. Level 0 — 전체 업무 분장

```mermaid
flowchart TD
    REQ["F.A.C.T. V1.0 요구사항"]
    IF["공통 RTL 인터페이스"]

    REQ --> IF

    IF --> A["개발자 A<br/>System Core & Communication"]
    IF --> B["개발자 B<br/>Peripheral & I/O Control"]

    A --> A1["시스템 연산"]
    A --> A2["생산 정보 관리"]
    A --> A3["FSM 상태 제어"]
    A --> A4["명령 처리"]
    A --> A5["RS-232 통신"]

    B --> B1["입력장치 제어"]
    B --> B2["동작 주기 제어"]
    B --> B3["Step Motor 제어"]
    B --> B4["PIEZO 제어"]
    B --> B5["디스플레이 제어"]

    A1 --> VA["개발자 A 개별 검증"]
    A2 --> VA
    A3 --> VA
    A4 --> VA
    A5 --> VA

    B1 --> VB["개발자 B 개별 검증"]
    B2 --> VB
    B3 --> VB
    B4 --> VB
    B5 --> VB

    VA --> H1["HBE-Combo III 1호기"]
    VB --> H2["HBE-Combo III 2호기"]

    H1 --> G["GitHub 소스 및 결과 공유"]
    H2 --> G

    G --> TOP["FACT_TOP 시스템 통합"]
    TOP --> SIM["ModelSim 통합 검증"]
    SIM --> HW["FPGA 통합 검증"]
    HW --> END["F.A.C.T. V1.0 완성"]
```

### 3.2. Level 1 — 상세 업무 분장 바로가기

| No. | 업무 영역 | 상세 내용 |
|---:|---|---|
| 01 | 개발자 A 업무 분장 | [상세 보기](#work-01) |
| 02 | 개발자 B 업무 분장 | [상세 보기](#work-02) |
| 03 | 공통 RTL 인터페이스 | [상세 보기](#work-03) |
| 04 | 기존 RTL 재사용 | [상세 보기](#work-04) |
| 05 | Quartus 개발환경 | [상세 보기](#work-05) |
| 06 | Testbench 작성 | [상세 보기](#work-06) |
| 07 | FPGA 개별 테스트 | [상세 보기](#work-07) |
| 08 | 개발 완료 기준 | [상세 보기](#work-08) |
| 09 | GitHub 소스 관리 | [상세 보기](#work-09) |
| 10 | 개발 일정 | [상세 보기](#work-10) |
| 11 | 시스템 통합 | [상세 보기](#work-11) |
| 12 | 협업 및 변경 관리 | [상세 보기](#work-12) |
| 13 | 최종 업무 분장 확인 | [상세 보기](#work-13) |

---

<a name="work-01"></a>

## 4. 개발자 A — System Core & Communication

<details>
<summary><b>개발자 A 담당 업무 상세 보기</b></summary>

### 4.1. 담당 영역

개발자 A는 F.A.C.T. 시스템의 핵심 연산,
생산 정보 저장, 시스템 상태 제어,
명령 처리 및 RS-232 통신 기능을 담당한다.

| 항목 | 내용 |
|---|---|
| Developer | A |
| 담당 영역 | System Core & Communication |
| FPGA Board | HBE-Combo III 1호기 |
| Quartus Project | FACT_CORE_TEST |
| Test TOP | FACT_CORE_TEST_TOP |
| RTL Directory | rtl/core |
| Communication Directory | rtl/communication |
| Test Result Directory | test_results/developer_A |

### 4.2. 담당 RTL 모듈

| ID | RTL File | 주요 기능 | 우선순위 |
|---|---|---|---|
| A-01 | FACT_ALU.v | 수량 연산 및 비교 | 필수 |
| A-02 | FACT_REG.v | 생산 정보 및 설정값 저장 | 필수 |
| A-03 | FACT_FSM.v | 시스템 상태 제어 | 필수 |
| A-04 | FACT_CMD_CTRL.v | 입력 및 PC 명령 처리 | 필수 |
| A-05 | FACT_UART_RX.v | UART 데이터 수신 | 필수 |
| A-06 | FACT_UART_TX.v | UART 데이터 송신 | 필수 |
| A-07 | FACT_STATUS_TX.v | 시스템 상태 응답 | 필수 |
| A-08 | FACT_TOP.v | 전체 RTL 통합 | 필수 |

### 4.3. 개발자 A 내부 RTL 구성도

```mermaid
flowchart TD
    INPUT["개발자 B 입력 제어부"]
    PC["PC Terminal"]

    PC --> RX["FACT_UART_RX"]
    RX --> CMD["FACT_CMD_CTRL"]
    INPUT --> CMD

    CMD --> REG["FACT_REG"]
    CMD --> FSM["FACT_FSM"]

    REG --> ALU["FACT_ALU"]
    ALU -->|다음 수량| REG
    ALU -->|목표 도달 여부| FSM

    FSM -->|계수 허용| REG

    REG --> DISP["수량 표시 정보"]
    FSM --> MOTOR["모터 운전 제어"]
    FSM --> EVENT["완료 및 오류 이벤트"]

    REG --> STATUS["FACT_STATUS_TX"]
    FSM --> STATUS
    CMD -->|상태 조회| STATUS

    STATUS --> TX["FACT_UART_TX"]
    TX --> PC
```

---

### 4.4. A-01 — FACT_ALU

| 항목 | 내용 |
|---|---|
| File | FACT_ALU.v |
| Module | FACT_ALU |
| Owner | Developer A |
| 기존 참고 소스 | CH2_ALU.v |
| 설계 방식 | 조합논리 |
| 기본 데이터 폭 | 4-bit |

#### 주요 기능

- 현재 생산 수량 증가
- 현재 생산 수량과 목표 수량 비교
- 목표 수량 도달 여부 판단
- 최대 수량 초과 여부 검토
- 4-bit Overflow 처리

#### 테스트 항목

- [ ] ALU-001 기본 수량 증가
- [ ] ALU-002 현재 수량보다 목표 수량이 큰 경우
- [ ] ALU-003 현재 수량과 목표 수량이 같은 경우
- [ ] ALU-004 현재 수량보다 목표 수량이 작은 경우
- [ ] ALU-005 최대값 15 처리
- [ ] ALU-006 Overflow 처리
- [ ] ALU-007 전체 입력 조합 검증

#### 산출물

```text
rtl/core/FACT_ALU.v
simulation/core/TB_FACT_ALU.v
test_results/developer_A/FACT_ALU_Test_Result.md
```

---

### 4.5. A-02 — FACT_REG

| 항목 | 내용 |
|---|---|
| File | FACT_REG.v |
| Module | FACT_REG |
| Owner | Developer A |
| 설계 방식 | 순차논리 |

#### 주요 기능

- 현재 생산 수량 저장
- 목표 생산 수량 저장
- 모터 회전 방향 저장
- 생산 수량 증가 제어
- RESET 처리
- 생산 정보 유지

#### 기본 데이터 정의

| Data | Width | Range |
|---|---:|---|
| Current Count | 4-bit | 0~15 |
| Target Count | 4-bit | 1~15 |
| Motor Direction | 1-bit | 0~1 |

#### 테스트 항목

- [ ] REG-001 RESET 초기값
- [ ] REG-002 목표 수량 저장
- [ ] REG-003 현재 수량 증가
- [ ] REG-004 계수 금지 시 수량 유지
- [ ] REG-005 방향 설정 저장
- [ ] REG-006 STOP 상태 수량 유지
- [ ] REG-007 RESET 후 수량 초기화
- [ ] REG-008 최대 수량 초과 방지

#### 산출물

```text
rtl/core/FACT_REG.v
simulation/core/TB_FACT_REG.v
test_results/developer_A/FACT_REG_Test_Result.md
```

---

### 4.6. A-03 — FACT_FSM

| 항목 | 내용 |
|---|---|
| File | FACT_FSM.v |
| Module | FACT_FSM |
| Owner | Developer A |
| 설계 방식 | Finite State Machine |

#### 주요 기능

- 시스템 운전 상태 관리
- START 명령 처리
- STOP 명령 처리
- 생산 완료 처리
- 오류 발생 처리
- RESET 처리
- 모터 운전 허용 제어
- 생산 수량 증가 허용 제어

#### FSM 상태 정의 초안

| State | Binary | Description |
|---|---|---|
| IDLE | 3'b000 | 작업 대기 |
| RUN | 3'b001 | 생산 진행 |
| STOP | 3'b010 | 일시 정지 |
| DONE | 3'b011 | 생산 완료 |
| ERROR | 3'b100 | 오류 발생 |

#### 상태 전이 구성도

```mermaid
stateDiagram-v2
    [*] --> IDLE

    IDLE --> RUN: START / Valid Target
    RUN --> STOP: STOP
    STOP --> RUN: START
    RUN --> DONE: Target Reached

    IDLE --> ERROR: Error Event
    RUN --> ERROR: Error Event
    STOP --> ERROR: Error Event
    DONE --> ERROR: Error Event

    RUN --> IDLE: RESET
    STOP --> IDLE: RESET
    DONE --> IDLE: RESET
    ERROR --> IDLE: RESET
```

#### 테스트 항목

- [ ] FSM-001 RESET 후 IDLE
- [ ] FSM-002 START 후 RUN
- [ ] FSM-003 STOP 후 STOP
- [ ] FSM-004 재시작 후 RUN
- [ ] FSM-005 목표 수량 도달 후 DONE
- [ ] FSM-006 오류 발생 후 ERROR
- [ ] FSM-007 ERROR 상태에서 START 차단
- [ ] FSM-008 DONE 상태에서 추가 계수 차단
- [ ] FSM-009 STOP 상태에서 계수 차단
- [ ] FSM-010 RESET 후 IDLE 복귀
- [ ] FSM-011 동시 명령 우선순위 검증
- [ ] FSM-012 목표 수량 0일 때 운전 차단
- [ ] FSM-013 목표 도달 시 모터 정지

상태 전이 및 동시 명령 우선순위는
FACT_09에서 최종 확정한다.

#### 산출물

```text
rtl/core/FACT_FSM.v
simulation/core/TB_FACT_FSM.v
test_results/developer_A/FACT_FSM_Test_Result.md
```

---

### 4.7. A-04 — FACT_CMD_CTRL

| 항목 | 내용 |
|---|---|
| File | FACT_CMD_CTRL.v |
| Module | FACT_CMD_CTRL |
| Owner | Developer A |

#### 주요 기능

- 보드 버튼 명령 처리
- UART 수신 명령 해석
- START 명령 생성
- STOP 명령 생성
- RESET 명령 생성
- 제품 감지 모의 입력 처리
- 회전 방향 설정
- 상태 조회 요청
- 동시 명령 우선순위 처리

#### PC 명령어 초안

| Command | ASCII HEX | Description |
|---|---|---|
| S | 53 | START |
| P | 50 | STOP |
| R | 52 | RESET |
| C | 43 | 제품 감지 모의 입력 |
| F | 46 | 정회전 설정 |
| B | 42 | 역회전 설정 |
| Q | 51 | 상태 조회 |

#### 테스트 항목

- [ ] CMD-001 START 명령
- [ ] CMD-002 STOP 명령
- [ ] CMD-003 RESET 명령
- [ ] CMD-004 제품 감지 명령
- [ ] CMD-005 정회전 명령
- [ ] CMD-006 역회전 명령
- [ ] CMD-007 상태 조회 명령
- [ ] CMD-008 미정의 명령 무시
- [ ] CMD-009 버튼 및 UART 동시 입력
- [ ] CMD-010 명령 우선순위 확인

#### 산출물

```text
rtl/core/FACT_CMD_CTRL.v
simulation/core/TB_FACT_CMD_CTRL.v
test_results/developer_A/FACT_CMD_CTRL_Test_Result.md
```

---

### 4.8. A-05 — FACT_UART_RX

| 항목 | 내용 |
|---|---|
| File | FACT_UART_RX.v |
| Module | FACT_UART_RX |
| Owner | Developer A |
| 참고 소스 | 기존 CH3_RS232 수신 모듈 |

#### 주요 기능

- UART Start Bit 검출
- Serial Data 수신
- 8-bit Parallel Data 변환
- Stop Bit 확인
- 수신 완료 Pulse 생성
- 잘못된 프레임 처리
- 비동기 RX 입력 동기화

#### 테스트 항목

- [ ] RX-001 Idle 상태 확인
- [ ] RX-002 Start Bit 검출
- [ ] RX-003 8-bit Data 수신
- [ ] RX-004 Stop Bit 검출
- [ ] RX-005 수신 완료 Pulse
- [ ] RX-006 연속 데이터 수신
- [ ] RX-007 잘못된 Start Bit 처리
- [ ] RX-008 Framing Error 처리
- [ ] RX-009 RESET 처리
- [ ] RX-010 실제 PC 데이터 수신

#### 산출물

```text
rtl/communication/FACT_UART_RX.v
simulation/communication/TB_FACT_UART_RX.v
test_results/developer_A/FACT_UART_RX_Test_Result.md
```

---

### 4.9. A-06 — FACT_UART_TX

| 항목 | 내용 |
|---|---|
| File | FACT_UART_TX.v |
| Module | FACT_UART_TX |
| Owner | Developer A |
| 참고 소스 | 기존 CH3_RS232 송신 모듈 |

#### 주요 기능

- 8-bit Parallel Data 입력
- Start Bit 생성
- Serial Data 송신
- Stop Bit 생성
- 송신 Busy 상태 관리
- 송신 완료 Pulse 생성

#### 테스트 항목

- [ ] TX-001 Idle 상태 확인
- [ ] TX-002 Start Bit 생성
- [ ] TX-003 8-bit Data 송신
- [ ] TX-004 Stop Bit 생성
- [ ] TX-005 Busy 신호 확인
- [ ] TX-006 송신 완료 Pulse
- [ ] TX-007 연속 데이터 송신
- [ ] TX-008 Busy 중 송신 요청 처리
- [ ] TX-009 RESET 처리
- [ ] TX-010 실제 PC 데이터 수신 확인

#### 산출물

```text
rtl/communication/FACT_UART_TX.v
simulation/communication/TB_FACT_UART_TX.v
test_results/developer_A/FACT_UART_TX_Test_Result.md
```

---

### 4.10. A-07 — FACT_STATUS_TX

| 항목 | 내용 |
|---|---|
| File | FACT_STATUS_TX.v |
| Module | FACT_STATUS_TX |
| Owner | Developer A |

#### 주요 기능

- 현재 생산 수량 응답
- 목표 생산 수량 응답
- 시스템 상태 응답
- 모터 방향 정보 응답
- UART TX 송신 순서 제어
- UART Busy 상태 확인

#### 응답 데이터 예시

```text
STATE=RUN,CNT=03,TGT=10,DIR=F
```

위 응답 형식은 설계 초안이며,
FACT_09에서 최종 확정한다.

#### 테스트 항목

- [ ] STX-001 IDLE 상태 응답
- [ ] STX-002 RUN 상태 응답
- [ ] STX-003 STOP 상태 응답
- [ ] STX-004 DONE 상태 응답
- [ ] STX-005 ERROR 상태 응답
- [ ] STX-006 현재 수량 응답
- [ ] STX-007 목표 수량 응답
- [ ] STX-008 UART Busy 처리
- [ ] STX-009 응답 데이터 누락 여부 확인

#### 산출물

```text
rtl/communication/FACT_STATUS_TX.v
simulation/communication/TB_FACT_STATUS_TX.v
test_results/developer_A/FACT_STATUS_TX_Test_Result.md
```

---

### 4.11. A-08 — FACT_TOP

| 항목 | 내용 |
|---|---|
| File | FACT_TOP.v |
| Module | FACT_TOP |
| Owner | Developer A |
| Reviewer | Developer B |
| 개발 시점 | 개별 RTL 검증 이후 |

#### 주요 기능

- 전체 RTL 모듈 연결
- 공통 Clock 및 RESET 연결
- 입력 제어부 연결
- 시스템 핵심 제어부 연결
- 주변장치 제어부 연결
- UART 통신부 연결
- FPGA 외부 입출력 연결

#### 산출물

```text
rtl/top/FACT_TOP.v
quartus/integration/FACT.qpf
quartus/integration/FACT.qsf
quartus/integration/FACT.sdc
```

</details>

---

<a name="work-02"></a>

## 5. 개발자 B — Peripheral & I/O Control

<details>
<summary><b>개발자 B 담당 업무 상세 보기</b></summary>

### 5.1. 담당 영역

개발자 B는 HBE-Combo III 보드의 입력장치,
출력장치, 구동장치 및 디스플레이 제어를 담당한다.

| 항목 | 내용 |
|---|---|
| Developer | B |
| 담당 영역 | Peripheral & I/O Control |
| FPGA Board | HBE-Combo III 2호기 |
| Quartus Project | FACT_PERIPHERAL_TEST |
| Test TOP | FACT_PERIPHERAL_TEST_TOP |
| RTL Directory | rtl/peripheral |
| Test Result Directory | test_results/developer_B |

### 5.2. 담당 RTL 모듈

| ID | RTL File | 주요 기능 | 우선순위 |
|---|---|---|---|
| B-01 | FACT_INPUT_CTRL.v | 버튼 및 스위치 입력 처리 | 필수 |
| B-02 | FACT_TIMER.v | 장치별 동작 주기 제어 | 필수 |
| B-03 | FACT_SEG_CTRL.v | 7-Segment 표시 | 필수 |
| B-04 | FACT_STEP_MOTOR.v | Step Motor 제어 | 필수 |
| B-05 | FACT_PIEZO_CTRL.v | 완료음 및 오류 경보음 | 필수 |
| B-06 | FACT_LCD_CTRL.v | Character LCD 표시 | 필수 |
| B-07 | FACT_LED_CTRL.v | LED 상태 표시 | 선택 |
| B-08 | TB_FACT_TOP.v | 전체 시스템 통합 검증 | 필수 |

### 5.3. 개발자 B 내부 RTL 구성도

```mermaid
flowchart TD
    BTN["Push Button"]
    SW["BUS Switch"]
    CLK["System Clock"]

    BTN --> INPUT["FACT_INPUT_CTRL"]
    SW --> INPUT

    INPUT --> CORE["개발자 A 시스템 제어부"]

    CLK --> TIMER["FACT_TIMER"]

    CORE --> SEG["FACT_SEG_CTRL"]
    CORE --> MOTOR["FACT_STEP_MOTOR"]
    CORE --> PIEZO["FACT_PIEZO_CTRL"]
    CORE --> LCD["FACT_LCD_CTRL"]
    CORE --> LED["FACT_LED_CTRL"]

    TIMER --> SEG
    TIMER --> MOTOR
    TIMER --> PIEZO
    TIMER --> LCD

    SEG --> O1["7-Segment"]
    MOTOR --> O2["Step Motor"]
    PIEZO --> O3["PIEZO"]
    LCD --> O4["Character LCD"]
    LED --> O5["LED"]
```

---

### 5.4. B-01 — FACT_INPUT_CTRL

| 항목 | 내용 |
|---|---|
| File | FACT_INPUT_CTRL.v |
| Module | FACT_INPUT_CTRL |
| Owner | Developer B |

#### 주요 기능

- Push Button 입력 처리
- BUS Switch 입력 처리
- 입력 신호 동기화
- 버튼 디바운싱
- 버튼 에지 검출
- 1 Clock Pulse 생성
- 목표 생산 수량 입력
- 모터 방향 입력

#### 버튼 기능 배정 초안

| Button | Function |
|---|---|
| Button 1 | START |
| Button 2 | STOP |
| Button 3 | 제품 감지 모의 입력 |
| Button 4 | 오류 발생 모의 입력 |
| Button D | 논리적 RESET |

#### BUS Switch 기능 배정 초안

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

실제 버튼 및 스위치 배정은
보드의 입력 구조를 확인한 후 확정한다.

#### 테스트 항목

- [ ] INPUT-001 버튼별 입력 검출
- [ ] INPUT-002 START Pulse 생성
- [ ] INPUT-003 STOP Pulse 생성
- [ ] INPUT-004 RESET Pulse 생성
- [ ] INPUT-005 제품 감지 Pulse 생성
- [ ] INPUT-006 오류 이벤트 생성
- [ ] INPUT-007 버튼 장시간 입력 처리
- [ ] INPUT-008 버튼 채터링 처리
- [ ] INPUT-009 목표 수량 0~15 입력
- [ ] INPUT-010 모터 방향 입력
- [ ] INPUT-011 동시 버튼 입력 처리

#### 산출물

```text
rtl/peripheral/FACT_INPUT_CTRL.v
simulation/peripheral/TB_FACT_INPUT_CTRL.v
test_results/developer_B/FACT_INPUT_CTRL_Test_Result.md
```

---

### 5.5. B-02 — FACT_TIMER

| 항목 | 내용 |
|---|---|
| File | FACT_TIMER.v |
| Module | FACT_TIMER |
| Owner | Developer B |
| 참고 소스 | CH3_TIME.v |

#### 주요 기능

- 시스템 Clock 기반 시간 제어
- 7-Segment Scan Enable 생성
- Step Motor Step Enable 생성
- PIEZO 시간 제어 Enable 생성
- LCD 동작 주기 Enable 생성
- 버튼 디바운싱 시간 기준 제공

#### 설계 원칙

별도의 내부 Clock을 여러 개 생성하기보다는
공통 시스템 Clock과 Clock Enable을 사용한다.

UART Baud Rate 제어는 UART 모듈 내부에서
공통 시스템 Clock을 기준으로 구현한다.

#### 테스트 항목

- [ ] TIMER-001 RESET 초기화
- [ ] TIMER-002 Counter 동작
- [ ] TIMER-003 주기별 Enable 생성
- [ ] TIMER-004 Enable Pulse 폭 확인
- [ ] TIMER-005 주기 오차 확인
- [ ] TIMER-006 장시간 동작 확인

#### 산출물

```text
rtl/peripheral/FACT_TIMER.v
simulation/peripheral/TB_FACT_TIMER.v
test_results/developer_B/FACT_TIMER_Test_Result.md
```

---

### 5.6. B-03 — FACT_SEG_CTRL

| 항목 | 내용 |
|---|---|
| File | FACT_SEG_CTRL.v |
| Module | FACT_SEG_CTRL |
| Owner | Developer B |
| 참고 소스 | CH3_SEG_DISP.v |

#### 주요 기능

- 현재 생산 수량 표시
- 목표 생산 수량 표시
- Binary to Decimal 변환
- 7-Segment Decoder
- 8자리 Multiplexing
- 자리 선택 및 Scan 제어

#### 표시 구성

```text
+-------------------+-------------------+
|   Current Count   |   Target Count    |
+-------------------+-------------------+
|  0   0   0   3    |  0   0   1   0    |
+-------------------+-------------------+
```

현재 수량 3개, 목표 수량 10개의 표시 예시이다.

| Digit | Function |
|---|---|
| SEG 1~4 | 현재 생산 수량 |
| SEG 5~8 | 목표 생산 수량 |

실제 좌우 자리 순서와 선행 0 표시 방식은
보드 테스트 후 확정한다.

#### 테스트 항목

- [ ] SEG-001 숫자 0 표시
- [ ] SEG-002 숫자 1~9 표시
- [ ] SEG-003 숫자 10~15 표시
- [ ] SEG-004 현재 수량 표시
- [ ] SEG-005 목표 수량 표시
- [ ] SEG-006 전체 8자리 Scan
- [ ] SEG-007 RESET 초기 표시
- [ ] SEG-008 깜빡임 여부 확인
- [ ] SEG-009 실제 자리 순서 확인

#### 산출물

```text
rtl/peripheral/FACT_SEG_CTRL.v
simulation/peripheral/TB_FACT_SEG_CTRL.v
test_results/developer_B/FACT_SEG_CTRL_Test_Result.md
```

---

### 5.7. B-04 — FACT_STEP_MOTOR

| 항목 | 내용 |
|---|---|
| File | FACT_STEP_MOTOR.v |
| Module | FACT_STEP_MOTOR |
| Owner | Developer B |
| 참고 소스 | CH3_STEP.v |

#### 주요 기능

- Step Motor 정회전
- Step Motor 역회전
- Step Motor 정지
- Step Sequence 제어
- Motor Enable 처리
- Motor Direction 처리
- RESET 시 정지

#### 동작 기준 초안

| Motor Enable | Motor Direction | Function |
|---|---|---|
| 0 | X | STOP |
| 1 | 0 | CW |
| 1 | 1 | CCW |

회전 방향의 실제 논리값과 정지 시 코일 출력은
보드 구동 회로를 확인한 후 확정한다.

#### 테스트 항목

- [ ] MOT-001 RESET 초기 정지
- [ ] MOT-002 정회전
- [ ] MOT-003 역회전
- [ ] MOT-004 운전 중 정지
- [ ] MOT-005 정지 후 재운전
- [ ] MOT-006 Step Sequence 확인
- [ ] MOT-007 Step 주기 확인
- [ ] MOT-008 회전 방향 변경
- [ ] MOT-009 RESET 시 정지
- [ ] MOT-010 비정상 진동 및 소음 확인
- [ ] MOT-011 안전한 정지 출력 확인

#### 산출물

```text
rtl/peripheral/FACT_STEP_MOTOR.v
simulation/peripheral/TB_FACT_STEP_MOTOR.v
test_results/developer_B/FACT_STEP_MOTOR_Test_Result.md
```

---

### 5.8. B-05 — FACT_PIEZO_CTRL

| 항목 | 내용 |
|---|---|
| File | FACT_PIEZO_CTRL.v |
| Module | FACT_PIEZO_CTRL |
| Owner | Developer B |
| 참고 소스 | 기존 PIEZO 실습 소스 |

#### 주요 기능

- 생산 완료음 출력
- 오류 경보음 출력
- 주파수 제어
- 알림음 지속 시간 제어
- 알림음 자동 종료
- RESET 시 출력 정지

#### 동작 기준 초안

| Event | Function |
|---|---|
| done_pulse | 생산 완료음 |
| error_pulse | 오류 경보음 |
| RESETN = 0 | 출력 정지 |

#### 테스트 항목

- [ ] PIEZO-001 RESET 초기 무음
- [ ] PIEZO-002 완료 이벤트 입력
- [ ] PIEZO-003 완료음 출력
- [ ] PIEZO-004 오류 이벤트 입력
- [ ] PIEZO-005 오류 경보음 출력
- [ ] PIEZO-006 완료음과 오류음 구분
- [ ] PIEZO-007 출력 지속 시간 확인
- [ ] PIEZO-008 자동 종료
- [ ] PIEZO-009 RESET 시 출력 정지
- [ ] PIEZO-010 동시 이벤트 우선순위 확인

#### 산출물

```text
rtl/peripheral/FACT_PIEZO_CTRL.v
simulation/peripheral/TB_FACT_PIEZO_CTRL.v
test_results/developer_B/FACT_PIEZO_CTRL_Test_Result.md
```

---

### 5.9. B-06 — FACT_LCD_CTRL

| 항목 | 내용 |
|---|---|
| File | FACT_LCD_CTRL.v |
| Module | FACT_LCD_CTRL |
| Owner | Developer B |
| 참고 소스 | 기존 Character LCD 실습 소스 |

#### 주요 기능

- LCD 초기화
- 시스템 상태 문자 표시
- 현재 생산 수량 표시
- 목표 생산 수량 표시
- 생산 완료 상태 표시
- 오류 상태 표시
- 화면 갱신 제어

#### 표시 화면 예시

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

위 화면은 16문자 2행을 가정한 표시 예시이다.

실제 LCD 규격과 주소 구조를 확인한 후
최종 표시 형식을 확정한다.

#### 테스트 항목

- [ ] LCD-001 초기화
- [ ] LCD-002 문자 출력
- [ ] LCD-003 IDLE 상태 표시
- [ ] LCD-004 RUN 상태 표시
- [ ] LCD-005 STOP 상태 표시
- [ ] LCD-006 DONE 상태 표시
- [ ] LCD-007 ERROR 상태 표시
- [ ] LCD-008 현재 수량 갱신
- [ ] LCD-009 목표 수량 갱신
- [ ] LCD-010 RESET 후 초기 화면
- [ ] LCD-011 화면 갱신 중 문자 깨짐 확인

#### 산출물

```text
rtl/peripheral/FACT_LCD_CTRL.v
simulation/peripheral/TB_FACT_LCD_CTRL.v
test_results/developer_B/FACT_LCD_CTRL_Test_Result.md
```

---

### 5.10. B-07 — FACT_LED_CTRL

| 항목 | 내용 |
|---|---|
| File | FACT_LED_CTRL.v |
| Module | FACT_LED_CTRL |
| Owner | Developer B |
| Priority | 선택 기능 |

#### 주요 기능

- 시스템 대기 상태 표시
- 운전 상태 표시
- 정지 상태 표시
- 생산 완료 상태 표시
- 오류 상태 표시

#### 테스트 항목

- [ ] LED-001 IDLE 상태
- [ ] LED-002 RUN 상태
- [ ] LED-003 STOP 상태
- [ ] LED-004 DONE 상태
- [ ] LED-005 ERROR 상태
- [ ] LED-006 RESET 상태

#### 산출물

```text
rtl/peripheral/FACT_LED_CTRL.v
simulation/peripheral/TB_FACT_LED_CTRL.v
test_results/developer_B/FACT_LED_CTRL_Test_Result.md
```

필수 기능 개발이 완료된 이후
일정에 여유가 있는 경우 구현한다.

---

### 5.11. B-08 — TB_FACT_TOP

| 항목 | 내용 |
|---|---|
| File | TB_FACT_TOP.v |
| Module | TB_FACT_TOP |
| Owner | Developer B |
| Reviewer | Developer A |

#### 주요 기능

- 전체 시스템 초기화 검증
- 정상 생산 시나리오 검증
- 목표 수량 도달 검증
- START 및 STOP 검증
- 재시작 검증
- 오류 처리 검증
- UART 명령 처리 검증
- 주변장치 제어 신호 검증
- 전체 시스템 RESET 검증

#### 산출물

```text
simulation/integration/TB_FACT_TOP.v
test_results/integration/FACT_TOP_Test_Result.md
```

</details>

---

<a name="work-03"></a>

## 6. 개발자 간 공통 RTL 인터페이스

<details>
<summary><b>개발자 A와 B 사이의 인터페이스 상세 보기</b></summary>

### 6.1. 전체 인터페이스 구성도

```mermaid
flowchart LR
    B["개발자 B<br/>Peripheral & I/O"]
    A["개발자 A<br/>System Core"]

    B -->|start_pulse| A
    B -->|stop_pulse| A
    B -->|reset_pulse| A
    B -->|product_pulse| A
    B -->|error_event| A
    B -->|target_value| A
    B -->|motor_dir_req| A

    A -->|current_count| B
    A -->|target_count| B
    A -->|motor_enable| B
    A -->|motor_dir| B
    A -->|done_pulse| B
    A -->|error_pulse| B
    A -->|system_state| B
```

### 6.2. 개발자 B에서 A로 전달

| Signal | Width | Type | Description |
|---|---:|---|---|
| start_pulse | 1 | Pulse | START 요청 |
| stop_pulse | 1 | Pulse | STOP 요청 |
| reset_pulse | 1 | Pulse | 논리적 RESET |
| product_pulse | 1 | Pulse | 제품 감지 이벤트 |
| error_event | 1 | Pulse | 오류 이벤트 |
| target_value | 4 | Level | 목표 수량 설정 |
| motor_dir_req | 1 | Level | 회전 방향 설정 |

### 6.3. 개발자 A에서 B로 전달

| Signal | Width | Type | Description |
|---|---:|---|---|
| current_count | 4 | Level | 현재 생산 수량 |
| target_count | 4 | Level | 저장된 목표 수량 |
| motor_enable | 1 | Level | 모터 운전 허용 |
| motor_dir | 1 | Level | 모터 회전 방향 |
| done_pulse | 1 | Pulse | 생산 완료 이벤트 |
| error_pulse | 1 | Pulse | 오류 경보 이벤트 |
| system_state | 3 | Level | 시스템 상태 |

### 6.4. 공통 신호

| Signal | Width | Description |
|---|---:|---|
| CLK | 1 | 공통 시스템 Clock |
| RESETN | 1 | Active Low 하드웨어 RESET |

### 6.5. 공통 인터페이스 준수 사항

1. 신호 이름을 임의로 변경하지 않는다.
2. 신호 Bit Width를 임의로 변경하지 않는다.
3. Pulse 신호는 시스템 Clock 기준 1주기로 정의한다.
4. Level 신호는 해당 상태를 유지한다.
5. Clock 및 RESET 기준을 동일하게 적용한다.
6. 변경이 필요한 경우 상대 개발자와 협의한다.
7. 변경 내용을 GitHub 문서에 먼저 반영한다.
8. 관련 RTL과 Testbench를 재검증한다.

### 6.6. 인터페이스 확정 체크리스트

- [ ] 공통 Clock 주파수 확정
- [ ] RESET 구현 방식 확정
- [ ] 입력 신호 이름 확정
- [ ] 출력 신호 이름 확정
- [ ] Bit Width 확정
- [ ] FSM 상태값 확정
- [ ] Pulse 및 Level 기준 확정
- [ ] 명령 우선순위 확정
- [ ] 모터 방향 논리값 확정
- [ ] UART 송수신 인터페이스 확정

본 인터페이스는 업무 분장을 위한 초안이다.

세부 모듈 Port, 신호 타이밍 및 동작 조건은
FACT_09_RTL_Interface_Definition.md에서 확정한다.

</details>

---

<a name="work-04"></a>

## 7. 기존 Verilog RTL 재사용 계획

<details>
<summary><b>기존 RTL 소스 재사용 상세 보기</b></summary>

### 7.1. 개발자 A

| 기존 소스 | 적용 RTL | 활용 내용 |
|---|---|---|
| CH2_ALU.v | FACT_ALU.v | 연산 및 비교 |
| 기존 CH3_RS232 RX | FACT_UART_RX.v | UART 수신 |
| 기존 CH3_RS232 TX | FACT_UART_TX.v | UART 송신 |
| 기존 상태 제어 소스 | FACT_FSM.v | 상태 전이 참고 |

### 7.2. 개발자 B

| 기존 소스 | 적용 RTL | 활용 내용 |
|---|---|---|
| 기존 버튼 입력 소스 | FACT_INPUT_CTRL.v | 입력 처리 |
| CH3_TIME.v | FACT_TIMER.v | Counter 및 시간 제어 |
| CH3_SEG_DISP.v | FACT_SEG_CTRL.v | 7-Segment 표시 |
| CH3_STEP.v | FACT_STEP_MOTOR.v | Step Sequence |
| 기존 PIEZO 소스 | FACT_PIEZO_CTRL.v | 주파수 생성 |
| 기존 LCD 소스 | FACT_LCD_CTRL.v | 초기화 및 문자 출력 |
| 기존 LED 소스 | FACT_LED_CTRL.v | LED 표시 |

### 7.3. 재사용 원칙

- 기존 실습 RTL 원본을 보존한다.
- F.A.C.T. 전용 RTL 파일을 별도로 작성한다.
- 공통 인터페이스에 맞게 수정한다.
- 불필요한 실습 기능은 제거한다.
- Clock 및 RESET 조건을 확인한다.
- 기존 테스트 결과를 참고하되 다시 검증한다.
- 소스 코드 사용 및 공개 권한을 확인한다.
- 공개 권한이 없는 소스는 GitHub에 등록하지 않는다.

### 7.4. 재사용 점검표

| Module | Owner | Source 확보 | 분석 | 적용 | 재검증 |
|---|---|---|---|---|---|
| ALU | A | PENDING | PENDING | PENDING | PENDING |
| UART RX | A | PENDING | PENDING | PENDING | PENDING |
| UART TX | A | PENDING | PENDING | PENDING | PENDING |
| INPUT | B | PENDING | PENDING | PENDING | PENDING |
| TIMER | B | PENDING | PENDING | PENDING | PENDING |
| 7-Segment | B | PENDING | PENDING | PENDING | PENDING |
| Step Motor | B | PENDING | PENDING | PENDING | PENDING |
| PIEZO | B | PENDING | PENDING | PENDING | PENDING |
| LCD | B | PENDING | PENDING | PENDING | PENDING |

</details>

---

<a name="work-05"></a>

## 8. 개발자별 Quartus 프로젝트 구성

<details>
<summary><b>독립 Quartus 개발환경 상세 보기</b></summary>

### 8.1. 프로젝트 운영 기준

| 항목 | 개발자 A | 개발자 B |
|---|---|---|
| Project Name | FACT_CORE_TEST | FACT_PERIPHERAL_TEST |
| Test TOP | FACT_CORE_TEST_TOP | FACT_PERIPHERAL_TEST_TOP |
| FPGA Board | HBE-Combo III 1호기 | HBE-Combo III 2호기 |
| RTL Development | 독립 | 독립 |
| Compilation | 독립 | 독립 |
| ModelSim | 독립 | 독립 |
| FPGA Download | 독립 | 독립 |
| Hardware Test | 독립 | 독립 |

### 8.2. 개발자 A 로컬 프로젝트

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

### 8.3. 개발자 B 로컬 프로젝트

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

### 8.4. 최종 통합 프로젝트

```text
FACT/
├── FACT.qpf
├── FACT.qsf
├── FACT.sdc
└── FACT_TOP.v
```

최종 통합 프로젝트는 GitHub의 RTL 디렉터리에 있는
검증된 모듈을 참조하도록 구성한다.

### 8.5. 프로젝트 운영 원칙

1. 각 개발자는 독립 Quartus 프로젝트를 사용한다.
2. 테스트용 TOP과 통합 TOP을 구분한다.
3. 상대 개발자의 미완성 RTL을 기다리지 않는다.
4. 필요한 입력 신호는 Testbench 또는 테스트 TOP에서 생성한다.
5. 개별 프로젝트의 Pin Assignment는 각자 관리한다.
6. 통합 프로젝트의 Pin Assignment는 개발자 A가 관리한다.
7. 통합 설정은 개발자 B가 검토한다.
8. GitHub 등록 시 절대 경로 의존성을 제거한다.
9. 동일 RTL 파일의 중복 관리로 인한 버전 차이를 방지한다.

</details>

---

<a name="work-06"></a>

## 9. Testbench 작성 업무 분장

<details>
<summary><b>개발자별 Testbench 상세 보기</b></summary>

### 9.1. 개발자 A Testbench

```text
simulation/
├── core/
│   ├── TB_FACT_ALU.v
│   ├── TB_FACT_REG.v
│   ├── TB_FACT_FSM.v
│   └── TB_FACT_CMD_CTRL.v
│
└── communication/
    ├── TB_FACT_UART_RX.v
    ├── TB_FACT_UART_TX.v
    └── TB_FACT_STATUS_TX.v
```

### 9.2. 개발자 B Testbench

```text
simulation/
├── peripheral/
│   ├── TB_FACT_INPUT_CTRL.v
│   ├── TB_FACT_TIMER.v
│   ├── TB_FACT_SEG_CTRL.v
│   ├── TB_FACT_STEP_MOTOR.v
│   ├── TB_FACT_PIEZO_CTRL.v
│   ├── TB_FACT_LCD_CTRL.v
│   └── TB_FACT_LED_CTRL.v
│
└── integration/
    └── TB_FACT_TOP.v
```

### 9.3. Testbench 공통 작성 기준

- Clock 생성
- RESET 생성
- 정상 입력 조건 검증
- 경계값 검증
- 비정상 입력 조건 검증
- 예상 출력값 정의
- 실제 출력값 비교
- PASS/FAIL 판정
- 시뮬레이션 종료 조건 정의

### 9.4. 검증 운영 기준

Waveform 확인뿐만 아니라 가능한 경우
예상값과 실제값을 자동으로 비교하는
Self-checking Testbench를 작성한다.

세부 검증 기준은
FACT_11_RTL_Verification_Plan.md에서 정의한다.

</details>

---

<a name="work-07"></a>

## 10. HBE-Combo III 개별 테스트 방법

<details>
<summary><b>FPGA 보드 2대 독립 테스트 상세 보기</b></summary>

### 10.1. 개발자 A 테스트 구성

```mermaid
flowchart LR
    INPUT["Button / BUS Switch"]
    TOP["FACT_CORE_TEST_TOP"]
    CORE["FACT Core RTL"]
    OUT["LED / 7-Segment"]
    PC["PC Terminal"]

    INPUT --> TOP
    TOP --> CORE
    CORE --> TOP
    TOP --> OUT
    PC <--> TOP
```

개발자 A는 테스트용 TOP을 이용하여
시스템 핵심 제어 및 통신 기능을 검증한다.

실제 주변장치 제어 RTL이 완성되지 않았더라도
LED, 7-Segment 또는 SignalTap 등을 이용하여
시스템 출력 신호를 확인할 수 있다.

테스트용 출력장치의 핀 및 동작 방식은
보드 사양에 맞게 별도로 설정한다.

### 10.2. 개발자 B 테스트 구성

```mermaid
flowchart LR
    INPUT["Button / BUS Switch"]
    TOP["FACT_PERIPHERAL_TEST_TOP"]

    INPUT --> TOP

    TOP --> SEG["7-Segment"]
    TOP --> MOTOR["Step Motor"]
    TOP --> PIEZO["PIEZO"]
    TOP --> LCD["Character LCD"]
    TOP --> LED["LED"]
```

개발자 B는 테스트용 TOP에서
시스템 제어부의 출력 신호를 모의 생성하여
주변장치별 기능을 독립적으로 검증한다.

### 10.3. 개발자 A 개별 테스트 항목

| ID | Module | Test |
|---|---|---|
| HW-A-01 | ALU | 수량 연산 및 비교 |
| HW-A-02 | REG | 생산 수량 저장 |
| HW-A-03 | FSM | 상태 전이 |
| HW-A-04 | CMD | 명령 처리 |
| HW-A-05 | UART RX | PC 명령 수신 |
| HW-A-06 | UART TX | PC 데이터 송신 |
| HW-A-07 | STATUS TX | 시스템 상태 응답 |

### 10.4. 개발자 B 개별 테스트 항목

| ID | Module | Test |
|---|---|---|
| HW-B-01 | INPUT | 버튼 및 스위치 |
| HW-B-02 | TIMER | 장치별 동작 주기 |
| HW-B-03 | SEG | 현재 및 목표 수량 |
| HW-B-04 | MOTOR | 정회전, 역회전, 정지 |
| HW-B-05 | PIEZO | 완료음 및 오류음 |
| HW-B-06 | LCD | 시스템 상태 표시 |
| HW-B-07 | LED | 상태 표시 — 선택 |

### 10.5. 개별 테스트 절차

```mermaid
flowchart TD
    A["RTL 개발"]
    B["Testbench 작성"]
    C["ModelSim 검증"]
    D["Quartus Compilation"]
    E["Pin Assignment 확인"]
    F["FPGA Download"]
    G["실제 보드 테스트"]
    H{"예상 결과 일치?"}
    I["RTL 수정"]
    J["테스트 결과 작성"]
    K["GitHub 등록"]

    A --> B --> C --> D --> E --> F --> G --> H
    H -->|FAIL| I --> C
    H -->|PASS| J --> K
```

</details>

---

<a name="work-08"></a>

## 11. RTL 모듈별 개발 완료 기준

<details>
<summary><b>RTL 개발 완료 기준 상세 보기</b></summary>

### 11.1. 공통 완료 조건

각 RTL 모듈은 다음 조건을 만족해야 한다.

- [ ] 모듈 기능 정의 완료
- [ ] 공통 인터페이스 준수
- [ ] RTL 소스 작성 완료
- [ ] Testbench 작성 완료
- [ ] ModelSim Compilation 성공
- [ ] ModelSim 기능 검증 PASS
- [ ] 경계값 및 예외 조건 검증
- [ ] Quartus Compilation Error 0개
- [ ] Compilation Warning 검토
- [ ] Timing Constraint 및 Timing 결과 검토
- [ ] 해당 모듈의 FPGA 테스트 PASS
- [ ] 테스트 결과 문서 작성
- [ ] GitHub 소스 등록
- [ ] GitHub 테스트 결과 등록

실제 보드에서 직접 관찰하기 어려운 내부 신호는
테스트 TOP, SignalTap 또는 연결된 출력장치를
이용하여 검증한다.

### 11.2. 개발자 A 진행 현황

| ID | Module | RTL | Simulation | FPGA | GitHub |
|---|---|---|---|---|---|
| A-01 | ALU | PENDING | PENDING | PENDING | PENDING |
| A-02 | REG | PENDING | PENDING | PENDING | PENDING |
| A-03 | FSM | PENDING | PENDING | PENDING | PENDING |
| A-04 | CMD | PENDING | PENDING | PENDING | PENDING |
| A-05 | UART RX | PENDING | PENDING | PENDING | PENDING |
| A-06 | UART TX | PENDING | PENDING | PENDING | PENDING |
| A-07 | STATUS TX | PENDING | PENDING | PENDING | PENDING |
| A-08 | TOP | PENDING | PENDING | PENDING | PENDING |

### 11.3. 개발자 B 진행 현황

| ID | Module | RTL | Simulation | FPGA | GitHub |
|---|---|---|---|---|---|
| B-01 | INPUT | PENDING | PENDING | PENDING | PENDING |
| B-02 | TIMER | PENDING | PENDING | PENDING | PENDING |
| B-03 | SEG | PENDING | PENDING | PENDING | PENDING |
| B-04 | MOTOR | PENDING | PENDING | PENDING | PENDING |
| B-05 | PIEZO | PENDING | PENDING | PENDING | PENDING |
| B-06 | LCD | PENDING | PENDING | PENDING | PENDING |
| B-07 | LED | OPTIONAL | OPTIONAL | OPTIONAL | OPTIONAL |
| B-08 | TOP TB | PENDING | PENDING | N/A | PENDING |

### 11.4. 진행 상태 정의

| Status | Description |
|---|---|
| PENDING | 개발 또는 검증 전 |
| IN PROGRESS | 진행 중 |
| PASS | 정상 완료 |
| FAIL | 오류 발생 |
| BLOCKED | 선행 문제로 진행 불가 |
| OPTIONAL | 선택 기능 |
| N/A | 해당 사항 없음 |

</details>

---

<a name="work-09"></a>

## 12. GitHub 소스 코드 및 테스트 결과 관리

<details>
<summary><b>GitHub 등록 및 공유 기준 상세 보기</b></summary>

### 12.1. GitHub 운영 정책

| 항목 | 기준 |
|---|---|
| Repository | FACT |
| Branch | main |
| RTL 개발 | 로컬 Quartus |
| Simulation | 로컬 ModelSim |
| Hardware Test | 개발자별 FPGA 보드 |
| GitHub 등록 | 모듈별 검증 완료 후 |
| 문서 관리 | Markdown 우선 |
| 공통 파일 | 수정 담당자 지정 |

### 12.2. GitHub RTL 폴더 구성

```text
FACT/
│
├── rtl/
│   ├── core/
│   │   ├── FACT_ALU.v
│   │   ├── FACT_REG.v
│   │   ├── FACT_FSM.v
│   │   └── FACT_CMD_CTRL.v
│   │
│   ├── communication/
│   │   ├── FACT_UART_RX.v
│   │   ├── FACT_UART_TX.v
│   │   └── FACT_STATUS_TX.v
│   │
│   ├── peripheral/
│   │   ├── FACT_INPUT_CTRL.v
│   │   ├── FACT_TIMER.v
│   │   ├── FACT_SEG_CTRL.v
│   │   ├── FACT_STEP_MOTOR.v
│   │   ├── FACT_PIEZO_CTRL.v
│   │   ├── FACT_LCD_CTRL.v
│   │   └── FACT_LED_CTRL.v
│   │
│   └── top/
│       └── FACT_TOP.v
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
└── development_log/
    ├── developer_A/
    └── developer_B/
```

### 12.3. GitHub 폴더 담당자

| Directory | Owner |
|---|---|
| rtl/core | A |
| rtl/communication | A |
| rtl/peripheral | B |
| rtl/top | A |
| simulation/core | A |
| simulation/communication | A |
| simulation/peripheral | B |
| simulation/integration | B |
| quartus/core_test | A |
| quartus/peripheral_test | B |
| quartus/integration | A |
| test_results/developer_A | A |
| test_results/developer_B | B |
| test_results/integration | 공동 검토 |
| development_log/developer_A | A |
| development_log/developer_B | B |

### 12.4. 모듈별 등록 산출물

| File Type | Requirement |
|---|---|
| RTL Source | 필수 |
| Testbench | 필수 |
| Test Result Markdown | 필수 |
| Quartus 설정 파일 | 테스트 프로젝트 재현에 필요 |
| Timing Constraint | 필요 |
| ModelSim 실행 Script | 권장 |
| Waveform Image | 권장 |
| Board Test Image | 권장 |
| SOF File | 선택 |

### 12.5. GitHub 등록 절차

작업 시작 전:

```bash
git status
git pull --rebase origin main
```

개발자 A 등록 예시:

```bash
git add rtl/core/FACT_ALU.v
git add simulation/core/TB_FACT_ALU.v
git add test_results/developer_A/FACT_ALU_Test_Result.md

git commit -m "feat: Add FACT ALU RTL and verification results"

git pull --rebase origin main
git push origin main
git status
```

개발자 B 등록 예시:

```bash
git add rtl/peripheral/FACT_STEP_MOTOR.v
git add simulation/peripheral/TB_FACT_STEP_MOTOR.v
git add test_results/developer_B/FACT_STEP_MOTOR_Test_Result.md

git commit -m "feat: Add FACT step motor RTL and verification results"

git pull --rebase origin main
git push origin main
git status
```

위 명령어는 해당 파일을 실제로 생성하고
검증을 완료한 이후 실행한다.

충돌 또는 오류 발생 시 다음 명령을 실행하기 전에
문제를 확인하고 해결한다.

### 12.6. 테스트 결과 문서 기본 양식

```text
# FACT Module Test Result

## 1. Module Information

- Module Name:
- Developer:
- RTL Version:
- Test Date:
- FPGA Board:
- Quartus Version:
- ModelSim Version:
- Clock Frequency:
- Source Commit:

## 2. Compilation Result

- Error Count:
- Warning Count:
- Timing Result:

## 3. Simulation Result

| Test ID | Expected | Actual | Result |
|---|---|---|---|
| TEST-001 | | | PENDING |

## 4. FPGA Test Result

| Test ID | Expected | Actual | Result |
|---|---|---|---|
| HW-001 | | | PENDING |

## 5. Issue and Action

- Issue:
- Action:
- Retest Result:

## 6. Final Result

- PASS / FAIL / PENDING
```

</details>

---

<a name="work-10"></a>

## 13. 개발자별 10일 개발 일정

<details>
<summary><b>2인 병렬 개발 일정 상세 보기</b></summary>

### 13.1. 전체 일정

| Day | 개발자 A | 개발자 B | 공동 작업 |
|---|---|---|---|
| DAY 1 | Core 설계 기준 | Peripheral 설계 기준 | 개발환경 및 인터페이스 확정 |
| DAY 2 | ALU, REG | INPUT, TIMER | 개별 검증 |
| DAY 3 | FSM | 7-Segment | 개별 검증 |
| DAY 4 | UART TX | Step Motor | 개별 FPGA 테스트 |
| DAY 5 | UART RX | PIEZO | 개별 FPGA 테스트 |
| DAY 6 | CMD, STATUS TX | Character LCD | 필수 모듈 개발 완료 |
| DAY 7 | FACT_TOP 통합 | TB_FACT_TOP 작성 | ModelSim 통합 검증 |
| DAY 8 | Core 및 UART 검증 | 주변장치 검증 | 실제 FPGA 통합 테스트 |
| DAY 9 | 오류 수정 | 오류 수정 | 최종 재검증 및 문서화 |
| DAY 10 | 발표 준비 | 시연 준비 | 최종 발표 및 시연 |

### 13.2. 개발 일정 구성도

```mermaid
gantt
    title F.A.C.T. V1.0 RTL Development
    dateFormat YYYY-MM-DD
    axisFormat %m/%d

    section Common
    Environment and Interface :c1, 2026-12-07, 1d

    section Developer A
    ALU and REG              :a1, after c1, 1d
    FSM                      :a2, after a1, 1d
    UART TX                  :a3, after a2, 1d
    UART RX                  :a4, after a3, 1d
    CMD and STATUS           :a5, after a4, 1d
    FACT TOP                 :a6, after a5, 1d

    section Developer B
    INPUT and TIMER          :b1, after c1, 1d
    7-Segment                :b2, after b1, 1d
    Step Motor               :b3, after b2, 1d
    PIEZO                    :b4, after b3, 1d
    Character LCD            :b5, after b4, 1d
    Integration Testbench    :b6, after b5, 1d

    section Integration
    FPGA Integration Test    :i1, after a6 b6, 1d
    Debug and Documentation  :i2, after i1, 1d
    Final Presentation       :i3, after i2, 1d
```

위 Gantt Chart는 2026년 12월 7일부터
10일 연속 진행하는 경우의 일정 예시이다.

실제 개발일, 휴일 및 발표 일정은
FACT_03_Development_WBS.md와 협의하여 확정한다.

### 13.3. 주요 Milestone

| Milestone | Target | 완료 기준 |
|---|---|---|
| M1 | DAY 1 | 공통 설계 기준 확정 |
| M2 | DAY 3 | 핵심 제어 및 입력·표시 기능 개발 |
| M3 | DAY 6 | 필수 RTL 모듈 개발 및 개별 검증 완료 |
| M4 | DAY 7 | 전체 RTL 통합 |
| M5 | DAY 8 | 실제 FPGA 통합 검증 |
| M6 | DAY 9 | 오류 수정 및 최종 재검증 |
| M7 | DAY 10 | 최종 발표 및 시연 |

### 13.4. 일정 관리 원칙

- 필수 기능을 우선 개발한다.
- 기존 RTL 소스를 적극적으로 활용한다.
- 개별 검증을 완료한 모듈부터 GitHub에 등록한다.
- DAY 6까지 필수 RTL 개발 완료를 목표로 한다.
- 선택 기능은 필수 기능 검증 이후 개발한다.
- 일정 지연이 발생하면 즉시 공유한다.
- 시스템 통합 및 최종 검증 기간을 확보한다.

</details>

---

<a name="work-11"></a>

## 14. 전체 시스템 통합 업무 분장

<details>
<summary><b>FACT_TOP 통합 개발 상세 보기</b></summary>

### 14.1. 통합 구성도

```mermaid
flowchart TD
    A["개발자 A 검증 완료 RTL"]
    B["개발자 B 검증 완료 RTL"]

    A --> G["GitHub main"]
    B --> G

    G --> TOP["FACT_TOP.v<br/>개발자 A"]
    G --> TB["TB_FACT_TOP.v<br/>개발자 B"]

    TOP --> SIM["ModelSim 통합 검증"]
    TB --> SIM

    SIM --> QUA["Quartus 통합 Compilation"]
    QUA --> H1["HBE-Combo III 1호기"]
    QUA --> H2["HBE-Combo III 2호기"]

    H1 --> RESULT["통합 테스트 결과"]
    H2 --> RESULT

    RESULT --> CHECK{"최종 PASS?"}
    CHECK -->|PASS| END["F.A.C.T. V1.0 완성"]
    CHECK -->|FAIL| FIX["담당 모듈 수정"]
    FIX --> SIM
```

### 14.2. 통합 파일 수정 담당

| File | Owner | Reviewer |
|---|---|---|
| FACT_TOP.v | A | B |
| TB_FACT_TOP.v | B | A |
| FACT.qpf | A | B |
| FACT.qsf | A | B |
| FACT.sdc | A | B |
| 통합 테스트 결과 문서 | 지정 담당자 | 공동 |

### 14.3. 통합 절차

1. 개발자 A의 검증 완료 RTL을 확보한다.
2. 개발자 B의 검증 완료 RTL을 확보한다.
3. GitHub 최신 소스를 동기화한다.
4. 공통 인터페이스 일치 여부를 확인한다.
5. FACT_TOP을 작성한다.
6. TB_FACT_TOP을 작성한다.
7. ModelSim 통합 검증을 수행한다.
8. 전체 Pin Assignment를 확인한다.
9. Quartus Compilation을 수행한다.
10. Timing 결과를 확인한다.
11. FPGA 1호기에서 통합 테스트를 수행한다.
12. FPGA 2호기에서 통합 테스트를 수행한다.
13. 두 보드의 테스트 결과를 비교한다.
14. 오류 발생 시 담당 모듈을 수정한다.
15. 최종 검증 결과를 GitHub에 등록한다.

### 14.4. 최종 시스템 검증 시나리오

| ID | Scenario | Expected Result |
|---|---|---|
| INT-001 | Hardware RESET | IDLE 및 모터 정지 |
| INT-002 | 목표 수량 설정 | 목표 수량 정상 저장 |
| INT-003 | START | RUN 및 모터 회전 |
| INT-004 | 제품 감지 | 현재 수량 증가 |
| INT-005 | STOP | 모터 정지 및 수량 유지 |
| INT-006 | 재시작 | RUN 복귀 |
| INT-007 | 목표 수량 도달 | DONE 및 모터 정지 |
| INT-008 | 생산 완료 | PIEZO 완료음 |
| INT-009 | 오류 발생 | ERROR 및 모터 정지 |
| INT-010 | 오류 발생 | PIEZO 오류음 |
| INT-011 | ERROR 상태 START | 운전 차단 |
| INT-012 | RESET | IDLE 복귀 |
| INT-013 | UART START | 정상 운전 |
| INT-014 | UART STOP | 정상 정지 |
| INT-015 | UART 상태 조회 | 상태 데이터 응답 |
| INT-016 | 7-Segment | 현재 및 목표 수량 표시 |
| INT-017 | Character LCD | 현재 시스템 상태 표시 |
| INT-018 | 최대 목표 수량 | 15개에서 정상 완료 |
| INT-019 | 목표 수량 0 | 운전 차단 |
| INT-020 | STOP 중 제품 감지 | 수량 유지 |
| INT-021 | DONE 중 제품 감지 | 수량 유지 |

</details>

---

<a name="work-12"></a>

## 15. 개발자 간 협업 및 변경 관리

<details>
<summary><b>공동 개발 운영 원칙 상세 보기</b></summary>

### 15.1. 기본 협업 원칙

1. 개발자별 담당 RTL 파일을 구분한다.
2. 각자 독립적인 Quartus 프로젝트에서 개발한다.
3. 각자 담당 FPGA 보드에서 테스트한다.
4. 공통 인터페이스를 임의로 변경하지 않는다.
5. 상대 개발자의 파일을 협의 없이 수정하지 않는다.
6. 검증 완료된 소스를 GitHub에 등록한다.
7. 테스트 결과는 Markdown으로 공유한다.
8. 공통 파일의 수정 담당자를 지정한다.
9. GitHub main Branch를 단일 운영한다.
10. 시스템 통합 검증은 공동으로 진행한다.

### 15.2. 인터페이스 변경 절차

```mermaid
flowchart TD
    A["변경 필요 사항 발생"]
    B["개발자 A / B 협의"]
    C{"변경 승인?"}
    D["기존 인터페이스 유지"]
    E["FACT_09 문서 수정"]
    F["관련 RTL 수정"]
    G["Testbench 수정"]
    H["개별 재검증"]
    I["GitHub 등록"]
    J["통합 재검증"]

    A --> B --> C
    C -->|NO| D
    C -->|YES| E --> F --> G --> H --> I --> J
```

### 15.3. 문제 발생 및 조치 이력

| Issue ID | Module | Problem | Owner | Action | Status |
|---|---|---|---|---|---|
| RTL-001 | | | | | |
| RTL-002 | | | | | |
| RTL-003 | | | | | |

### 15.4. 개발 일지 관리

개발자는 일자별 개발 내용을
각자의 development_log 디렉터리에 기록한다.

```text
development_log/
├── developer_A/
│   ├── DAY01_Developer_A.md
│   ├── DAY02_Developer_A.md
│   └── ...
│
└── developer_B/
    ├── DAY01_Developer_B.md
    ├── DAY02_Developer_B.md
    └── ...
```

### 15.5. 개발 일지 기본 항목

- 개발 일자
- 담당 개발자
- 개발 대상 모듈
- 당일 완료 작업
- ModelSim 검증 결과
- Quartus Compilation 결과
- 실제 FPGA 테스트 결과
- 발생 문제
- 조치 내용
- GitHub 등록 여부
- 다음 개발 예정 작업

</details>

---

<a name="work-13"></a>

## 16. 최종 RTL 업무 분장 확인

### 16.1. 개발자별 담당 모듈 종합표

| No. | RTL Module | 개발자 A | 개발자 B |
|---:|---|---|---|
| 01 | FACT_ALU | 담당 | |
| 02 | FACT_REG | 담당 | |
| 03 | FACT_FSM | 담당 | |
| 04 | FACT_CMD_CTRL | 담당 | |
| 05 | FACT_UART_RX | 담당 | |
| 06 | FACT_UART_TX | 담당 | |
| 07 | FACT_STATUS_TX | 담당 | |
| 08 | FACT_INPUT_CTRL | | 담당 |
| 09 | FACT_TIMER | | 담당 |
| 10 | FACT_SEG_CTRL | | 담당 |
| 11 | FACT_STEP_MOTOR | | 담당 |
| 12 | FACT_PIEZO_CTRL | | 담당 |
| 13 | FACT_LCD_CTRL | | 담당 |
| 14 | FACT_LED_CTRL | | 선택 |
| 15 | FACT_TOP | 담당 | 검토 |
| 16 | TB_FACT_TOP | 검토 | 담당 |
| 17 | 개별 Testbench | 담당 | 담당 |
| 18 | 개별 FPGA 테스트 | 담당 | 담당 |
| 19 | GitHub 소스 등록 | 담당 | 담당 |
| 20 | GitHub 테스트 결과 등록 | 담당 | 담당 |
| 21 | 시스템 통합 검증 | 공동 | 공동 |
| 22 | 최종 FPGA 검증 | 공동 | 공동 |

### 16.2. 업무 분장 체크리스트

- [x] 개발자 A / B 분리 개발 방향 결정
- [x] HBE-Combo III 2대 독립 사용 결정
- [x] Quartus 기반 RTL 개발 결정
- [x] ModelSim 개별 검증 방향 결정
- [x] GitHub 소스 및 테스트 결과 공유 결정
- [x] GitHub main Branch 단일 운영 결정
- [ ] 개발자 A 실제 담당자 확인
- [ ] 개발자 B 실제 담당자 확인
- [ ] 개발자 A 담당 모듈 최종 확인
- [ ] 개발자 B 담당 모듈 최종 확인
- [ ] 공통 RTL 인터페이스 확정
- [ ] 개발자별 Quartus 프로젝트 생성
- [ ] 개발자별 테스트 TOP 구성
- [ ] 개발 일정 최종 확인
- [ ] RTL 개발 착수 승인

### 16.3. 최종 업무 분장 승인

| 항목 | 개발자 A | 개발자 B |
|---|---|---|
| 담당자 | TBD | TBD |
| 담당 업무 확인 | PENDING | PENDING |
| 개발환경 확인 | PENDING | PENDING |
| 개발 일정 확인 | PENDING | PENDING |
| 인터페이스 확인 | PENDING | PENDING |
| RTL 개발 착수 승인 | PENDING | PENDING |
| 확인일 | TBD | TBD |

---

## 17. 개발 우선순위

### 17.1. Priority 1 — 핵심 생산 제어

| Module | Owner |
|---|---|
| FACT_ALU | A |
| FACT_REG | A |
| FACT_FSM | A |
| FACT_INPUT_CTRL | B |
| FACT_TIMER | B |
| FACT_STEP_MOTOR | B |
| FACT_SEG_CTRL | B |

### 17.2. Priority 2 — 통신 및 상태 표시

| Module | Owner |
|---|---|
| FACT_CMD_CTRL | A |
| FACT_UART_RX | A |
| FACT_UART_TX | A |
| FACT_STATUS_TX | A |
| FACT_PIEZO_CTRL | B |
| FACT_LCD_CTRL | B |

### 17.3. Priority 3 — 선택 및 향후 확장

| Module / Function | Scope |
|---|---|
| FACT_LED_CTRL | 선택 |
| Cadence Full Adder Schematic | 선택 |
| AI 생산량 예측 | 향후 확장 |
| AI 이상 상태 판단 | 향후 확장 |
| 외부 제품 감지 센서 | 향후 확장 |
| AI 기반 자동 생산 제어 | 향후 확장 |

Priority 1 및 Priority 2는 V1.0 필수 범위이다.

Priority 3은 필수 기능 완료 이후 검토한다.

---

## 18. 다음 개발 단계

```mermaid
flowchart TD
    A["FACT_07<br/>개발환경 최종 점검"]
    B["FACT_08<br/>RTL 업무 분장"]
    C["FACT_09<br/>RTL 인터페이스 정의"]
    D["FACT_10<br/>RTL 설계 표준"]
    E["FACT_11<br/>RTL 검증 계획"]

    A --> B --> C --> D --> E

    E --> F["개발자 A<br/>FACT_CORE_TEST"]
    E --> G["개발자 B<br/>FACT_PERIPHERAL_TEST"]

    F --> H["독립 RTL 개발"]
    G --> I["독립 RTL 개발"]

    H --> J["개별 검증"]
    I --> K["개별 검증"]

    J --> L["GitHub 등록"]
    K --> L

    L --> M["FACT_TOP 통합"]
    M --> N["최종 검증"]
    N --> O["F.A.C.T. V1.0 완성"]
```

### 후속 문서

| No. | Document | Status |
|---|---|---|
| 09 | FACT_09_RTL_Interface_Definition.md | 예정 |
| 10 | FACT_10_RTL_Design_Standard.md | 예정 |
| 11 | FACT_11_RTL_Verification_Plan.md | 예정 |

---

## 19. 관련 문서

- [프로젝트 README](../README.md)
- [프로젝트 전체 추진 방향](FACT_01_Project_Direction.md)
- [프로젝트 개발 계획서](FACT_02_Project_Plan.md)
- [개발 일정표](FACT_03_Development_WBS.md)
- [시스템 요구사항 정의서](FACT_04_System_Requirements.md)
- [시스템 테스트 시나리오](FACT_04_System_Test_Scenarios.md)
- [시스템 구성도](FACT_05_System_Architecture.md)
- [초안 발표 자료](../presentation/FACT_06_Initial_Presentation.pptx)
- [개발환경 최종 점검표](FACT_07_Development_Environment_Checklist.md)

---

## 20. 문서 변경 이력

| Version | Date | Description | Author |
|---|---|---|---|
| V1.0 | 2026.12.05 | RTL 업무 분장 정의서 최초 작성 | FACT Team |
| V1.0 | 2026.12.05 | 개발자 A 및 B 담당 RTL 모듈 정의 | FACT Team |
| V1.0 | 2026.12.05 | FPGA 2대 독립 개발 및 테스트 기준 반영 | FACT Team |
| V1.0 | 2026.12.05 | GitHub 소스 및 테스트 결과 관리 기준 정의 | FACT Team |
| V1.0 | 2026.12.05 | 10일 병렬 개발 및 시스템 통합 계획 정의 | FACT Team |

---

**F.A.C.T. Development Team**

FPGA-based Automation Control Technology

F.A.C.T. V1.0
