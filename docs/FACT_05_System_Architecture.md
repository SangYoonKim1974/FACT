# F.A.C.T. V1.0 전체 시스템 구성도

**DAY 1 — STEP 4**  
**문서 상태** V1.0 아키텍처 구성 기준  
**편집 이력** 계층형 흐름도 구성으로 개정 (2026.12.04)

`FACT_TOP`은 HBE-Combo III FPGA의 클럭, 리셋, 외부 입출력과 하위 모듈을 연결한다. `FACT_FSM`이 운전 상태와 주변장치 제어를 담당하고, 현재 수량·작업 목표·회전 방향은 전용 레지스터에 저장한다.

## 1. 모듈 구성과 신호 흐름

<a name="system-overview"></a>

### 1.1. Level 0 — 전체 시스템 흐름

보드 입력 또는 PC 명령에서 시작하여 입력 처리, 연산 및 상태 판단을 거쳐 장치 제어와 상태 응답으로 이어진다.

```mermaid
flowchart TD
    A["1. 입력 받기"] --> B["2. 입력 데이터 처리"]
    B --> C["3. 연산 및 비교"]
    B --> D["4. 시스템 상태 판단"]
    C <-->|계수 제어·목표 도달| D
    D --> E["5. 장비 및 출력 제어"]
    C --> F["6. 상태 표시 및 통신"]
    D --> F
    B -->|상태 조회 요청| F
```

> 개념적 기능 흐름이며 실제 RTL 모듈은 병렬로 동작한다. 아래 링크로 이동한 후 상세 제목을 클릭하면 흐름도가 펼쳐진다.

