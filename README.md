# F.A.C.T. V1.0

> FPGA-based Automation Control Technology

## FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템

![Version](https://img.shields.io/badge/Version-1.0-blue)
![Status](https://img.shields.io/badge/Status-Planning-orange)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-blue)
![Platform](https://img.shields.io/badge/Platform-FPGA-green)
![AI](https://img.shields.io/badge/AI-Future_Extension-lightgrey)

---

## 1. 프로젝트 개요 (Project Overview)

F.A.C.T.는 FPGA 기반 디지털 하드웨어 설계 기술을 활용하여
스마트 팩토리의 제품 이송 및 생산 관리 기능을 구현하는 프로젝트이다.

ALU, 7-Segment, Step Motor, PIEZO, Character LCD,
RS-232 제어 기술을 하나의 시스템으로 통합하고,
FSM(Finite State Machine)을 기반으로 전체 시스템을 제어한다.

ModelSim을 이용한 RTL 시뮬레이션과 HBE-Combo III FPGA
보드의 실제 동작 검증을 통해 시스템의 정확성과 안정성을 확보한다.

초기 개발에서는 FPGA 기반 하드웨어 제어 기능을 구현하고,
향후 AI 기반 제품 인식, 불량품 판별 및 생산 예측 기능으로
확장하는 것을 목표로 한다.

---

## 2. 프로젝트 기본 정보 (Project Information)

| 구분 | 내용 |
|---|---|
| 프로젝트명 | F.A.C.T. |
| 영문명 | FPGA-based Automation Control Technology |
| 프로젝트 버전 | V1.0 |
| 프로젝트 주제 | FPGA 기반 스마트 팩토리 제품 이송 및 생산 관리 시스템 |
| 개발 기간 | 10일 |
| 개발 시작일 | 2026.12.03 (예정) |
| 개발 인원 | 1인 |
| 개발 방식 | 단계별 RTL 설계 및 검증 |
| 현재 상태 | 프로젝트 기획 및 설계 |
| 문서 관리 | GitHub |

---

## 3. 프로젝트 개발 목적 (Objectives)

- FPGA 기반 디지털 하드웨어 설계 역량 확보
- Verilog HDL 기반 RTL 설계 및 구현
- ALU 기반 생산 수량 연산 기능 구현
- FPGA 주변장치 제어 기술 통합
- FSM 기반 시스템 상태 제어
- ModelSim 기반 기능 및 타이밍 검증
- 실제 FPGA 보드를 이용한 하드웨어 검증
- RS-232 기반 외부 시스템 통신
- 개발 문서 및 소스 코드 형상 관리
- 향후 AI 기반 자동화 시스템 확장 기반 확보

---

## 4. 개발환경 (Development Environment)

### 4.1 Hardware

| 구분 | 장비 및 기능 |
|---|---|
| FPGA Board | HBE-Combo III |
| Input Device | Push Button / BUS Switch |
| Display | 7-Segment |
| Motor | Step Motor |
| Sound | PIEZO |
| LCD | Character LCD |
| Communication | RS-232 |
| Status Display | LED |

### 4.2 Software

| 프로그램 | 활용 목적 |
|---|---|
| Verilog HDL | 디지털 RTL 설계 |
| Quartus II 13.0.1 SP1 | FPGA 합성 및 구현 |
| ModelSim | RTL 시뮬레이션 및 검증 |
| Cadence Virtuoso | CMOS 회로 설계 및 검증 (선택) |
| GitHub | 소스 코드 및 문서 관리 |
| Microsoft Word | 프로젝트 설계 문서 |
| Microsoft Excel | 개발 일정 및 테스트 관리 |
| Microsoft PowerPoint | 프로젝트 발표 자료 |
| Markdown | GitHub 기술 문서 |

---

## 5. 주요 개발 기능 (Main Features)

| ID | 기능 | 구현 내용 | 개발 상태 |
|---|---|---|---|
| FUNC-001 | ALU Control | 생산 수량 연산 및 비교 | 예정 |
| FUNC-002 | 7-Segment Control | 현재 및 목표 생산량 표시 | 예정 |
| FUNC-003 | Step Motor Control | 정회전, 역회전, 정지 | 예정 |
| FUNC-004 | PIEZO Control | 작업 완료 및 오류 경보 | 예정 |
| FUNC-005 | Character LCD Control | 시스템 상태 표시 | 예정 |
| FUNC-006 | RS-232 Control | PC 명령 수신 및 상태 전송 | 예정 |
| FUNC-007 | FSM Control | 전체 시스템 상태 관리 | 예정 |
| FUNC-008 | Input Control | 버튼 및 스위치 입력 처리 | 예정 |
| FUNC-009 | LED Control | 장비 동작 상태 표시 | 선택 |

---

## 6. 전체 시스템 구성도 (System Architecture)

### 전체 시스템 아키텍처 이미지 (설계 초안)

[![F.A.C.T. 전체 시스템 아키텍처. HBE-Combo III FPGA의 프로세서 코어, 버스, 주변장치 인터페이스와 외부 제어 연결](images/fact-system-architecture.png)](images/fact-system-architecture.png)

이미지를 클릭하면 원본 크기로 볼 수 있다.

PC는 RS-232를 통해 FPGA와 통신하며, 사용자는 보드의 버튼과 스위치로 입력한다. 블록 구성도는 Program ROM, Control Unit, Register File, ALU로 이루어진 프로세서 코어와 주소 디코더를 통해 연결되는 7-Segment, Step Motor, PIEZO, Character LCD, UART, Timer/GPIO를 보여준다. 각 블록의 구현 범위와 인터페이스는 시스템 요구사항 및 RTL 설계 단계에서 확정한다.

### 기능 제어 흐름

```mermaid
flowchart TD
    A[Push Button] --> C[Input Controller]
    B[BUS Switch] --> C

    C --> D[FACT Main Controller]
    D --> E[FSM Controller]

    E --> F[ALU Controller]
    F --> E

    E --> G[7-Segment Controller]
    E --> H[Step Motor Controller]
    E --> I[PIEZO Controller]
    E --> J[Character LCD Controller]
    E --> K[UART Controller]
    E --> L[LED Controller]

    K <-->|RS-232| M[PC System]
    M <-.-> N[Future AI System]
```

### 시스템 구성 설명

- Input Controller: 사용자 입력 처리
- FSM Controller: 전체 시스템 동작 상태 관리
- ALU Controller: 생산 수량 연산 및 비교
- Peripheral Controller: 각 주변장치 제어
- UART Controller: PC와 FPGA 간 데이터 송수신
- Future AI System: 향후 AI 기능 확장

---

## 7. 시스템 동작 시나리오 (Operation Scenario)

1. 시스템 전원 인가 및 초기화
2. BUS Switch를 이용한 목표 생산 수량 설정
3. START 버튼 입력
4. Step Motor 동작 시작
5. 제품 감지 버튼 입력
6. ALU를 이용한 생산 수량 증가
7. 7-Segment에 현재 및 목표 수량 표시
8. Character LCD에 시스템 상태 표시
9. RS-232를 이용한 PC 데이터 전송
10. 목표 생산 수량 도달
11. Step Motor 자동 정지
12. PIEZO 작업 완료 알림

초기 개발에서는 별도의 제품 감지 센서 대신
Push Button을 이용하여 제품 감지 기능을 모의 구현한다.

---

## 8. FSM 상태 설계 (State Machine)

| 상태 | 설명 |
|---|---|
| IDLE | 초기 대기 상태 |
| RUN | 생산 및 모터 동작 상태 |
| STOP | 일시 정지 상태 |
| DONE | 목표 생산 수량 도달 상태 |
| ERROR | 오류 발생 및 동작 차단 상태 |

```mermaid
stateDiagram-v2
    [*] --> IDLE

    IDLE --> RUN : START
    RUN --> STOP : STOP
    STOP --> RUN : START

    RUN --> DONE : Target Reached

    IDLE --> ERROR : Error
    RUN --> ERROR : Error
    STOP --> ERROR : Error
    DONE --> ERROR : Error

    RUN --> IDLE : RESET
    STOP --> IDLE : RESET
    DONE --> IDLE : RESET
    ERROR --> IDLE : RESET
```

오류 상태에서는 모터 동작을 차단하고,
RESET 이후에만 정상 작업을 시작할 수 있도록 설계한다.

---

## 9. FPGA 보드 제어 계획 (Board Control)

| 입력 장치 | 할당 기능 |
|---|---|
| Push Button 1 | START |
| Push Button 2 | STOP |
| Push Button 3 | 제품 감지 |
| Push Button 4 | 오류 발생 모의 입력 |
| Push Button D | RESET |
| BUS SW 1~4 | 목표 생산 수량 설정 |
| BUS SW 5 | 모터 회전 방향 설정 |
| BUS SW 6 | 예비 기능 |
| BUS SW 7 | 예비 기능 |
| BUS SW 8 | 예비 기능 |

### 초기 설계 기준

- ALU: 4-bit
- 목표 생산 수량: 1~15개
- 제품 감지: Push Button
- 모터 제어: 정회전, 역회전, 정지
- 목표 수량 도달 시 자동 정지
- 오류 발생 시 모터 정지
- 버튼 입력 동기화 및 디바운싱 적용

※ 실제 핀 할당과 신호 극성은 보드 매뉴얼 및
하드웨어 검증 결과에 따라 확정한다.

---

## 10. RS-232 통신 계획 (Communication)

FPGA와 PC 간의 데이터 통신을 구현하고,
향후 AI 시스템과 연계할 수 있도록 설계한다.

### 명령어 정의 (초안)

| Command | Description |
|---|---|
| S | START |
| P | STOP |
| R | RESET |
| C | PRODUCT COUNT |
| F | FORWARD |
| B | BACKWARD |
| Q | STATUS REQUEST |

### 통신 설정 (초안)

| 항목 | 설정값 |
|---|---|
| Baud Rate | 9600 bps |
| Data Bits | 8 bits |
| Parity | None |
| Stop Bits | 1 bit |
| Flow Control | None |

### 상태 데이터 예시

```text
STATE=RUN
COUNT=03
TARGET=10
MOTOR=CW
ERROR=0
```

통신 설정과 명령어 처리 조건은
RS-232 모듈 개발 단계에서 검증 및 확정한다.

---

## 11. 프로젝트 개발 일정 (Development Schedule)

| Day | 개발 내용 | 문서 작업 | 상태 |
|---|---|---|---|
| DAY 01 | 프로젝트 기획 및 개발환경 구축 | 개발 계획서, WBS, 초안 발표 | 진행 중 |
| DAY 02 | ALU / 7-Segment | 연산 및 표시 설계서 | 예정 |
| DAY 03 | Step Motor / PIEZO | 주변장치 설계서 | 예정 |
| DAY 04 | Character LCD | LCD 제어 설계서 | 예정 |
| DAY 05 | RS-232 TX | 통신 규격서 | 예정 |
| DAY 06 | RS-232 RX / FSM | FSM 상태 설계서 | 예정 |
| DAY 07 | 전체 시스템 통합 | 통합 시스템 설계서 | 예정 |
| DAY 08 | 실제 FPGA 보드 검증 | 통합 테스트 결과서 | 예정 |
| DAY 09 | 오류 수정 / Virtuoso (선택) | 최종 보고서 | 예정 |
| DAY 10 | 최종 검증 및 발표 | 최종 발표 자료 | 예정 |

### 개발 단계

```mermaid
flowchart TD
    A[프로젝트 기획 및 초안 발표]
    --> B[개별 RTL 설계]

    B --> C[ModelSim 시뮬레이션]
    C --> D[FPGA 개별 기능 검증]
    D --> E[FSM 및 전체 시스템 통합]
    E --> F[통합 테스트 및 오류 수정]
    F --> G[최종 발표 및 시연]

    B -.-> H[개발 문서 및 GitHub 관리]
    C -.-> H
    D -.-> H
    E -.-> H
    F -.-> H
    H --> G
```

---

## 12. 프로젝트 폴더 구조 (Repository Structure)

```text
FACT/
│
├── README.md
│
├── docs/
│   ├── FACT_01_Project_Direction.md
│   ├── FACT_02_Project_Plan.md
│   ├── FACT_03_Development_WBS.md
│   ├── FACT_04_System_Requirements.md
│   ├── FACT_05_System_Architecture.md
│   └── FACT_06_Initial_Presentation.md
│
├── rtl/
│   ├── FACT_TOP.v
│   ├── FACT_ALU.v
│   ├── FACT_SEG_CTRL.v
│   ├── FACT_STEP_MOTOR.v
│   ├── FACT_PIEZO_CTRL.v
│   ├── FACT_LCD_CTRL.v
│   ├── FACT_UART_TX.v
│   ├── FACT_UART_RX.v
│   ├── FACT_FSM.v
│   └── FACT_INPUT_CTRL.v
│
├── simulation/
│   ├── testbench/
│   └── waveform/
│
├── quartus/
│
├── cadence/
│   ├── schematic/
│   └── layout/
│
├── test_results/
│   ├── unit_test/
│   ├── integration_test/
│   └── board_test/
│
├── development_log/
│
├── presentation/
│
├── images/
│   └── fact-system-architecture.png
│
└── references/
```

위 폴더 구조는 프로젝트 개발 계획이며,
각 개발 단계에 따라 순차적으로 생성한다.

---

## 13. 프로젝트 문서 (Documentation)

| No. | 문서명 | 상태 |
|---|---|---|
| 01 | [프로젝트 전체 추진 방향](docs/FACT_01_Project_Direction.md) | 작성 완료 |
| 02 | 프로젝트 개발 계획서 | 초안 작성 |
| 03 | 개발 일정표 (WBS) | 작성 예정 |
| 04 | 시스템 요구사항 정의서 | 작성 예정 |
| 05 | 시스템 및 RTL 설계서 | 작성 예정 |
| 06 | 프로젝트 초안 발표 자료 | 작성 예정 |
| 07 | 일일 개발 일지 | 작성 예정 |
| 08 | 테스트 결과서 | 작성 예정 |
| 09 | 최종 프로젝트 보고서 | 작성 예정 |
| 10 | 최종 발표 자료 | 작성 예정 |

---

## 14. 개발 진행 현황 (Development Progress)

### PHASE 1. 프로젝트 기획

- [x] 프로젝트 테마 선정
- [x] 프로젝트명 정의
- [x] 전체 추진 방향 작성
- [ ] 프로젝트 개발 계획서 확정
- [ ] 개발 일정표 작성
- [ ] 시스템 요구사항 정의
- [ ] 전체 시스템 구성도 확정
- [ ] 프로젝트 초안 발표
- [ ] 개발환경 구축

### PHASE 2. 개별 기능 개발

- [ ] ALU Control
- [ ] 7-Segment Control
- [ ] Step Motor Control
- [ ] PIEZO Control
- [ ] Character LCD Control
- [ ] RS-232 TX Control
- [ ] RS-232 RX Control
- [ ] Input Control

### PHASE 3. 시스템 통합

- [ ] FSM Controller
- [ ] FACT_TOP Module
- [ ] ModelSim Integration Test
- [ ] Quartus II Compilation
- [ ] Pin Assignment
- [ ] FPGA Programming

### PHASE 4. 시스템 검증

- [ ] 개별 기능 검증
- [ ] 전체 시스템 통합 검증
- [ ] 오류 상태 검증
- [ ] 실제 FPGA 보드 검증
- [ ] 오류 수정 및 재검증

### PHASE 5. 최종 프로젝트 완성

- [ ] 최종 소스 코드 정리
- [ ] GitHub 문서 정리
- [ ] 최종 프로젝트 보고서
- [ ] 최종 발표 자료
- [ ] 실제 시스템 시연

---

## 15. 테스트 및 검증 방법 (Verification)

각 모듈은 다음 절차에 따라 개발 및 검증한다.

1. 기능 요구사항 정의
2. Verilog RTL 설계
3. Testbench 작성
4. ModelSim 시뮬레이션
5. Waveform 분석
6. Quartus II Compilation
7. Pin Assignment
8. FPGA Programming
9. 실제 보드 테스트
10. 테스트 결과 및 개발 문서 작성

### 주요 테스트 항목

| Test ID | 테스트 항목 | 예상 결과 | 상태 |
|---|---|---|---|
| TC-001 | RESET | 초기 상태 복귀 | 미실행 |
| TC-002 | ALU | 생산 수량 증가 | 미실행 |
| TC-003 | 7-Segment | 수량 정상 표시 | 미실행 |
| TC-004 | Step Motor | 정회전 | 미실행 |
| TC-005 | Step Motor | 역회전 | 미실행 |
| TC-006 | Step Motor | 정지 | 미실행 |
| TC-007 | PIEZO | 경보음 출력 | 미실행 |
| TC-008 | Character LCD | 상태 정상 표시 | 미실행 |
| TC-009 | RS-232 TX | PC 데이터 수신 | 미실행 |
| TC-010 | RS-232 RX | FPGA 명령 수신 | 미실행 |
| TC-011 | FSM | 정상 상태 전환 | 미실행 |
| TC-012 | Target Count | 목표 도달 시 자동 정지 | 미실행 |
| TC-013 | Error Control | 오류 발생 시 동작 차단 | 미실행 |
| TC-014 | Integration | 전체 시스템 정상 동작 | 미실행 |

---

## 16. Cadence Virtuoso 활용 계획

Cadence Virtuoso를 이용하여 FPGA에서 사용되는
ALU의 기본 연산 회로를 트랜지스터 수준에서 설계하고,
ModelSim의 RTL 검증 결과와 비교한다.

### 선택 개발 항목

- [ ] CMOS 기본 논리회로 설계
- [ ] 1-bit Full Adder Schematic
- [ ] Transient Simulation
- [ ] ModelSim 결과 비교

### 향후 확장 항목

- 4-bit ALU Schematic
- CMOS Layout
- DRC
- LVS
- PEX
- Post-Layout Simulation
- GDSII

Cadence Virtuoso 작업은 PDK 및 라이선스 환경과
FPGA 개발 일정에 따라 선택적으로 진행한다.

---

## 17. 향후 AI 확장 계획 (Future AI Extension)

F.A.C.T. V1.0에서는 FPGA 기반 하드웨어 제어 기능을
우선적으로 구현한다.

향후 RS-232 통신을 기반으로 PC의 AI 시스템과 연계하여
스마트 팩토리 자동화 기능을 확장할 예정이다.

```mermaid
flowchart TD
    A[Camera] --> B[OpenCV]
    B --> C[YOLO Object Detection]
    C --> D[AI Decision System]
    D --> E[Python Communication]
    E <-->|RS-232| F[FACT FPGA Controller]
    F --> G[Step Motor]
    F --> H[Display]
    F --> I[Alarm]
    F --> J[Production Data]
    J --> K[Future Prediction Model]
```

### AI 확장 기술

| 기술 | 적용 기능 |
|---|---|
| Python | AI 및 FPGA 통신 |
| OpenCV | 실시간 영상 처리 |
| YOLO | 제품 인식 및 객체 검출 |
| PyTorch | AI 모델 개발 |
| Transformer | 생산량 및 상태 예측 |
| SQLite | 생산 데이터 저장 |
| RS-232 | FPGA와 AI 시스템 연계 |

### 향후 개발 버전 (예정)

| Version | 개발 목표 |
|---|---|
| V1.0 | FPGA 기반 기본 생산 관리 |
| V1.1 | Python PC 모니터링 |
| V1.2 | 생산 데이터 저장 및 분석 |
| V2.0 | AI 기반 제품 인식 |
| V2.1 | AI 기반 불량품 판별 |
| V3.0 | AI 기반 예측 및 자동 제어 |

---

## 18. 관련 프로젝트 (Related Projects)

| Project | Description |
|---|---|
| V.I.P.ER | AI 기반 객체 인식 및 미래 경로 예측 |
| A.I.M.E.X | MCU 기반 Firmware 및 RTOS 개발 |
| F.A.C.T. | FPGA 기반 디지털 하드웨어 및 자동화 제어 |

각 프로젝트는 독립적으로 개발하며,
향후 시스템 연계 가능성을 고려한다.

---

## 19. 프로젝트 개발 원칙 (Development Principles)

- 기능의 복잡성보다 정확성과 안정성을 우선한다.
- 기존에 검증된 RTL 소스 코드를 최대한 활용한다.
- 개별 모듈 검증 이후 전체 시스템을 통합한다.
- 시뮬레이션 결과와 실제 보드 결과를 비교한다.
- 개발 작업과 문서 작업을 병행한다.
- 모든 오류 및 해결 과정을 기록한다.
- GitHub를 이용하여 소스 코드와 문서를 관리한다.
- 10일 이내 필수 기능 완성을 최우선으로 한다.
- AI 기능은 FPGA 기본 시스템 완성 이후 추가한다.

---

## 20. 프로젝트 변경 이력 (Version History)

| Version | Date | Description |
|---|---|---|
| V1.0 Draft | 2026.12.03 | 프로젝트 기획 및 README 최초 작성 |

---

## 21. License

라이선스는 프로젝트 공개 범위 확정 이후 결정한다.

---

## 22. Author

- Developer: TBD
- Project: F.A.C.T.
- Field: FPGA / RTL / Digital Hardware Design
- GitHub: TBD

---

**F.A.C.T.**

FPGA-based Automation Control Technology

From Digital Hardware Control to AI-based Automation
