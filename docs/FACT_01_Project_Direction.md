# F.A.C.T. V1.0 프로젝트 전체 추진 방향

F.A.C.T.는 FPGA-based Automation Control Technology의 약칭이다. HBE-Combo III FPGA 보드에서 제품 이송과 생산 수량 관리를 구현하고, 실제 보드 시연으로 기본 제어를 검증한다.

## 개발 범위

- 버튼과 스위치로 제품 감지 입력과 목표 수량 설정을 모의 구현한다.
- ALU로 현재 수량을 갱신하고 목표 수량과 비교한다.
- FSM으로 시작, 일시 정지, 완료, 오류 및 초기화 동작을 관리한다.
- Step Motor로 이송을 제어하고, 목표 도달 시 자동 정지한다. PIEZO는 완료 및 오류를 알린다.
- 7-Segment는 현재 및 목표 수량을, Character LCD는 시스템 상태를 표시한다.
- UART와 RS-232를 사용해 PC 명령을 수신하고 상태를 전송한다.

## 구현 및 검증 방향

개별 모듈을 Verilog HDL로 설계하고 ModelSim에서 검증한 뒤 FACT_TOP에 통합한다. Quartus II로 합성하고 보드 사양과 핀 할당을 확인한 후 실제 FPGA에 내려받아 검증한다. 사용자 입력에서 수량 갱신, 표시, 자동 정지와 알림까지 이어지는 흐름을 최종 시연한다.

개발은 1인이 10일 동안 하루 6시간, 총 60시간을 기준으로 진행한다. 필수 기능의 통합 검증을 우선한다. Cadence Virtuoso의 Full Adder 설계는 일정에 여유가 있을 때 선택적으로 진행한다. AI 제품 인식, 불량품 판별 및 생산 예측은 후속 확장 범위다.

## 관련 문서

- [프로젝트 소개 및 시스템 아키텍처](../README.md)
- [프로젝트 개발 계획서](FACT_02_Project_Plan.md)
- [세부 개발 일정 및 완료 기준](FACT_03_Development_WBS.md)
