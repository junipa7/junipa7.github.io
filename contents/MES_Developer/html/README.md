# MES Developer 웹 재개발본

`index.html`을 브라우저에서 열어 실행합니다. 서버 설치 없이 동작하며, 입력 데이터는 현재 브라우저의 localStorage에 저장됩니다. 다른 브라우저/PC와 공유하려면 기준정보 화면의 JSON 내보내기/가져오기를 사용하세요.

## 화면

- `index.html`: 작업자 설정, 테이블 현황, JSON 백업/복원 및 초기화
- `process.html`, `management.html`, `mnginfo.html`, `mngspec.html`, `bom.html`: 공정·기종·검사 사양·BOM 기준정보
- `plan.html`, `lot.html`, `result.html`, `inspection.html`: 투입계획부터 LOT 생성·공정/검사실적
- `lotstop.html`, `machinestop.html`, `warehousing.html`, `employee.html`: 중지, 자재 입출고, 작업자 실적
- `master.html`: 테이블 직접 조회·편집
- `analysis.html`: 원본 시트와 웹 기능 대응 및 구현 개요

## 데이터와 구현 범위

마스터 기준정보는 `../mes_data.json`에서 가져왔습니다. 원본 `DATA_20230221_insert.sql`에는 기준정보만 있고 투입계획, LOT, 실적, 재고 거래는 없어서 거래 테이블은 비어 있습니다. 새 계획을 만든 후 현장창고와 원자재 재고를 등록하면 LOT 투입과 자재 흐름을 사용할 수 있습니다.

원본 `Excel_vba`에 추출된 시트 이벤트와 공용 VBA를 확인해 행 저장, 상태 변경, LOT Routing, 검사 판정, 자재 수불, 작업자별 실적을 브라우저 로직으로 옮겼습니다. `mes-api.js`는 기존 SQL Server 서버/API 연동을 위한 선택 어댑터이며, 정적 실행에서는 localStorage 모드로 동작합니다. SQL Server에 실제 저장하려면 별도 Node 서버와 TESTDB 구성이 필요합니다.