| 단계 | 상세 흐름 바로가기 |
|---|---|
| 01 | [입력 받기](#flow-01) |
| 02 | [입력 데이터 처리](#flow-02) |
| 03 | [연산 및 비교](#flow-03) |
| 04 | [시스템 상태 판단](#flow-04) |
| 05 | [장비 및 출력 제어](#flow-05) |
| 06 | [상태 표시 및 통신](#flow-06) |

### 1.2. Level 1 — 단계별 상세 흐름

<a name="flow-01"></a>

<details>
<summary><strong>1. 입력 받기 — 상세 흐름 보기</strong></summary>

보드 버튼·스위치와 PC 명령을 수신한다.

```mermaid
flowchart TD
    BOARD["보드 버튼·스위치"] --> INPUT["입력 동기화·디바운싱"]
    PC["PC 터미널"] -->|RS-232 수신| RX["UART RX"]
    INPUT --> NEXT["입력 데이터 처리"]
    RX --> NEXT
```

</details>

[전체 흐름으로 돌아가기](#system-overview)

<a name="flow-02"></a>

<details>
<summary><strong>2. 입력 데이터 처리 — 상세 흐름 보기</strong></summary>

보드와 PC 명령을 공통 이벤트로 정리한다. 동시 입력 우선순위는 요구사항 정의서를 기준으로 검증한다.

```mermaid
flowchart TD
    INPUT["입력 동기화·디바운싱"] -->|이벤트·목표·방향| CMD["로컬·PC 명령 처리"]
    RX["UART RX"] -->|수신 바이트·유효 신호| CMD
    CMD -->|운전 명령·제품 감지·오류| FSM["FACT_FSM"]
    CMD -->|목표·방향 설정값| DATA["전용 레지스터"]
    CMD -->|조회 요청| STATUS["상태 응답 생성"]
```

</details>

[전체 흐름으로 돌아가기](#system-overview)

<a name="flow-03"></a>

<details>
<summary><strong>3. 연산 및 비교 — 상세 흐름 보기</strong></summary>

RUN에서 유효한 제품 감지가 발생하면 다음 수량을 계산하고 증가 후 수량으로 목표 도달 여부를 판단한다.

```mermaid
flowchart TD
    FSM["FACT_FSM"] -->|목표 저장·계수 허용·초기화| DATA["전용 레지스터"]
    DATA -->|현재·목표 수량| ALU["4-bit ALU·목표 비교"]
    ALU -->|다음 수량| DATA
    ALU -->|목표 도달 여부| FSM
```

</details>

[전체 흐름으로 돌아가기](#system-overview)

<a name="flow-04"></a>

<details>
<summary><strong>4. 시스템 상태 판단 — 상세 흐름 보기</strong></summary>

유효한 목표와 START로 RUN에 진입하고 STOP에서 기존 목표와 수량을 유지하여 재개한다. 오류 해제 후 RESET으로 복귀한다.

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> RUN : 유효 목표 및 START
    RUN --> STOP : STOP
    STOP --> RUN : START
    RUN --> DONE : 목표 도달
    IDLE --> ERROR : 오류
    RUN --> ERROR : 오류
    STOP --> ERROR : 오류
    DONE --> ERROR : 오류
    RUN --> IDLE : RESET
    STOP --> IDLE : RESET
    DONE --> IDLE : RESET
    ERROR --> IDLE : 오류 해제 후 RESET
```

</details>

[전체 흐름으로 돌아가기](#system-overview)

<a name="flow-05"></a>

<details>
<summary><strong>5. 장비 및 출력 제어 — 상세 흐름 보기</strong></summary>

운전 허용과 회전 방향으로 모터를 제어하고 완료·오류 이벤트로 경보를 발생시킨다.

```mermaid
flowchart TD
    FSM["FACT_FSM"] -->|운전 허용| MOTOR["Step Motor"]
    DATA["전용 레지스터"] -->|회전 방향| MOTOR
    FSM -->|완료·오류 이벤트| PIEZO["PIEZO"]
```

</details>

[전체 흐름으로 돌아가기](#system-overview)

<a name="flow-06"></a>

<details>
<summary><strong>6. 상태 표시 및 통신 — 상세 흐름 보기</strong></summary>

수량과 상태를 보드에 표시하고 PC 조회 요청에 RS-232로 응답한다.

```mermaid
flowchart TD
    DATA["전용 레지스터"] -->|현재·목표 수량| SEG["7-Segment"]
    FSM["FACT_FSM"] -->|현재 상태| LCD["Character LCD"]
    DATA -->|생산 정보| LCD
    CMD["명령 처리"] -->|조회 요청| STATUS["상태 응답 생성"]
    FSM -->|상태·오류·운전| STATUS
    DATA -->|수량·목표·방향| STATUS
    STATUS --> TX["UART TX"]
    TX -->|RS-232 송신| PC["PC 터미널"]
```

</details>

[전체 흐름으로 돌아가기](#system-overview)

### 1.3. Level 2 — 전체 RTL 모듈 연결도

<details>
<summary><strong>전체 상세 신호 연결도 펼치기</strong></summary>

```mermaid
flowchart LR
    BOARD["보드 버튼·스위치"] --> INPUT["입력 동기화·디바운싱"]
    PC["PC 터미널"] -->|RS-232 수신| RX["UART RX"]
    INPUT -->|이벤트·목표·방향| CMD["로컬·PC 명령 처리"]
    RX -->|수신 바이트·유효 신호| CMD
    CMD -->|운전 명령·제품 감지·오류| FSM["FACT_FSM"]
    CMD -->|목표·방향 설정값| DATA["전용 레지스터"]
    FSM["FACT_FSM"] -->|목표 저장·계수 허용·초기화| DATA["전용 레지스터"]
    DATA -->|현재·목표 수량| ALU["4-bit ALU·목표 비교"]
    ALU -->|다음 수량| DATA
    ALU -->|목표 도달 여부| FSM
    FSM["FACT_FSM"] -->|운전 허용| MOTOR["Step Motor"]
    DATA["전용 레지스터"] -->|회전 방향| MOTOR
    FSM -->|완료·오류 이벤트| PIEZO["PIEZO"]
    DATA -->|현재·목표 수량| SEG["7-Segment"]
    FSM -->|현재 상태| LCD["Character LCD"]
    DATA -->|생산 정보| LCD
    CMD["로컬·PC 명령 처리"] -->|조회 요청| STATUS["상태 응답 생성"]
    FSM["FACT_FSM"] -->|상태·오류·운전| STATUS
    DATA["전용 레지스터"] -->|수량·목표·방향| STATUS
    STATUS --> TX["UART TX"]
    TX -->|RS-232 송신| PC["PC 터미널"]
```

</details>

[전체 흐름으로 돌아가기](#system-overview)

### 모듈별 역할

| 구성 | 역할 |
|---|---|
| `FACT_TOP` | 보드 입출력과 하위 모듈의 신호를 연결한다. |
| 입력·명령 처리 | 버튼 한 번의 누름을 이벤트 한 건으로 변환한다. 보드와 PC에서 온 명령을 같은 종류의 이벤트로 정리하고 동시 입력의 우선순위를 적용한다. |
| `FACT_FSM` | IDLE, RUN, STOP, DONE, ERROR 상태와 전이를 관리한다. 계수 허용, 모터 운전 허용, 완료·오류 경보를 결정한다. |
| 전용 레지스터와 ALU | 현재 수량과 작업 목표를 각각 4비트, 회전 방향을 1비트로 저장한다. ALU는 다음 수량을 계산하고 목표값과 비교한다. |
| 주변장치 제어 | 7-Segment와 Character LCD에 수량 및 상태를 표시한다. Step Motor와 PIEZO는 FSM의 제어 신호를 장치별 타이밍으로 변환한다. |
| UART TX/RX와 상태 응답 | RX는 명령을 수신한다. 상태 응답 로직은 상태·현재 수량·목표 수량·모터 운전 상태·오류 정보를 TX로 전달한다. |

## 2. 주요 동작

1. **생산 시작과 재개.** IDLE에서 유효한 목표 수량(1~15)과 START를 받으면 해당 작업의 목표를 저장하고 RUN으로 전이한다. STOP에서 START로 재개할 때는 기존 수량과 저장된 목표를 사용한다.
2. **계수와 자동 정지.** RUN에서 유효한 제품 감지가 들어오면 ALU가 다음 수량을 계산한다. FSM은 증가 후 수량으로 목표 도달을 판정한다. 목표를 채운 수량을 저장하는 제어 주기에 DONE으로 전이하고, 모터 운전을 해제하며 완료 경보를 발생시킨다. DONE 상태의 추가 제품 입력은 계수하지 않는다.
3. **오류와 복구.** 오류가 발생하면 ERROR로 전이하고 모터를 정지한다. 오류 조건을 해제한 뒤 RESET을 입력하면 IDLE로 복귀하며 현재 수량과 경보를 초기화한다.

목표 3개를 설정한 통합 시험에서는 세 번째 제품 감지에서 수량이 2에서 3으로 증가하고, FSM이 RUN에서 DONE으로 전이하며 모터 운전 허용 신호가 해제되는지 확인한다. DAY 7에는 이 동작을 파형으로 확인하고 DAY 8에는 실제 보드에서 모터 정지와 완료 경보를 관찰한다.

## 3. V1.0 구현 범위

| README 초안의 블록 | V1.0 구현 |
|---|---|
| Control Unit | `FACT_FSM`으로 운전 순서와 상태 전이를 구현한다. |
| Program ROM | V1.0 범위에서 제외한다. 고정 운전 순서는 FSM에 정의하고, 명령어 저장·인출·해석은 후속 프로세서 확장 범위로 둔다. |
| Register File | 범용 Register File은 제외한다. 현재 수량, 작업 목표, 회전 방향은 전용 레지스터에 저장하고 FSM 상태는 상태 레지스터에 저장한다. |
| Address/Data/Control Bus 및 주소 디코더 | 공용 버스와 주소 디코더는 제외한다. `FACT_TOP`에서 상태, 수량, 이벤트 및 운전 허용 신호를 모듈 포트에 직접 연결한다. |
| Timer / GPIO | 독립 주변장치 블록은 제외한다. 버튼과 스위치는 `FACT_TOP` 입출력으로 연결하고, 필요한 타이밍은 각 기능의 카운터나 클럭 인에이블로 처리한다. |

DAY 2에는 ALU와 7-Segment를 독립 검증하고 DAY 7에는 검증한 모듈을 `FACT_TOP`에 통합한다. 구체적인 포트명과 타이밍은 RTL 설계에서 정하고, 보드 클럭·핀 번호·신호 극성은 실보드 사양 확인 후 확정한다. 로컬·PC 명령의 동시 입력 우선순위는 요구사항 정의서의 초기 제안을 기준으로 DAY 6에 검증한다.

## 관련 문서

- [프로젝트 README 및 초기 아키텍처 이미지](../README.md#6-전체-시스템-구성도-system-architecture)
- [시스템 요구사항 정의서](FACT_04_System_Requirements.md)
- [시스템 테스트 시나리오](FACT_04_System_Test_Scenarios.md)
- [개발 일정표](FACT_03_Development_WBS.md)
