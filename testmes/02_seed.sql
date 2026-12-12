-- testmes: 마스터 초기 데이터 (엑셀 MES20230221.xlsm 기준). 각 테이블이 비어 있을 때만 입력됩니다.
USE [TESTDB]
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Process])
BEGIN
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (10,N'투입',N'시작/완료',N'작업공정',N'N',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (20,N'기판외관검사',N'완료',N'검사공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (21,N'기판특성검사',N'시작/완료',N'검사공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (30,N'렌즈조립1',N'시작/완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (31,N'렌즈조립2',N'완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (32,N'렌즈조립3',N'완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (33,N'렌즈조립4',N'완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (40,N'렌즈외관검사',N'완료',N'검사공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (41,N'렌즈특성검사',N'시작/완료',N'검사공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (50,N'배터리조립',N'시작/완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (60,N'배터리외관검사',N'완료',N'검사공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (61,N'배터리특성검사',N'시작/완료',N'검사공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (70,N'외관조립1',N'시작/완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (71,N'외관조립2',N'시작/완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (72,N'외관조립3',N'시작/완료',N'작업공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (80,N'외관검사',N'완료',N'검사공정',N'Y',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Process] ([Process],[Name],[Work],[Type],[MachineFlag],[EventTime],[EventUser]) VALUES (90,N'포장',N'완료',N'작업공정',N'N',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Management])
BEGIN
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'AP0001',N'A1',30000,N'삼성',N'64 Gbyte',N'HDI',N'Single 64 Mega',N'3500 mA',N'5.8 inch',N'Standard',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'FP0001',N'NOTE10',20000,N'삼성',N'258 Gbyte',N'SLP',N'Quad 12 Mega',N'3500 mA',N'7.6 inch',N'Quad',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'FP0002',N'FLIP4',20001,N'삼성',N'516 Gbyte',N'SLP',N'Tripple 108 Mega',N'4500 mA',N'6.7 inch',N'Dinamic',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP0001',N'G10',10000,N'삼성',N'16 Gbyte',N'HDI',N'Dual 12 Mega',N'3500 mA',N'6.2 inch',N'Standard',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP0002',N'G11',10001,N'삼성',N'64 Gbyte',N'HDI',N'Dual 64 Mega',N'3500 mA',N'6.2 inch',N'Standard',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP0003',N'G12',10002,N'삼성',N'258 Gbyte',N'HDI',N'Dual 80 Mega',N'4500 mA',N'6.2 inch',N'Standard',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP0004',N'G13',10003,N'삼성',N'516 Gbyte',N'HDI',N'Tripple 64 Mega',N'4500 mA',N'6.8 inch',N'Standard',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP0005',N'G14',10004,N'삼성',N'64 Gbyte',N'HDI',N'Tripple 12 Mega',N'4500 mA',N'6.7 inch',N'Standard',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP0006',N'G15',10005,N'삼성',N'258 Gbyte',N'HDI',N'Tripple 64 Mega',N'4500 mA',N'6.9 inch',N'Standard',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP22120001',N'Note 10',100,N'삼성',N'16 Gbyte',N'HDI',N'Dual 12 Mega',N'3500 mA',N'Standard 1.0 Giga',N'6.2 inch',100,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP23020002',N'Note12',100,N'삼성',N'32 Gbyte',N'BGA',N'Dual 24 Mega',N'4000 mA',N'Standard 15 Giga',N'6.2 inch',100,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Management] ([Management],[Name],[Routing],[Customer],[Memory],[PCB],[Lens],[Battery],[CPU],[Screen],[LotSize],[EventTime],[EventUser]) VALUES (N'HP23020004',N'Note 13',101,N'대우',N'32 Gbyte',N'BGA',N'Dual 24 Mega',N'4000 mA',N'Standard 15 Giga',N'6.2 inch',100,N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[ManagementSpec])
BEGIN
  INSERT INTO dbo.[ManagementSpec] ([Management],[Process],[Spec],[Value],[Min],[Max],[EventTime],[EventUser]) VALUES (N'HP22120001',20,100,N'16',14,18,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[ManagementSpec] ([Management],[Process],[Spec],[Value],[Min],[Max],[EventTime],[EventUser]) VALUES (N'HP22120001',20,101,N'HDI',0,0,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[ManagementSpec] ([Management],[Process],[Spec],[Value],[Min],[Max],[EventTime],[EventUser]) VALUES (N'HP22120001',40,102,N'DUAL',0,0,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[ManagementSpec] ([Management],[Process],[Spec],[Value],[Min],[Max],[EventTime],[EventUser]) VALUES (N'HP22120001',40,103,N'12',11,13,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[ManagementSpec] ([Management],[Process],[Spec],[Value],[Min],[Max],[EventTime],[EventUser]) VALUES (N'HP22120001',60,104,N'3500',3400,4000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[ManagementSpec] ([Management],[Process],[Spec],[Value],[Min],[Max],[EventTime],[EventUser]) VALUES (N'HP22120001',80,105,N'STANDARD',0,0,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[ManagementSpec] ([Management],[Process],[Spec],[Value],[Min],[Max],[EventTime],[EventUser]) VALUES (N'HP22120001',80,106,N'6.2',6.2,6.2,N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[BillOfMaterial])
BEGIN
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',1,1,N'HP22120001',N'HP22120001',0,1,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',2,2,N'HP22120001',N'ASSY0001',70,1,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',3,2,N'HP22120001',N'ASSY0002',70,1,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',4,3,N'ASSY0001',N'XPCB00001',10,1,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',5,3,N'ASSY0001',N'XLENS0002',30,2,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',6,3,N'ASSY0001',N'XLENS0001',30,1,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',7,3,N'ASSY0001',N'XBAT0001',50,1,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[BillOfMaterial] ([Management],[Seq],[Level],[Parents],[Material],[Process],[Qty],[EventTime],[EventUser]) VALUES (N'HP22120001',8,3,N'ASSY0002',N'XCASE0001',70,1,N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Spec])
BEGIN
  INSERT INTO dbo.[Spec] ([Spec],[Name],[Type],[COMBO],[EventTime],[EventUser]) VALUES (100,N'메모리 용량',N'숫자',N'없음',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Spec] ([Spec],[Name],[Type],[COMBO],[EventTime],[EventUser]) VALUES (101,N'PCB 종류',N'선택',N'HDI,SLP',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Spec] ([Spec],[Name],[Type],[COMBO],[EventTime],[EventUser]) VALUES (102,N'렌즈 타입',N'선택',N'ONE,DUAL,TRIPLE,QUAD',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Spec] ([Spec],[Name],[Type],[COMBO],[EventTime],[EventUser]) VALUES (103,N'렌즈 해상도',N'숫자',N'없음',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Spec] ([Spec],[Name],[Type],[COMBO],[EventTime],[EventUser]) VALUES (104,N'배터리 용량',N'숫자',N'없음',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Spec] ([Spec],[Name],[Type],[COMBO],[EventTime],[EventUser]) VALUES (105,N'Display종류',N'선택',N'STANDARD,QUAD,DINAMIC',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Spec] ([Spec],[Name],[Type],[COMBO],[EventTime],[EventUser]) VALUES (106,N'Display Size',N'숫자',N'없음',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Material])
BEGIN
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'ANTE0001',N'ANTENNA',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'BAT0001',N'BATTERY3500',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'BAT0002',N'BATTERY4500',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'CABLE0001',N'CABLE',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'CHAM0001',N'CHAMBER',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'COVER0001',N'COVER',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'DIS0001',N'DISPLAY5.8',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'DIS0004',N'DISPLAY6.8',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'DIS0006',N'DISPLAY7.6',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'FRAME0001',N'FRAME',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'LENS0001',N'LENS12',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'LENS0002',N'LENS64',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'LENS0004',N'LENS108',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'MEM0002',N'MEMORY64',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'MEM0003',N'MEMORY256',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'MOTOR0001',N'MOTOR',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'PA0001',N'STANDARD PANEL',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'PA0002',N'QUAD PANEL',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'PCB0001',N'HDL100',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'PCB0002',N'SLP200',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'SEN0001',N'SENSOR ',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'SPK0001',N'SPEAKER',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'XBAT0001',N'삼성 Note 10 배터리',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'XCASE0001',N'삼성 Note 10 캐이스',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'XLENS0001',N'삼성 Note 10 전면 렌즈',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'XLENS0002',N'삼성 Note 10 후면 렌즈',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'XPCB00001',N'삼성 Note 10 PCB',N'ROH',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'HP22120001',N'삼성 Note 10',N'FERT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'ASSY0001',N'삼성 Note 10 반제품',N'HALB',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Material] ([Material],[Name],[Type],[EventTime],[EventUser]) VALUES (N'ASSY0002',N'삼성 Note 10 반제품2',N'HALB',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[MaterialInventory])
BEGIN
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'ANTE0001',N'정상',6000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'BAT0001',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'BAT0002',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'CABLE0001',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'CHAM0001',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'COVER0001',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'DIS0001',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'DIS0004',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'DIS0006',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'FRAME0001',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'LENS0001',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'LENS0002',N'정상',3000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'LENS0004',N'정상',0,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'MEM0002',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'MEM0003',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'MOTOR0001',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'PA0001',N'정상',3000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'PA0002',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'PCB0001',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'PCB0002',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'SEN0001',N'정상',3000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'SPK0001',N'정상',3000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'XBAT0001',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'XCASE0001',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'XLENS0001',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'XLENS0002',N'정상',2000,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[MaterialInventory] ([WhereHouse],[Material],[Status],[Qty],[EventTime],[EventUser]) VALUES (N'W00',N'XPCB00001',N'정상',1000,N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Routing])
BEGIN
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (100,N'Note10 표준 Routing',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (101,N'Routing 101 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (10000,N'Routing 10000 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (10001,N'Routing 10001 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (10002,N'Routing 10002 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (10003,N'Routing 10003 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (10004,N'Routing 10004 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (10005,N'Routing 10005 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (20000,N'Routing 20000 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (20001,N'Routing 20001 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Routing] ([Routing],[Name],[EventTime],[EventUser]) VALUES (30000,N'Routing 30000 (공정 흐름 미등록)',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[RoutingProcess])
BEGIN
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (101,100,10,N'완료',0,102,0,5,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (102,100,20,N'완료',101,103,101,10,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (103,100,30,N'시작',102,104,0,15,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (104,100,30,N'완료',103,105,0,20,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (105,100,40,N'완료',104,106,103,25,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (106,100,50,N'시작',105,107,0,30,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (107,100,50,N'완료',106,108,0,35,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (108,100,60,N'완료',107,109,106,40,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (109,100,70,N'시작',108,110,0,45,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (110,100,70,N'완료',109,111,0,50,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (111,100,80,N'완료',110,112,109,55,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[RoutingProcess] ([RoutingNo],[Routing],[Process],[Work],[PrevNo],[NextNo],[ReworkNo],[PlanLeadTime],[EventTime],[EventUser]) VALUES (112,100,90,N'완료',111,99999,0,60,N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Factory])
BEGIN
  INSERT INTO dbo.[Factory] ([Factory],[Name],[EventTime],[EventUser]) VALUES (1,N'1공장',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Line])
BEGIN
  INSERT INTO dbo.[Line] ([Line],[Name],[EventTime],[EventUser]) VALUES (11,N'Line 11',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[WhereHouse])
BEGIN
  INSERT INTO dbo.[WhereHouse] ([WhereHouse],[Name],[Type],[Factory],[Line],[EventTime],[EventUser]) VALUES (N'W00',N'통합창고',N'원자재창고',0,0,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[WhereHouse] ([WhereHouse],[Name],[Type],[Factory],[Line],[EventTime],[EventUser]) VALUES (N'W11',N'1공장 Line11 창고',N'현장창고',1,11,N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Machine])
BEGIN
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11120',N'PCB 검사기 #1',1,11,20,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11121',N'기판특성검사 #1',1,11,21,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'LA1001',N'1차 렌즈조립기 1호',1,11,30,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11131',N'렌즈조립2 #1',1,11,31,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11132',N'렌즈조립3 #1',1,11,32,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11133',N'렌즈조립4 #1',1,11,33,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11140',N'렌즈외관검사 #1',1,11,40,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11141',N'렌즈특성검사 #1',1,11,41,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11150',N'배터리조립 #1',1,11,50,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11160',N'배터리 검사기 #1',1,11,60,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11161',N'배터리특성검사 #1',1,11,61,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11170',N'외관조립1 #1',1,11,70,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11171',N'외관조립2 #1',1,11,71,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11172',N'외관조립3 #1',1,11,72,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Machine] ([Machine],[Name],[Factory],[Line],[Process],[CycleType],[Cycle],[StopID],[Status],[EventTime],[EventUser]) VALUES (N'M11180',N'외관검사 #1',1,11,80,N'일',7,0,N'WAIT',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Defect])
BEGIN
  INSERT INTO dbo.[Defect] ([Defect],[Name],[Process],[SortSeq],[EventTime],[EventUser]) VALUES (N'D008',N'렌즈 이물질 존재',40,8,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Defect] ([Defect],[Name],[Process],[SortSeq],[EventTime],[EventUser]) VALUES (N'D009',N'렌즈 두께 이상',40,9,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Defect] ([Defect],[Name],[Process],[SortSeq],[EventTime],[EventUser]) VALUES (N'D010',N'렌즈 개수 이상',40,10,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Defect] ([Defect],[Name],[Process],[SortSeq],[EventTime],[EventUser]) VALUES (N'D011',N'렌즈 직경 이상',40,11,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Defect] ([Defect],[Name],[Process],[SortSeq],[EventTime],[EventUser]) VALUES (N'D012',N'렌즈 화질 이상',40,12,N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Defect] ([Defect],[Name],[Process],[SortSeq],[EventTime],[EventUser]) VALUES (N'D013',N'렌즈 스크레치 존재',40,13,N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Alarm])
BEGIN
  INSERT INTO dbo.[Alarm] ([Alarm],[Name],[EventTime],[EventUser]) VALUES (N'A011',N'배터리 절연 성능 검사',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Code])
BEGIN
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'MaterialMove.Status',1,N'정상',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'MaterialMove.Status',2,N'폐기',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'MaterialMove.Status',3,N'입고',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'MaterialMove.Status',4,N'취소',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'MaterialMove.Status',5,N'소진',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'Machine.StopCode',1,N'설비고장',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'Machine.StopCode',2,N'PM점검',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'Machine.StopCode',3,N'자재대기',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Code] ([KeyID],[Code],[Name],[EventTime],[EventUser]) VALUES (N'Machine.StopCode',4,N'기타',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[Employee])
BEGIN
  INSERT INTO dbo.[Employee] ([Employee],[Name],[Process],[Status],[EventTime],[EventUser]) VALUES (1,N'이승훈',0,N'재직',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Employee] ([Employee],[Name],[Process],[Status],[EventTime],[EventUser]) VALUES (2,N'오희동',0,N'재직',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Employee] ([Employee],[Name],[Process],[Status],[EventTime],[EventUser]) VALUES (3,N'김정연',0,N'재직',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Employee] ([Employee],[Name],[Process],[Status],[EventTime],[EventUser]) VALUES (4,N'홍길동',0,N'재직',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Employee] ([Employee],[Name],[Process],[Status],[EventTime],[EventUser]) VALUES (5,N'정민경',0,N'재직',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Employee] ([Employee],[Name],[Process],[Status],[EventTime],[EventUser]) VALUES (6,N'강서원',0,N'재직',N'2023-02-21 00:00:00',N'SYSTEM')
  INSERT INTO dbo.[Employee] ([Employee],[Name],[Process],[Status],[EventTime],[EventUser]) VALUES (7,N'박민영',0,N'재직',N'2023-02-21 00:00:00',N'SYSTEM')
END
GO
IF NOT EXISTS (SELECT 1 FROM dbo.[InputPlan])
BEGIN
  SET IDENTITY_INSERT dbo.[InputPlan] ON
  INSERT INTO dbo.[InputPlan] ([PlanID],[PlanDate],[Management],[Status],[PlanQty],[ResultQty],[EventTime],[EventUser]) VALUES (1,N'2023-02-21',N'HP22120001',N'계획수립',1000,0,N'2023-02-21 00:00:00',N'SYSTEM')
  SET IDENTITY_INSERT dbo.[InputPlan] OFF
END
GO