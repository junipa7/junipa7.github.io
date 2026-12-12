-- testmes: TESTDB 용 스키마 + 저장프로시저 (원본 MESDB_20230221.sql 에서 변환)
-- 이미 TESTDB 에 테이블이 있으면 실행하지 마세요 (이미 존재 오류 발생)
USE [TESTDB]
GO
GO
/****** Object:  Schema [Design]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE SCHEMA [Design]
GO
/****** Object:  Schema [Equipment]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE SCHEMA [Equipment]
GO
/****** Object:  Schema [Material]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE SCHEMA [Material]
GO
/****** Object:  Schema [Product]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE SCHEMA [Product]
GO
/****** Object:  Schema [Quality]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE SCHEMA [Quality]
GO
/****** Object:  UserDefinedFunction [dbo].[LotSpecJudgment]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	현재 공정의 검사 판정결과를 확인
-- 주의 : FUNCTION은 내부에서 Error가 발생하지 않도록 코딩할것
-- ======================================================================
-- SELECT dbo.LotSpecJudgment('L23010025') 
CREATE FUNCTION [dbo].[LotSpecJudgment]
(
	@Lot as varchar(50)
)
RETURNS char(2)	--FUNCTION에서는 RETURN값을 Varchar Type을 사용하지 말것 -- 실수방지
AS
BEGIN
	DECLARE @Process	smallint
		,@Seq			smallint
		,@Result		varchar(50)

	SELECT TOP 1 @Seq = a.Seq
	FROM dbo.Lot a
		JOIN dbo.RoutingProcess b on b.RoutingNo = a.RoutingNo
		Join dbo.Process c ON c.Process = b.Process AND c.Type = '검사공정'
	WHERE Lot = @Lot

	-- 검사공정이 아니면 바로 OK 
	IF @@ROWCOUNT = 0
		RETURN 'OK'

	--검사공정인대 검사실적이 없으면 에러처리
	IF NOT EXISTS (SELECT * FROM dbo.SpecResult WITH(NOLOCK) WHERE Lot= @Lot AND Seq = @Seq)
		RETURN 'ER'

	--검사결과에 NG가 하나라도 있으면 NG 아니면 OK
	IF EXISTS (SELECT * FROM dbo.SpecResult WITH(NOLOCK)
				WHERE Lot= @Lot AND Seq = @Seq AND Judgment = 'NG')
		RETURN 'NG'

	RETURN 'OK'
END
GO
/****** Object:  Table [dbo].[Alarm]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Alarm](
	[Alarm] [varchar](50) NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Alarm] PRIMARY KEY CLUSTERED 
(
	[Alarm] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BillOfMaterial]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BillOfMaterial](
	[Management] [varchar](50) NOT NULL,
	[Seq] [smallint] NOT NULL,
	[Level] [smallint] NOT NULL,
	[Parents] [varchar](50) NOT NULL,
	[Material] [varchar](50) NOT NULL,
	[Process] [smallint] NOT NULL,
	[Qty] [smallint] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_BillOfMaterial] PRIMARY KEY CLUSTERED 
(
	[Management] ASC,
	[Seq] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Code]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Code](
	[KeyID] [varchar](50) NOT NULL,
	[Code] [smallint] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Code] PRIMARY KEY CLUSTERED 
(
	[KeyID] ASC,
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Defect]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Defect](
	[Defect] [varchar](50) NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Process] [smallint] NULL,
	[SortSeq] [smallint] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Defect] PRIMARY KEY CLUSTERED 
(
	[Defect] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DefectResult]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DefectResult](
	[Lot] [varchar](50) NOT NULL,
	[Seq] [smallint] NOT NULL,
	[Defect] [varchar](50) NOT NULL,
	[Qty] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_DefectResult] PRIMARY KEY CLUSTERED 
(
	[Lot] ASC,
	[Seq] ASC,
	[Defect] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Employee]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Employee](
	[Employee] [smallint] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Process] [smallint] NOT NULL,
	[Status] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Employee] PRIMARY KEY CLUSTERED 
(
	[Employee] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Factory]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Factory](
	[Factory] [smallint] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Factory] PRIMARY KEY CLUSTERED 
(
	[Factory] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[InputPlan]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InputPlan](
	[PlanID] [smallint] IDENTITY(1,1) NOT NULL,
	[PlanDate] [date] NOT NULL,
	[Management] [varchar](50) NOT NULL,
	[Status] [varchar](50) NOT NULL,
	[PlanQty] [int] NOT NULL,
	[ResultQty] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_InputPlan] PRIMARY KEY CLUSTERED 
(
	[PlanID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LastSerial]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LastSerial](
	[YearMonth] [char](6) NOT NULL,
	[SerialType] [varchar](50) NOT NULL,
	[MaxSerial] [smallint] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_LastSerial] PRIMARY KEY CLUSTERED 
(
	[YearMonth] ASC,
	[SerialType] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Line]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Line](
	[Line] [smallint] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Line] PRIMARY KEY CLUSTERED 
(
	[Line] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Lot]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Lot](
	[Lot] [varchar](50) NOT NULL,
	[Seq] [smallint] NOT NULL,
	[Factory] [smallint] NOT NULL,
	[Line] [smallint] NOT NULL,
	[Management] [varchar](50) NOT NULL,
	[PlanID] [smallint] NOT NULL,
	[RoutingNo] [int] NOT NULL,
	[LotStatus] [varchar](50) NOT NULL,
	[StartTime] [datetime] NOT NULL,
	[PlanTime] [datetime] NOT NULL,
	[EndTime] [datetime] NOT NULL,
	[InputQty] [int] NOT NULL,
	[DefectQty] [int] NOT NULL,
	[CurrentQty] [int] NOT NULL,
	[PrevProcessTime] [datetime] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Lot] PRIMARY KEY CLUSTERED 
(
	[Lot] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LotStop]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LotStop](
	[StopID] [int] IDENTITY(1000,1) NOT NULL,
	[Lot] [varchar](50) NOT NULL,
	[Seq] [smallint] NOT NULL,
	[Alarm] [varchar](50) NOT NULL,
	[Status] [varchar](50) NOT NULL,
	[StopTime] [datetime] NOT NULL,
	[StopReason] [varchar](4000) NOT NULL,
	[StopWorker] [varchar](50) NOT NULL,
	[LotStatus] [varchar](50) NOT NULL,
	[ReleaseTime] [datetime] NOT NULL,
	[ReleaseReason] [varchar](4000) NOT NULL,
	[ReleaseWorker] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_StopList] PRIMARY KEY CLUSTERED 
(
	[StopID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Machine]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Machine](
	[Machine] [varchar](50) NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Factory] [smallint] NOT NULL,
	[Line] [smallint] NOT NULL,
	[Process] [smallint] NOT NULL,
	[CycleType] [varchar](50) NOT NULL,
	[Cycle] [smallint] NOT NULL,
	[StopID] [int] NOT NULL,
	[Status] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Machine] PRIMARY KEY CLUSTERED 
(
	[Machine] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MachineLoss]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MachineLoss](
	[SumDate] [date] NOT NULL,
	[Machine] [varchar](50) NOT NULL,
	[Loss] [varchar](50) NOT NULL,
	[LossTime] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_MachineKPI] PRIMARY KEY CLUSTERED 
(
	[SumDate] ASC,
	[Machine] ASC,
	[Loss] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MachineMaterial]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MachineMaterial](
	[HistoryKey] [int] NOT NULL,
	[Seq] [smallint] NOT NULL,
	[Material] [varchar](50) NOT NULL,
	[Qty] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_MachineMaterial] PRIMARY KEY CLUSTERED 
(
	[HistoryKey] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MachinePlan]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MachinePlan](
	[PlanID] [int] IDENTITY(1,1) NOT NULL,
	[Machine] [varchar](50) NOT NULL,
	[StopCode] [varchar](50) NOT NULL,
	[PlanDate] [datetime] NOT NULL,
	[ActionDate] [datetime] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_MachinePlan] PRIMARY KEY CLUSTERED 
(
	[PlanID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MachineStop]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MachineStop](
	[StopID] [int] IDENTITY(1,1) NOT NULL,
	[Machine] [varchar](50) NOT NULL,
	[StopCode] [varchar](50) NOT NULL,
	[Status] [varchar](50) NOT NULL,
	[StopTime] [datetime] NOT NULL,
	[StopReason] [varchar](4000) NOT NULL,
	[StopWorker] [varchar](50) NOT NULL,
	[PrevStatus] [varchar](50) NOT NULL,
	[ReleaseTime] [datetime] NOT NULL,
	[ReleaseReason] [varchar](4000) NOT NULL,
	[ReleaseWorker] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_MachineStop] PRIMARY KEY CLUSTERED 
(
	[StopID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Management]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Management](
	[Management] [varchar](50) NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Routing] [int] NOT NULL,
	[Customer] [varchar](50) NOT NULL,
	[Memory] [varchar](50) NOT NULL,
	[PCB] [varchar](50) NOT NULL,
	[Lens] [varchar](50) NOT NULL,
	[Battery] [varchar](50) NOT NULL,
	[CPU] [varchar](50) NOT NULL,
	[Screen] [varchar](50) NOT NULL,
	[LotSize] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Management] PRIMARY KEY CLUSTERED 
(
	[Management] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ManagementSpec]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ManagementSpec](
	[Management] [varchar](50) NOT NULL,
	[Process] [smallint] NOT NULL,
	[Spec] [smallint] NOT NULL,
	[Value] [varchar](50) NOT NULL,
	[Min] [numeric](10, 3) NOT NULL,
	[Max] [numeric](10, 3) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_ManagementSpec] PRIMARY KEY CLUSTERED 
(
	[Management] ASC,
	[Process] ASC,
	[Spec] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Material]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Material](
	[Material] [varchar](50) NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Type] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Material] PRIMARY KEY CLUSTERED 
(
	[Material] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MaterialInventory]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MaterialInventory](
	[WhereHouse] [varchar](50) NOT NULL,
	[Material] [varchar](50) NOT NULL,
	[Status] [varchar](50) NOT NULL,
	[Qty] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_MaterialInventory] PRIMARY KEY CLUSTERED 
(
	[WhereHouse] ASC,
	[Material] ASC,
	[Status] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MaterialMove]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MaterialMove](
	[MoveID] [int] IDENTITY(1,1) NOT NULL,
	[MoveTime] [datetime] NOT NULL,
	[Material] [varchar](50) NOT NULL,
	[Qty] [varchar](50) NOT NULL,
	[WhereHouse] [varchar](50) NOT NULL,
	[Status] [varchar](50) NOT NULL,
	[MoveHouse] [varchar](50) NOT NULL,
	[MoveStatus] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_MaterialMove] PRIMARY KEY CLUSTERED 
(
	[MoveID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Process]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Process](
	[Process] [smallint] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Work] [varchar](50) NOT NULL,
	[Type] [varchar](50) NOT NULL,
	[MachineFlag] [char](1) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Process] PRIMARY KEY CLUSTERED 
(
	[Process] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ProcessResult]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ProcessResult](
	[Lot] [varchar](50) NOT NULL,
	[Seq] [smallint] NOT NULL,
	[RoutingNo] [int] NOT NULL,
	[Process] [smallint] NOT NULL,
	[RepeatSeq] [smallint] NOT NULL,
	[Work] [varchar](50) NOT NULL,
	[PlanTime] [datetime] NOT NULL,
	[InputTime] [datetime] NOT NULL,
	[FinishTime] [datetime] NOT NULL,
	[InputQty] [int] NOT NULL,
	[DefectQty] [int] NOT NULL,
	[ResultQty] [int] NOT NULL,
	[Machine] [varchar](50) NOT NULL,
	[StopTime] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_LotProcess] PRIMARY KEY CLUSTERED 
(
	[Lot] ASC,
	[Seq] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ProcessResultHistory]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ProcessResultHistory](
	[Event] [varchar](50) NOT NULL,
	[Lot] [varchar](50) NOT NULL,
	[Seq] [smallint] NOT NULL,
	[RoutingNo] [int] NOT NULL,
	[Process] [smallint] NOT NULL,
	[RepeatSeq] [smallint] NOT NULL,
	[Work] [varchar](50) NOT NULL,
	[PlanTime] [datetime] NOT NULL,
	[InputTime] [datetime] NOT NULL,
	[FinishTime] [datetime] NOT NULL,
	[InputQty] [int] NOT NULL,
	[DefectQty] [int] NOT NULL,
	[ResultQty] [int] NOT NULL,
	[Machine] [varchar](50) NOT NULL,
	[StopTime] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [PK_ProcessResultHistory]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE CLUSTERED INDEX [PK_ProcessResultHistory] ON [dbo].[ProcessResultHistory]
(
	[FinishTime] ASC,
	[Lot] ASC,
	[Seq] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Routing]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Routing](
	[Routing] [int] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Routing] PRIMARY KEY CLUSTERED 
(
	[Routing] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RoutingProcess]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RoutingProcess](
	[RoutingNo] [int] NOT NULL,
	[Routing] [int] NOT NULL,
	[Process] [int] NOT NULL,
	[Work] [varchar](50) NOT NULL,
	[PrevNo] [int] NOT NULL,
	[NextNo] [int] NOT NULL,
	[ReworkNo] [int] NOT NULL,
	[PlanLeadTime] [int] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_RoutingProcess] PRIMARY KEY CLUSTERED 
(
	[RoutingNo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Spec]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Spec](
	[Spec] [smallint] NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Type] [varchar](50) NOT NULL,
	[COMBO] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Spec] PRIMARY KEY CLUSTERED 
(
	[Spec] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SpecResult]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SpecResult](
	[Lot] [varchar](50) NOT NULL,
	[Seq] [smallint] NOT NULL,
	[Spec] [smallint] NOT NULL,
	[Result] [varchar](50) NOT NULL,
	[Judgment] [varchar](50) NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_SpecResult] PRIMARY KEY CLUSTERED 
(
	[Lot] ASC,
	[Seq] ASC,
	[Spec] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[UpgradeFiles]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[UpgradeFiles](
	[FileName] [varchar](50) NOT NULL,
	[Version] [smallint] NULL,
	[Data] [varbinary](max) NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_UpgradeFiles] PRIMARY KEY CLUSTERED 
(
	[FileName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[UpgradeHistory]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[UpgradeHistory](
	[HistoryID] [int] IDENTITY(1,1) NOT NULL,
	[FileID] [int] NOT NULL,
	[Version] [smallint] NOT NULL,
	[Data] [varchar](max) NOT NULL,
	[EventDate] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_UpgradeHistory] PRIMARY KEY CLUSTERED 
(
	[HistoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[UpgradeMaster]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[UpgradeMaster](
	[FileName] [varchar](50) NOT NULL,
	[Type] [varchar](50) NOT NULL,
	[FileID] [int] IDENTITY(1,1) NOT NULL,
	[HistoryID] [int] NOT NULL,
	[IsUse] [char](1) NOT NULL,
	[EventDate] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_UpgradeMaster] PRIMARY KEY CLUSTERED 
(
	[FileName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[WhereHouse]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[WhereHouse](
	[WhereHouse] [varchar](50) NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Type] [varchar](50) NOT NULL,
	[Factory] [smallint] NOT NULL,
	[Line] [smallint] NOT NULL,
	[EventTime] [datetime] NOT NULL,
	[EventUser] [varchar](50) NOT NULL,
 CONSTRAINT [PK_WhereHouse] PRIMARY KEY CLUSTERED 
(
	[WhereHouse] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_InputPlan_Plandate_Management]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE NONCLUSTERED INDEX [IX_InputPlan_Plandate_Management] ON [dbo].[InputPlan]
(
	[PlanDate] ASC,
	[Management] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Lot_PlanID]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE NONCLUSTERED INDEX [IX_Lot_PlanID] ON [dbo].[Lot]
(
	[PlanID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_LotStop_Lot_Seq_Status]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE NONCLUSTERED INDEX [IX_LotStop_Lot_Seq_Status] ON [dbo].[LotStop]
(
	[Lot] ASC,
	[Seq] ASC,
	[Status] ASC
)
INCLUDE([StopID]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_ProcessResult_FinishTime_InputTime]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE NONCLUSTERED INDEX [IX_ProcessResult_FinishTime_InputTime] ON [dbo].[ProcessResult]
(
	[FinishTime] ASC,
	[Work] ASC,
	[InputTime] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_ProcessResult_Lot_RoutingSeq_RepeatSeq]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE NONCLUSTERED INDEX [IX_ProcessResult_Lot_RoutingSeq_RepeatSeq] ON [dbo].[ProcessResult]
(
	[Lot] ASC,
	[RoutingNo] ASC,
	[RepeatSeq] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_RoutingProcess_Routing]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE NONCLUSTERED INDEX [IX_RoutingProcess_Routing] ON [dbo].[RoutingProcess]
(
	[Routing] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_WhereHouse_Type_Factory_Line]    Script Date: 2023-02-21 오후 11:43:06 ******/
CREATE NONCLUSTERED INDEX [IX_WhereHouse_Type_Factory_Line] ON [dbo].[WhereHouse]
(
	[Type] ASC,
	[Factory] ASC,
	[Line] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[InputPlan] ADD  CONSTRAINT [DF_InputPlan_EventTime]  DEFAULT (getdate()) FOR [EventTime]
GO
ALTER TABLE [dbo].[InputPlan] ADD  CONSTRAINT [DF_InputPlan_EventUser]  DEFAULT ('SYSTEM') FOR [EventUser]
GO
ALTER TABLE [dbo].[MachineLoss] ADD  CONSTRAINT [DF_MachineKPI_EventTime]  DEFAULT (getdate()) FOR [EventTime]
GO
ALTER TABLE [dbo].[MachineLoss] ADD  CONSTRAINT [DF_MachineKPI_EventUser]  DEFAULT ('SYSTEM') FOR [EventUser]
GO
/****** Object:  StoredProcedure [dbo].[Alarm_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Alarm Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.Alarm_Delete 1000
CREATE PROCEDURE [dbo].[Alarm_Delete](
	@Alarm varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	-- 바로 삭제 실행
	DELETE FROM dbo.Alarm WHERE Alarm = @Alarm
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Alarm_Delete : 삭제 에러 발생[Alarm = %s]', 16, -1, @Alarm)
		return -10
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Alarm_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Alarm Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.Alarm_Save 1000, '불량과다', '2022-12-31', '이승훈' 
CREATE PROCEDURE [dbo].[Alarm_Save](
	@Alarm		varchar(50),
	@Name		varchar(50),
	@EventTime	datetime,
	@EventUser	varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime datetime

	SET @CurrentTime = GETDATE()


	-- 이미 Alarm번호가 있는지 확인하고 찾지 못하면 새로추가한다
	IF EXISTS (SELECT * FROM dbo.Alarm WHERE Alarm = @Alarm)
	begin
		UPDATE dbo.Alarm
		SET [Name] = @Name,
			EventTime = @CurrentTime,
			EventUser = @EventUser
		WHERE Alarm = @Alarm

		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Alarm_Save : 저장 에러 발생[Alarm = %s:%s]', 16, -1, @Alarm, @Name)
			return -10
		end
	end
	ELSE
	begin
		INSERT INTO dbo.Alarm VALUES(@Alarm, @Name, @CurrentTime, @EventUser);

		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Alarm_Save : 저장 에러 발생[Alarm = %s:%s]', 16, -1, @Alarm, @Name)
			return -20
		end
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[BillOfMaterial_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	BillOfMaterial Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.BillOfMaterial_Delete 10
CREATE PROCEDURE [dbo].[BillOfMaterial_Delete](
	@Management varchar(50),
	@Seq smallint
)
AS
BEGIN
	SET NOCOUNT ON

	DELETE
	FROM dbo.BillOfMaterial
	WHERE Management = @Management
	AND	Seq = @Seq
	
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.BillOfMaterial_Delete : 삭제 에러 발생[Management번호 = %s, Seq =%d]', 16, -1, @Management, @Seq)
		return -10
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[BillOfMaterial_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	BillOfMaterial Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.BillOfMaterial_Save 'L23010024', 2, '1001,22;1002,11', GETDATE(), '이승훈' 
CREATE PROCEDURE [dbo].[BillOfMaterial_Save](
	 @Management	varchar(50)
	,@Seq			smallint
	,@Level			smallint
	,@Parents		varchar(50)
	,@Material		varchar(50)
	,@Name			varchar(50)
	,@Type			varchar(50)
	,@Process		smallint
	,@ProcName		varchar(50)
	,@Qty			smallint
	,@EventTime		datetime
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime datetime
	SET @CurrentTime = getdate()
	
	IF EXISTS (SELECT * FROM dbo.BillOfMaterial WHERE Management = @Management AND Seq = @Seq)
		UPDATE dbo.BillOfMaterial
		SET	  Level	= @Level
			, Parents	= @Parents
			, Material	= @Material
			, Process	= @Process
			, Qty		= @Qty
			, EventTime	= @CurrentTime
			, EventUser	= @EventUser
		WHERE Management = @Management
		AND Seq = @Seq
	ELSE
		INSERT INTO dbo.BillOfMaterial VALUES (@Management, @Seq, @Level, @Parents, @Material, @Process, @Qty, @CurrentTime, @EventUser)

	return 0

END


GO
/****** Object:  StoredProcedure [dbo].[BillOfMaterial_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	BillOfMaterial Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.BillOfMaterial_Select 'HP22120001'
CREATE PROCEDURE [dbo].[BillOfMaterial_Select](
	@Management	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	EXEC dbo.Management_Lengthwise @Management

	EXEC dbo.BillOfMaterial_Treeview @Management

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[BillOfMaterial_Treeview]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호를 신규로 생성한다
-- ======================================================================
-- EXEC dbo.BillOfMaterial_Treeview 'HP22120001'
CREATE PROCEDURE [dbo].[BillOfMaterial_Treeview](
	@Management	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON


	SELECT
		 b.Management
		,b.Seq
		,b.Level
		,b.Parents
		,b.Material
		,m.Name
		,m.Type
		,b.Process
		,p.Name as ProcName
		,b.Qty
		,b.EventTime
		,b.EventUser
	FROM dbo.BillOfMaterial b WITH(NOLOCK)
		LEFT JOIN dbo.Process p WITH(NOLOCK) ON p.Process = b.Process
		LEFT JOIN dbo.Material m WITH(NOLOCK) ON m.Material = b.Material
	WHERE Management = @Management
	ORDER BY Level, Seq

END
GO
/****** Object:  StoredProcedure [dbo].[Code_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Code Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.Code_Select 'Process.Type'
-- EXEC dbo.Code_Select 'Ararm.Ararm'
-- EXEC dbo.Code_Select 'Machine.Process', 20
CREATE PROCEDURE [dbo].[Code_Select](
	@Keyid		varchar(50),
	@Parameter	varchar(50) = ''
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @Result varchar(8000)

	IF @Keyid = 'Ararm.Ararm'
	BEGIN
		SET @Result = (SELECT Alarm + ','
						FROM dbo.Alarm WITH(NOLOCK)
						FOR XML PATH(''))
	END
	ELSE IF @Keyid = 'WhereHouse.WhereHouse'
	BEGIN
		SET @Result = (SELECT WhereHouse + ','
						FROM dbo.WhereHouse WITH(NOLOCK)
						FOR XML PATH(''))
	END
	ELSE IF @Keyid = 'Material.Material'
	BEGIN
		SET @Result = (SELECT Material + ','
						FROM dbo.Material WITH(NOLOCK)
						WHERE Type = 'ROH'
						FOR XML PATH(''))
	END
	ELSE IF @Keyid = 'Machine.Machine'
	BEGIN
		SET @Result = (SELECT Machine + ','
						FROM dbo.Machine WITH(NOLOCK)
						FOR XML PATH(''))
	END
	ELSE IF @Keyid = 'Machine.Process'
	BEGIN
		SET @Result = (SELECT Machine + ','
						FROM dbo.Machine WITH(NOLOCK)
						WHERE Process = @Parameter
						FOR XML PATH(''))
	END	ELSE
	BEGIN
		SET @Result = (SELECT [Name] + ','
						FROM dbo.Code WITH(NOLOCK)
						WHERE KeyID = @Keyid
						FOR XML PATH(''))
	END

	SELECT LEFT(@Result, LEN(@Result)-1)

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[DefectResult_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	DefectResult Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.DefectResult_Delete 10
CREATE PROCEDURE [dbo].[DefectResult_Delete](
	@Lot varchar(50),
	@Seq smallint
)
AS
BEGIN
	SET NOCOUNT ON

	DELETE
	FROM dbo.DefectResult
	WHERE Lot = @Lot
	AND	Seq = @Seq
	
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.DefectResult_Delete : 삭제 에러 발생[Lot번호 = %s, Seq =%d]', 16, -1, @Lot, @Seq)
		return -10
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[DefectResult_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	DefectResult Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.DefectResult_Save 'L23010024', 2, '1001,22;1002,11', GETDATE(), '이승훈' 
CREATE PROCEDURE [dbo].[DefectResult_Save](
		@Lot		varchar(50)
      ,@Seq			smallint
      ,@DefectInfo	varchar(8000)
      ,@EventTime	datetime
      ,@EventUser	varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @defectList table(
			Defect			varchar(50),
			Qty				int
			)

	--불량 입력공정이 아니면 공백이 넘어옮
	if @DefectInfo <> ''
	begin

		--문자열 불량정보를 테이블형태로 변환하여 임시테이블로 저장
		INSERT INTO @defectList
		SELECT SUBSTRING(value, 1, CHARINDEX(',', value)-1) AS Defect
			,CAST(SUBSTRING(value, CHARINDEX(',', value) + 1, LEN(value)) as int) AS Qty
		FROM STRING_SPLIT(@DefectInfo, ';') 

		--불량수량이 0이면 저장하지 않음
		INSERT INTO dbo.DefectResult
		SELECT @Lot, @Seq, Defect, Qty, @EventTime, @EventUser
		FROM @DefectList
		WHERE Qty > 0
	end

	return 0

END


GO
/****** Object:  StoredProcedure [dbo].[DefectResult_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	DefectResult Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.DefectResult_Select 'L23010024'
CREATE PROCEDURE [dbo].[DefectResult_Select](
	@Lot	 varchar(50),
	@Seq	smallint
)
AS
BEGIN
	SET NOCOUNT ON

	SELECT *
	FROM dbo.DefectResult WITH(NOLOCK)
	WHERE Lot = @Lot
	AND Seq = @Seq

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[InputPlan_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	InputPlan Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.InputPlan_Delete 10
CREATE PROCEDURE [dbo].[InputPlan_Delete](
	@PlanID		smallint
)
AS
BEGIN
	SET NOCOUNT ON

	DELETE
	FROM dbo.InputPlan
	WHERE PlanID = @PlanID
	
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.InputPlan_Delete : 삭제 에러 발생[PlanID = %d]', 16, -1, @PlanID)
		return -10
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[InputPlan_ResultQty_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Lot가 생성되면 InputPlan Table의 수량을 UPDATE
-- ======================================================================
-- EXEC dbo.InputPlan_ResultQty_Save 1, 100, '2023-01-01 12:00:00','이승훈' 
CREATE PROCEDURE [dbo].[InputPlan_ResultQty_Save](
	@PlanID		smallint,
	@LotQty		int,
	@EventTime	datetime,
	@EventUser	varchar(50) = 'SYSTEM'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE	 @PlanQty	int
			,@ResultQty	int
			,@CheckQty	int
			,@Status	varchar(50)

	SELECT @PlanQty = PlanQty, @ResultQty = ResultQty FROM dbo.InputPlan WITH(NOLOCK) WHERE PlanID = @PlanID
	IF @@ROWCOUNT = 0
	begin
		raiserror('InputPlan_ResultQty_Save : PlanID가 없음[PlanID = %d]', 16, -1, @PlanID)
		return -10
	end

	SET @CheckQty = @PlanQty - @ResultQty
	IF @CheckQty < @LotQty
	begin
		raiserror('InputPlan_ResultQty_Save : Lot수량이 잔량보다 큽니다[%d].', 16, -1, @LotQty)
		return -20
	end

	IF @CheckQty < 1
		SET @Status = '투입완료'
	ELSE IF @ResultQty +  @LotQty  = 0
		SET @Status = '계획수립'
	ELSE
		SET @Status = '투입진행'

	UPDATE dbo.InputPlan
	SET [Status] = @Status,
		ResultQty = ResultQty + @LotQty,
		EventTime = @EventTime,
		EventUser = @EventUser
	WHERE PlanID = @PlanID

	IF @@ROWCOUNT = 0
	begin
		raiserror('InputPlan_ResultQty_Save : UPDATE 에러 발생[PlanID = %d]', 16, -1, @PlanID)
		return -30
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[InputPlan_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	InputPlan Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.InputPlan_Save 0, '2023-01-01','HP22120001', 500, '이승훈' 
CREATE PROCEDURE [dbo].[InputPlan_Save](
	@PlanID		smallint,
	@Plandate	varchar(50),
	@Management varchar(50),
	@Status		varchar(50),
	@PlanQty	int,
	@ResultQty	int,
	@EventTime	datetime,
	@EventUser	varchar(50) = 'SYSTEM'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime datetime
	DECLARE @MngCheck varchar(50)
	DECLARE @CheckQty int

	SET @CurrentTime = GETDATE()

	IF (SELECT COUNT(*) FROM dbo.Management WITH(NOLOCK) WHERE Management = @Management ) = 0 
	begin
		raiserror('InputPlan_Save : 관리번호 지정 오류[Management = %s]', 16, -1, @Management)
		return -10
	end

	--UPDATE를 위하여 Data를 가져오는것은 트랜잭션의 영향을 받아야 하기 때문에 WITH(NOLOCK) 사용금지
	SELECT @MngCheck = Management, @CheckQty=ResultQty FROM dbo.InputPlan WHERE PlanID = @PlanID
	IF @@ROWCOUNT = 0
		INSERT INTO dbo.InputPlan (PlanDate,Management,[Status],PlanQty,ResultQty,EventTime,EventUser)
		VALUES (@Plandate, @Management, '계획수립', @PlanQty, 0, @CurrentTime,@EventUser );  
	else
		UPDATE dbo.InputPlan
		SET PlanQty = @PlanQty,
			[Status] = iif(@CheckQty >= @PlanQty,'생산완료',[Status]),
			EventTime = @CurrentTime,
			EventUser = @EventUser
		WHERE PlanID = @PlanID

	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Save : 저장 에러 발생[PlanID = %d]', 16, -1, @PlanID)
		return -20
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[InputPlan_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	InputPlan Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.InputPlan_Select '2023-01-01', '2023-01-31', ''
-- EXEC dbo.InputPlan_Select '2023-01-01', '2023-01-31', 'HP22120001'
CREATE PROCEDURE [dbo].[InputPlan_Select](
	@Startdate	varchar(50),
	@Enddate varchar(50),
	@Management varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	IF trim(@Management) = ''
		SELECT *
		FROM dbo.InputPlan WITH(NOLOCK)
		WHERE PlanDate between @Startdate and @Enddate
	else
		SELECT *
		FROM dbo.InputPlan WITH(NOLOCK)
		WHERE PlanDate between @Startdate and @Enddate
		AND Management = @Management

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[LastSerial_Create]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	LastSerial Table을 통하여 LOT번호/관리번호등을 생성
-- ======================================================================
/*
DECLARE @x varchar(50)
EXEC dbo.LastSerial_Create 'LOTID', '이승훈' , @x OUT
SELECT @x

DECLARE @x varchar(50)
EXEC dbo.LastSerial_Create 'MANAGEMENTID', '이승훈' , @x OUT
SELECT @x
*/
CREATE PROCEDURE [dbo].[LastSerial_Create](
	@TargetName		varchar(50),
	@EventUser		varchar(50) = 'SYSTEM',
	@Lot			varchar(50) out

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime datetime
	DECLARE @FirstString varchar(50)
	DECLARE @YearMonth varchar(50)
	DECLARE @MaxSerial smallint
	DECLARE @OldSerial smallint

	SET @CurrentTime = GETDATE()
	SET @YearMonth = LEFT(CONVERT(NVARCHAR, @CurrentTime, 112)	,6)

	DECLARE @TranCounter INT;  
    SET @TranCounter = @@TRANCOUNT;  

	IF @TargetName = 'LOTID'
		SET @FirstString = 'L'+ RIGHT(@YearMonth,4)
	else IF @TargetName = 'MANAGEMENTID'
		SET @FirstString = 'HP'+ RIGHT(@YearMonth,4)
	else
		begin
			raiserror('dbo.CreateLastSerial : 잘못된 TargetName[TargetName = %s]', 16, -1, @TargetName)
			return -10
		end
	BEGIN TRY
	IF @TranCounter = 0
		BEGIN TRANSACTION

		-- 이미 사용된 최대 시리얼번호를 찾아온다. WITH(NOLOCK) 사용금지
		SELECT @OldSerial = MaxSerial
		FROM dbo.LastSerial
		WHERE YearMonth = @YearMonth
		AND SerialType = @TargetName
	
		--찾지 못하면 새로추가한다
		IF @@ROWCOUNT = 0
			SET @MaxSerial = 1
		else
			SET @MaxSerial = @OldSerial + 1

		IF @MaxSerial = 1
			INSERT INTO dbo.LastSerial VALUES(@YearMonth, @TargetName, @MaxSerial, @CurrentTime, @EventUser);
		else
			UPDATE dbo.LastSerial
			SET MaxSerial = @MaxSerial,
				EventTime = @CurrentTime,
				EventUser = @EventUser
			WHERE YearMonth = @YearMonth
			AND SerialType = @TargetName
			AND MaxSerial = @OldSerial

		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.CreateLastSerial : 저장 에러 발생[YearMonth = %s, SerialType = %s, MaxSerial = %d]', 16, -1, @YearMonth, @TargetName, @MaxSerial)
			return -20
		end

	IF @TranCounter = 0
		COMMIT TRANSACTION

	SET @Lot = @FirstString + RIGHT('0000'+CAST(@MaxSerial as varchar(50)),4)
	return 0

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT
			@ErrorMessage = ERROR_MESSAGE(),
			@ErrorSeverity = ERROR_SEVERITY(),
			@ErrorState = ERROR_STATE();

	IF @TranCounter = 0
		ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage,
					@ErrorSeverity,
					@ErrorState
					);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[Lot_Create]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	투입계획을 읽어 Lot를 생성한다
-- ======================================================================
-- EXEC dbo.Lot_Create 1, 1, 11, 2, '이승훈' 
CREATE PROCEDURE [dbo].[Lot_Create](
	@PlanID			smallint,
	@Factory		smallint,
	@Line			smallint,
	@MaxLotQty		smallint,		--만들 Lot 갯수
	@EventUser varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @CurrentTime datetime
			,@PlanTime datetime
			,@Management varchar(50)
			,@InputQty int		--투입계획량
			,@ResultQty int		-- 현재의 투입실적
			,@CurrentQty int	--현재의 투입계획대비 투입량
			,@LotSize smallint		-- 1Lot당 투입수량
			,@Routing int
			,@RoutingNo int
			,@LastRoutingNo int
			,@PlanLeadTime	int
			,@MaxLotCount smallint
			,@Return smallint
			,@Lot varchar(50)
			,@LotQty smallint
			,@CurrentProcess varchar(50);
	
	SET @CurrentTime = GETDATE()

    DECLARE @TranCounter INT;  
    SET @TranCounter = @@TRANCOUNT;  

	-- 투입계획에서 관리번호와 투입계획량을 가져온다.
	SELECT @Management = Management, @InputQty = PlanQty, @ResultQty=ResultQty
	FROM dbo.InputPlan WITH(NOLOCK)
	WHERE PlanID= @PlanID
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Create : PlanID 없음[PlanID = %d]', 16, -1, @PlanID)
		return -10
	end

	-- Factory정보가 기준정보에 있는지 검사한다.
	IF (SELECT COUNT(*) FROM dbo.Factory WITH(NOLOCK) WHERE Factory= @Factory) = 0
	begin
		raiserror('dbo.Lot_Create : Factory 없음[Factory = %d]', 16, -1, @Factory)
		return -20
	end

	-- Line정보가 기준정보에 있는지 검사한다.
	IF (SELECT COUNT(*) FROM dbo.Line WITH(NOLOCK) WHERE Line= @Line) = 0
	begin
		raiserror('dbo.Lot_Create : Line 없음[Line = %d]', 16, -1, @Line)
		return -30
	end

	--관리번호정보에서 Routing번호와 1Lot 의 수량정보를 가져온다
	SELECT @Routing = Routing, @LotSize = LotSize FROM dbo.Management WITH(NOLOCK) WHERE Management= @Management
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Create : 관리번호 없음[Management = %d]', 16, -1, @Management)
		return -40
	end

	--Routing 시작번호, 종료번호, 최대 Leadtime을 찾아온다
	SELECT	  @RoutingNo = MIN(RoutingNo)
			, @LastRoutingNo = MAX(RoutingNo)
			, @PlanLeadTime = MAX(PlanLeadTime)
	FROM dbo.RoutingProcess WITH(NOLOCK) WHERE Routing = @Routing
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Create : 1번 Routing 없음[Routing = %d, Seq = 1]', 16, -1, @Routing)
		return -50
	end

	--현재공정을 찾아온다
	SELECT @CurrentProcess = Process
	FROM dbo.RoutingProcess WITH(NOLOCK) WHERE RoutingNo = @RoutingNo

	--투입잔량을 계산한다.
	SET @CurrentQty = @InputQty - @ResultQty
	IF @CurrentQty < 1
	begin
		raiserror('dbo.Lot_Create : PlanID에 투입수량 부족[PlanID = %d, 투입잔량 = %d]]', 16, -1, @PlanID, @CurrentQty)
		return -60
	end

	-- 생성해야할 Lot수를 구한다
	SET @MaxLotCount = ROUND(@CurrentQty / @LotSize,0)
	-- 생성할 Lot수가 파라메타에 지정된 Lot수보다 많으면 지정한 수만큼만 생성한다,
	IF @MaxLotCount > @MaxLotQty
		SET @MaxLotCount = @MaxLotQty

	-- Lot완료계획은 투입시간 Routing의 최대 누적 LeadTime
	SET @PlanTime = DATEADD(minute , @PlanLeadTime , @currenttime)

	BEGIN TRY
	IF @TranCounter = 0
		BEGIN TRANSACTION


	-- Lot를 하나씩 생성한다
	WHILE @MaxLotCount >= 1
	BEGIN  
		-- LotID를 생성
		EXEC @Return = dbo.LastSerial_Create 'LOTID', @EventUser , @Lot OUT
		IF @Return < 0
		begin
			raiserror('dbo.Lot_Create호출시 LOTID 생성오류', 16, -1)
			return -100
		end

		-- 현재투입 잔량과 Lot Size수량을 비교하여 작은수량으로 반영
		IF @MaxLotCount = 1 AND @CurrentQty < @LotSize
			SET @LotQty = @CurrentQty
		ELSE
			SET @LotQty = @LotSize

		--생성된 Lot를 저장한다.
		INSERT INTO dbo.Lot (
							Lot,			Seq,			Factory,		Line,			Management,
							PlanID,			RoutingNo,		LotStatus,		StartTime,		PlanTime,
							EndTime,		InputQty,		DefectQty,		CurrentQty,		PrevProcessTime,
							EventTime,		EventUser)
					VALUES(
							@Lot,			1,				@Factory,		@Line,			@Management,
							@PlanID,		@RoutingNo,		'생성',			@CurrentTime,	@PlanTime,
							0,				@LotQty,		0,				@LotQty,		@CurrentTime,
							@CurrentTime,	@EventUser)
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Lot_Create : Lot 생성중 에러 발생[Lot = %s]', 16, -1, @Lot)
			return -110
		end

		--다음 Lot생성을 위해 Count를 하나 줄이고 현재의 투입계획대비 투입량도 투입된 량만큼 줄임
		SET @MaxLotCount = @MaxLotCount -1
		SET @CurrentQty = @CurrentQty - @LotQty

		
		-- 투입수량을 InputPlan에 반영
		EXEC dbo.InputPlan_ResultQty_Save @PlanID, @LotQty, @CurrentTime, @EventUser

		-- 생산에 필요한 자재를 원자재 창고에서 현장창고로 이동 시킨다.
		--PRINT 'EXEC dbo.Lot_Material_Moving ''' + @Lot + ''', ''생성'', ''%'', ''' + CAST(@CurrentTime as varchar(50)) + ''', ''' + @EventUser +''''
		EXEC dbo.Lot_Material_Moving @Lot, '생성', '%', @CurrentTime, @EventUser
	END 

	IF @TranCounter = 0
		COMMIT TRANSACTION
	return 0

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT
			@ErrorMessage = ERROR_MESSAGE(),
			@ErrorSeverity = ERROR_SEVERITY(),
			@ErrorState = ERROR_STATE();

	IF @TranCounter = 0
		ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage,
					@ErrorSeverity,
					@ErrorState
					);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[Lot_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	InputPlan Table의 투입계획을 삭제 또는 삭제취소
-- ======================================================================
-- EXEC dbo.Lot_Delete 'L23010022', 'DELETE', '이승훈' 
CREATE PROCEDURE [dbo].[Lot_Delete](
	@Lot		varchar(50),
	@Gubun		char(8) = 'DELETE',
	@EventUser	varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @CurrentTime	datetime
			,@PlanID		smallint
			,@LotQty		int
			,@LotStatus		varchar(50)
			,@PrevStatus		varchar(50)

    DECLARE @TranCounter INT;  
    SET @TranCounter = @@TRANCOUNT;  
	
	SET @CurrentTime = GETDATE()
	SET @LotStatus = iif(@Gubun ='DELETE','취소','생성')
	SET @PrevStatus = iif(@Gubun ='DELETE','생성','취소')

	SELECT	 @PlanID = PlanID
			,@LotQty = CurrentQty * iif(@Gubun ='DELETE', -1,1)
	FROM dbo.Lot WITH(NOLOCK)
	WHERE Lot = @Lot
	AND LotStatus = @PrevStatus
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Delete : Lot의 상태가 "생성"이 아님[Lot = %s, Status = 취소]', 16, -1, @Lot)
		return -10
	end


	BEGIN TRY
	IF @TranCounter = 0
		BEGIN TRANSACTION

		UPDATE dbo.Lot
			SET  LotStatus = @LotStatus
				,EndTime = iif(@Gubun ='DELETE',@CurrentTime,0)
				,EventTime = @CurrentTime
				,EventUser = @EventUser
		WHERE Lot = @Lot
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Lot_Delete : Lot상태 UPDATE실패[Lot = %s]', 16, -1, @Lot)
			return -20
		end

		-- 투입수량을 InputPlan에 반영
		EXEC dbo.InputPlan_ResultQty_Save @PlanID, @LotQty, @CurrentTime, @EventUser

		-- 생산에 필요한 자재를 원자재 창고에서 현장창고로 이동 시킨다.
		EXEC dbo.Lot_Material_Moving @Lot, @LotStatus, '%', @CurrentTime, @EventUser
	
	IF @TranCounter = 0
		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT
			@ErrorMessage = ERROR_MESSAGE(),
			@ErrorSeverity = ERROR_SEVERITY(),
			@ErrorState = ERROR_STATE();

	IF @TranCounter = 0
		ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage,
					@ErrorSeverity,
					@ErrorState
					);
		return -999
	END CATCH;
	return 0
END

GO
/****** Object:  StoredProcedure [dbo].[Lot_Info_Lengthwise]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Lot정보를 조회한다
-- ======================================================================
-- EXEC dbo.Lot_Info_Lengthwise 'L23010001'
CREATE PROCEDURE [dbo].[Lot_Info_Lengthwise](
	 @Lot				varchar(50)
	,@CurrentProcess	smallint = 0 OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @RepeatSeq smallint
	DECLARE @Seq smallint
	DECLARE @Routing int
	DECLARE @RoutingNo int
	DECLARE @Work varchar(50)
	DECLARE @Factory varchar(50)
	DECLARE @Line varchar(50)
	DECLARE @Management varchar(50)
	DECLARE @PlanID varchar(50)
	DECLARE @LotStatus varchar(50)

	DECLARE @StartTime datetime
	DECLARE @PlanTime datetime
	DECLARE @EndTime datetime

	DECLARE @InputQty int
	DECLARE @DefectQty int
	DECLARE @CurrentQty int

	DECLARE @Name varchar(50)
	DECLARE @Type varchar(50)
	DECLARE @Judgment varchar(50)

	SELECT	@Seq = Seq
			,@RoutingNo = RoutingNo
			,@Factory = Factory
			,@Line = Line
			,@Management = Management
			,@PlanID = PlanID
			,@LotStatus = LotStatus
			,@StartTime = StartTime
			,@PlanTime = PlanTime
			,@EndTime = EndTime
			,@InputQty = InputQty
			,@DefectQty = DefectQty
			,@CurrentQty = CurrentQty
	FROM dbo.Lot L WITH(NOLOCK)
	WHERE Lot = @Lot

	SELECT @Routing = Routing
	FROM dbo.Management WITH(NOLOCK)
	WHERE Management = @Management

	SELECT	@CurrentProcess = Process
			,@Work = Work
	FROM dbo.RoutingProcess WITH(NOLOCK)
	WHERE RoutingNo = @RoutingNo

	SELECT @RepeatSeq = MAX(RepeatSeq)
	FROM dbo.ProcessResult  WITH(NOLOCK)
	WHERE Lot = @Lot and Process = @CurrentProcess

	SELECT	@Name = [Name]
			,@Type = [Type]
	FROM dbo.Process WITH(NOLOCK) WHERE Process = @CurrentProcess

	SET @Judgment = dbo.LotSpecJudgment(@Lot)

	IF @Seq is NULL SET @Seq = 1
	IF @CurrentProcess is NULL SET @CurrentProcess = 0
	IF @RepeatSeq is NULL SET @RepeatSeq = 1

	IF @RoutingNo = 99999
	begin
		SET @CurrentProcess = 999
		SET @Work = '작업완료'
		SET @Name = '창고'
		SET @Type = '입고'
	end

	SELECT cast(@Factory as varchar(50)) + '공장 '+cast(@Line as varchar(50)) + ' Line' as XXX
	UNION ALL SELECT cast(@Management as varchar(50))
	UNION ALL SELECT cast(@PlanID as varchar(50))
	UNION ALL SELECT cast(@CurrentProcess as varchar(50))
	UNION ALL SELECT @Name
	UNION ALL SELECT cast(@RepeatSeq as varchar(50))
	UNION ALL SELECT @Type
	UNION ALL SELECT @Judgment
	UNION ALL SELECT @Work
	UNION ALL SELECT cast(@Seq as varchar(50))
	UNION ALL SELECT cast(@RoutingNo as varchar(50))
	UNION ALL SELECT @LotStatus
	UNION ALL SELECT CONVERT(varchar(50), @StartTime, 20)
	UNION ALL SELECT CONVERT(varchar(50), @PlanTime, 20)
	UNION ALL SELECT CONVERT(varchar(50), @EndTime, 20)
	UNION ALL SELECT cast(@InputQty as varchar(50))
	UNION ALL SELECT cast(@DefectQty as varchar(50))
	UNION ALL SELECT cast(@CurrentQty as varchar(50))

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Lot_Info_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Lot정보를 조회한다
-- ======================================================================
-- EXEC dbo.Lot_Info_Select 'L23010001'
CREATE PROCEDURE [dbo].[Lot_Info_Select](
	@Lot	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON
		DECLARE @CurrentProcess smallint
				,@Work			varchar(50)

		EXEC dbo.Lot_Info_Lengthwise @Lot, @CurrentProcess OUTPUT


		--SELECT L.Factory, L.Line, L.Management, L.PlanID, L.CurrentProcess, P.name, L.RepeatSeq
		--		, L.LotStatus, L.StartTime, L.PlanTime, L.EndTime, L.InputQty, L.DefectQty, L.CurrentQty
		--FROM dbo.Lot L WITH(NOLOCK)
		--	Join dbo.Process P WITH(NOLOCK) ON P.Process = L.CurrentProcess
		--WHERE Lot = @Lot

		--완료입력일때만 불량을 입력받기 위하여 불량 코드를 출력한다.
		SELECT	  SortSeq as [No]
				, Defect
				, [Name]
				, 0 as Qty
		FROM dbo.Defect WITH(NOLOCK)
		WHERE Process = @CurrentProcess
		ORDER By SortSeq

		--SELECT ROW_NUMBER() OVER(ORDER BY D.SortSeq ASC) as [No], DR.Defect, D.Name, DR.Qty
		--FROM dbo.DefectResult DR
		--	JOIN dbo.Defect D WITH(NOLOCK) ON D.Defect = DR.Defect
		--WHERE DR.Lot = @Lot


		--생산이력이 있는 실적
		SELECT
			  PR.Seq
			, PR.Process
			, P.[Name] as ProcessName
			, PR.RepeatSeq
			, PR.Work
			, PR.Machine
			, M.[Name] as MachineName
			, PR.PlanTime
			, PR.FinishTime
			, PR.InputQty
			, PR.DefectQty
			, PR.ResultQty
		FROM dbo.ProcessResult PR WITH(NOLOCK)
			Join dbo.Process P WITH(NOLOCK) ON P.Process = PR.Process
			LEFT Join dbo.Machine M WITH(NOLOCK) ON M.Machine = PR.Machine
		WHERE PR.Lot = @Lot

		union all

		-- 생산이 진행 예정
		SELECT
			  RP.RoutingNo
			, RP.Process
			, P.Name
			, 1 as RepeatSeq
			, RP.Work
			, '' as Machine
			, '' as MachineName
			, Dateadd(minute, RP.PlanLeadTime
			, L.StartTime) as PlanTime
			, 0 as FinishTime
			, 0 as InputQty
			, 0 as DefectQty
			, 0 as ResultQty
		FROM dbo.Lot L WITH(NOLOCK)
			Join dbo.RoutingProcess RP WITH(NOLOCK) ON RP.RoutingNo >= L.RoutingNo
						AND RP.Routing = (SELECT TOP 1 Routing FROM dbo.Management WITH(NOLOCK)
											WHERE Management = L.Management)
			Join dbo.Process P WITH(NOLOCK) ON P.Process = RP.Process
		WHERE L.Lot = @Lot


	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Lot_Lotout_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Lot를 폐기한다
-- ======================================================================
-- EXEC dbo.Lot_Lotout_Save 'L23010024', GETDATE(), '이승훈'
CREATE PROCEDURE [dbo].[Lot_Lotout_Save](
	@Lot			varchar(50),
	@CurrentTime	datetime,
	@EventUser		varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

		UPDATE dbo.Lot
		SET	LotStatus = 'LOTOUT'
			,EndTime = @CurrentTime
			,DefectQty = InputQty
			,CurrentQty = 0
			,PrevProcessTime = @CurrentTime
			,EventTime = @CurrentTime
			,EventUser = @EventUser
		WHERE Lot= @Lot

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Lot_Machine_Cancel]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	지정된 Lot, 공정의을 완료처리를 취소합니다.
-- ======================================================================
-- EXEC dbo.Lot_Machine_Cancel 'M0001', 10002, '2023-01-01', '이승훈'
CREATE PROCEDURE [dbo].[Lot_Machine_Cancel](
	@Machine		varchar(50),
	@RoutingNo	int,
	@EventTime	datetime,
	@EventUser	varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @PrevWork		varchar(50)
			,@Status		varchar(50)
			,@PrevRoutingNo	int

	SELECT TOP 1 @PrevRoutingNo =  PrevNo FROM dbo.RoutingProcess WITH(NOLOCK) WHERE RoutingNo = @RoutingNo
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Machine_Cancel : Routing 테이블에 해당 RoutingNo(%d)가 없습니다.', 16, -1, @RoutingNo)
		return -10
	end

	--실적취소된 공정의 이전공정의 Work를 읽어옴.
	SELECT @PrevWork = ISNULL(Work, '완료') FROM dbo.RoutingProcess WITH(NOLOCK) WHERE RoutingNo = @PrevRoutingNo


	IF @PrevWork = '완료'
		SET @Status = 'WAIT'
	ELSE IF @PrevWork = '시작'
		SET @Status = 'RUN'

	UPDATE dbo.Machine SET Status = @Status WHERE Machine = @Machine
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Machine_Cancel : 설비상태 갱신에러[Machine = %s, Process = %s]', 16, -1, @Machine, @Status)
		return -40
	end
	return 0

END

GO
/****** Object:  StoredProcedure [dbo].[Lot_Machine_Run]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	지정된 Lot, 공정을 완료입력 처리 합니다.
-- ======================================================================
-- EXEC dbo.Lot_Machine_Run 'M11130', 30, '완료', '2023-01-01', '이승훈'
CREATE PROCEDURE [dbo].[Lot_Machine_Run](
	@Machine			varchar(50),
	@Process			smallint,
	@Work				varchar(50),
	@EventTime			datetime,
	@EventUser			varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @Status		varchar(50)
			,@ChkProcess	smallint

	SELECT @ChkProcess = Process, @Status = [Status] FROM dbo.Machine WITH(NOLOCK) WHERE Machine = @Machine
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Machine_Run : 존재하지 않는 설비코드[Machine = %s]', 16, -1, @Machine)
		return -10
	end

	IF @Status ='STOP'
	begin
		raiserror('dbo.Lot_Machine_Run : 작업할수 없는 설비상태입니다.[Status = %s]', 16, -1, @Status)
		return -20
	end

	IF @Process <> @ChkProcess
	begin
		raiserror('dbo.Lot_Machine_Run : 설비가 작업할수 없는 공정을 지정했습니다.[Process = %d]', 16, -1, @Process)
		return -30
	end

	IF @Work = '완료'
		SET @Status = 'WAIT'
	ELSE IF @Work = '시작'
		SET @Status = 'RUN'

	UPDATE dbo.Machine
	SET [Status] = @Status
	WHERE Machine = @Machine
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Machine_Run : 설비상태 갱신에러[Machine = %s, Status = %s]', 16, -1, @Machine, @Status)
		return -40
	end

	return 0


END

GO
/****** Object:  StoredProcedure [dbo].[Lot_Material_Moving]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	LOT투입시 생산에 필요한 자재를 생산에 필요한 수량만큼
--				원자재 창고에서 현장창고로 이동시킨다.
-- ======================================================================
-- EXEC dbo.Lot_Material_Moving 'L23010001', '정상', '%', '2023-01-01', '이승훈' 
-- EXEC dbo.Lot_Material_Moving 'L23010001', '취소', '%', '2023-01-01', '이승훈' 
-- EXEC dbo.Lot_Material_Moving 'L23010001', '정상', '10', '2023-01-01', '이승훈' 
-- EXEC dbo.Lot_Material_Moving 'L23010001', '취소', '10', '2023-01-01', '이승훈' 
CREATE PROCEDURE [dbo].[Lot_Material_Moving](
	 @Lot			varchar(50)
	,@LotStatus		varchar(50)
	,@Process		varchar(50)
	,@EventTime		datetime
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE	 @TranCounter	int
			,@Management	varchar(50)
			,@Factory		smallint
			,@Line			smallint
			,@Material		varchar(50)
			,@WhereHouse	varchar(50)
			,@MoveHouse		varchar(50)
			,@MoveQty		int;

    SET @TranCounter = @@TRANCOUNT;  

	--Lot 정보에서 관리번호를 가져온다
	SELECT	 @MoveQty		= InputQty
			,@Management	= Management
			,@Factory		= Factory
			,@Line			= Line
	FROM dbo.Lot WITH(NOLOCK)
	WHERE Lot = @Lot
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.InputPlan_Material_Moving : Lot 없음[Lot = %s]', 16, -1, @Lot)
		return -10
	end

	IF @LotStatus = '취소'
	begin
		SELECT TOP 1 @MoveHouse = WhereHouse FROM dbo.WhereHouse WITH(NOLOCK) WHERE Factory = 0 -- '원자재창고'
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.InputPlan_Material_Moving : %d 공장에 지정된 원자재 창고가 없음', 16, -1, @Factory)
			return -20
		end

		SELECT @WhereHouse = WhereHouse FROM dbo.WhereHouse WITH(NOLOCK)
		WHERE [Type] = '현장창고' AND Factory = @Factory AND Line = @Line
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.InputPlan_Material_Moving : %d 공장의 %d 라인에 지정된 현장 창고가 없음', 16, -1, @Factory, @Line)
			return -30
		end
	end
	ELSE
	begin
		SELECT TOP 1 @WhereHouse = WhereHouse FROM dbo.WhereHouse WITH(NOLOCK) WHERE Factory = 0 --'원자재창고'
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.InputPlan_Material_Moving : %d 공장에 지정된 원자재 창고가 없음', 16, -1, @Factory)
			return -20
		end

		SELECT @MoveHouse = WhereHouse FROM dbo.WhereHouse WITH(NOLOCK)
		WHERE [Type] = '현장창고' AND Factory = @Factory AND Line = @Line
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.InputPlan_Material_Moving : %d 공장의 %d 라인에 지정된 현장 창고가 없음', 16, -1, @Factory, @Line)
			return -30
		end
	end

	DECLARE Material_Cursor CURSOR FOR   
		SELECT a.Material, a.Qty * @MoveQty as MoveQty
		FROM dbo.BillOfMaterial a
			JOIN dbo.Material b on b.Material = a.Material AND b.Type = 'ROH'
		WHERE Management = @Management
		AND a.Process Like @Process;  
  
	OPEN Material_Cursor  
  
	FETCH NEXT FROM Material_Cursor INTO @Material, @MoveQty

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION
  
		WHILE @@FETCH_STATUS = 0  
		BEGIN  
			--정상인 상태의 자재만 이동
			EXEC dbo.MaterialMove_Moving @Material, @MoveQty, @WhereHouse, '정상', @MoveHouse, '정상', @EventTime, @EventUser

			FETCH NEXT FROM Material_Cursor INTO @Material, @MoveQty
		END   
		CLOSE Material_Cursor;  
		DEALLOCATE Material_Cursor;

		IF @TranCounter = 0
			COMMIT TRANSACTION
		return 0

	END TRY
	BEGIN CATCH
		Declare @ErrorMessage NVARCHAR(4000);
		Declare @ErrorSeverity INT;
		Declare @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		CLOSE Material_Cursor;  
		DEALLOCATE Material_Cursor;

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[Lot_Process_Cancel]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	지정된 Lot, 공정의을 완료처리를 취소합니다.
-- ======================================================================
-- EXEC dbo.Lot_Process_Cancel 'L23010024', 2, '이승훈'
CREATE PROCEDURE [dbo].[Lot_Process_Cancel](
	@Lot		varchar(50),
	@Seq		smallint,
	@EventUser	varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @CurrentTime	datetime
			,@LotStatus		varchar(50)
			,@Machine		varchar(50)
			,@MachineFlag	char(1)
			,@Process		smallint
			,@RepeatSeq		smallint
			,@Work			varchar(50)
			,@PrevSeq		smallint
			,@PrevRoutingNo	int
			,@DefectQty		int
			,@TranCounter	int
			,@Return		smallint
			,@LeadTime		int;

	SET @CurrentTime = GETDATE();
    SET @TranCounter = @@TRANCOUNT;  

	SET @PrevSeq = @Seq - 1;  

	--Lot 정보에서 관리번호를 가져온다
	SELECT @LotStatus = LotStatus FROM dbo.Lot WITH(NOLOCK) WHERE Lot= @Lot AND Seq = @Seq
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Process_Cancel : Lot 없음[Lot = %s, Seq = %d]', 16, -1, @Lot, @Seq)
		return -10
	end

	--Lot의 상태가  '생성','진행' 인 경우에만 실적처리 할수 있음.
	IF @LotStatus Not In ('생성','진행','종료')
	begin
		raiserror('dbo.Lot_Process_Cancel : Lot를 진행할수 없는 상태[현재상태 = %s]', 16, -1, @LotStatus)
		return -20
	end

	SELECT	  @Process = Process
			, @RepeatSeq = RepeatSeq
			, @PrevRoutingNo = RoutingNo
			, @Machine = Machine
			, @Work = Work
			,@LeadTime = DATEDIFF(SECOND, FinishTime, InputTime)
	FROM dbo.ProcessResult WITH(NOLOCK) WHERE Lot= @Lot AND Seq = @PrevSeq
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Process_Cancel : 취소할 실적 없음[Lot = %s, Seq = %d]', 16, -1, @Lot, @PrevSeq)
		return -30
	end

	SELECT @MachineFlag = MachineFlag FROM dbo.Process WITH(NOLOCK) WHERE Process = @Process
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Process_Cancel : 공정번호 없음[Process = %d]', 16, -1, @Process)
		return -20
	end

	-- 설비 사용공정이 아니면 설비코드를 공백으로 반영
	IF @MachineFlag = 'N'
		SET @Machine = ''

	-- 삭제할 불량수량 Count
	SELECT @DefectQty = ISNULL(-1 * SUM(Qty), 0) FROM dbo.DefectResult 	WHERE Lot= @Lot AND Seq = @PrevSeq

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		IF @Work = '완료'
		begin
			--자재를 소진을 취소한다
			EXEC dbo.Process_Material_Moving @Lot, @PrevSeq, '취소', @CurrentTime, @EventUser

			--재작업이면 추가로 원창에서 자재를 반납한다.
			IF @RepeatSeq > 1
				EXEC dbo.Lot_Material_Moving @Lot, '취소', @Process, @CurrentTime, @EventUser

			--KPI집계를 위하여 RUN시간을 감소반영
			IF @MachineFlag = 'Y'
				EXEC dbo.MachineLoss_Add @Machine,'RUN', @LeadTime, @CurrentTime, @EventUser
		end

		--실적취소에 따른 설비 상태 변경
		IF @MachineFlag = 'Y'
			EXEC dbo.Lot_Machine_Cancel @Machine, @PrevRoutingNo, @CurrentTime, @EventUser

		--불량정보를 삭제 한다
		IF @DefectQty < 0
			EXEC dbo.DefectResult_Delete @Lot, @PrevSeq

		--검사실적을 삭제 한다
		EXEC dbo.SpecResult_Delete @Lot, @PrevSeq

		--공정실적을 삭제 한다
		EXEC dbo.ProcessResult_Delete @Lot, @PrevSeq

		--최초 공정이면 Lot 초기화하고 아니면 이전공정정보로 변경
		EXEC dbo.Lot_Status_Save @Lot, @PrevSeq, @PrevRoutingNo, @DefectQty, @CurrentTime, @EventUser

		IF @TranCounter = 0
			COMMIT TRANSACTION

		return 0

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT
			@ErrorMessage = ERROR_MESSAGE(),
			@ErrorSeverity = ERROR_SEVERITY(),
			@ErrorState = ERROR_STATE();
		
		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;


END

GO
/****** Object:  StoredProcedure [dbo].[Lot_Process_Run]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	지정된 Lot, 공정을 완료입력 처리 합니다.
-- ======================================================================
-- EXEC dbo.Lot_Process_Run 'L23010024', 10004, 'M0001', 0, '1001,0;1002,0;1003,0', '이승훈'
CREATE PROCEDURE [dbo].[Lot_Process_Run](
	@Lot				varchar(50),
	@RoutingNo			int,
	@Machine			varchar(50),
	@DefectQty			int,
	@DefectInfo			varchar(8000),
	@EventUser			varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @CurrentTime	datetime
			,@Process		smallint
			,@Work			varchar(50)
			,@MachineFlag	char(1)
			,@NextRoutingNo	int
			,@ReworkNo		int
			,@NextNo		int
			,@PlanLeadTime	smallint
			,@Seq			smallint
			,@NextSeq		smallint
			,@RepeatSeq		smallint

			,@InputTime		datetime
			,@PlanTime		datetime
			,@CurrentQty	int
			,@LotStatus		varchar(50)

			,@ResultQty		int
			,@Result		varchar(50)
			,@TranCounter	int
			,@LeadTime		int;

	SET @CurrentTime = GETDATE();
    SET @TranCounter = @@TRANCOUNT;

	--PRINT '=======>dbo.Lot_Process_Run 시작됨'

	-- ROUTING에서 실적 처리할 현재 공정 정보를 가져온다
	SELECT	 @Process = Process
			,@Work = Work
			,@NextNo = NextNo
			,@ReworkNo = ReworkNo
			,@PlanLeadTime = PlanleadTime
	FROM dbo.RoutingProcess WITH(NOLOCK)
	WHERE RoutingNo = @RoutingNo
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Process_Run : Routing번호 없음[RoutingNo = %d]', 16, -1, @RoutingNo)
		return -10
	end

	SELECT @MachineFlag = MachineFlag FROM dbo.Process WITH(NOLOCK) WHERE Process = @Process
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Process_Run : 공정번호 없음[Process = %d]', 16, -1, @Process)
		return -20
	end

	-- 설비 사용공정이 아니면 설비코드를 공백으로 반영
	IF @MachineFlag = 'N'
		SET @Machine = ''

	--실적에서 최대 반복홧수를 가져와 1을 증가시킨다.
	SELECT @RepeatSeq = ISNULL(MAX(RepeatSeq)+1, 1)
	FROM dbo.ProcessResult  WITH(NOLOCK)
	WHERE Lot = @Lot and Process = @Process and Work = @Work

	--Lot 정보에서 관리번호를 가져온다
	SELECT	@Seq = Seq
			,@PlanTime = dateadd(minute, @PlanLeadTime, StartTime)
			,@InputTime = PrevProcessTime
			,@LotStatus = LotStatus
			,@CurrentQty = CurrentQty
	FROM dbo.Lot WITH(NOLOCK)
	WHERE Lot= @Lot
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_Process_Run : Lot 없음[Lot = %s]', 16, -1, @Lot)
		return -30
	end

	--Lot의 상태가  '생성','진행' 인 경우에만 실적처리 할수 있음.
	IF @LotStatus Not In ('생성','진행')
	begin
		raiserror('dbo.Lot_Process_Run : Lot를 진행할수 없는 상태[현재상태 = %s]', 16, -1, @LotStatus)
		return -40
	end

	IF @DefectQty > @CurrentQty
	begin
		raiserror('dbo.Lot_Process_Run : 불량수량이 너무 많음[DefectQty = %d]', 16, -1, @DefectQty)
		return -50
	end

	SET @ResultQty = @CurrentQty - @DefectQty

	-- 검사공정의 검사결과를 가쟈온다.(사용자 정의 함수)
	SET @Result = dbo.LotSpecJudgment(@Lot)

	--검사공정인대 검사실적이 없으면 에러처리
	IF @Result = 'ER'
	begin
		raiserror('dbo.Lot_Process_Run : 검사 실적을 먼저 입력하세요[Lot = %s, 공정 = %d]', 16, -1, @Lot, @Process)
		return -60
	end
	--검사결과에 NG 이면 재작업진행 OK이면 정상진행
	ELSE IF @Result = 'NG'
		SET @NextRoutingNo = @ReworkNo
	ELSE
		SET @NextRoutingNo = @NextNo

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		--불량정보를 저장 한다
		EXEC dbo.DefectResult_Save @Lot, @Seq, @DefectInfo, @CurrentTime, @EventUser 

		--공정실적을 저장 한다
		EXEC dbo.ProcessResult_Save	@Lot		,@Seq		,@RoutingNo	,@Process		,@RepeatSeq
									,@Work		,@PlanTime	,@InputTime	,@CurrentTime	,@CurrentQty
									,@DefectQty	,@ResultQty	,@Machine	,0				,@CurrentTime
									,@EventUser

		--설비의 상태를 변환한다.
		IF @MachineFlag = 'Y'
			EXEC dbo.Lot_Machine_Run @Machine, @Process, @Work, @CurrentTime, @EventUser

		IF @Work = '완료'
		begin
			SET @LeadTime = DATEDIFF(SECOND, @InputTime, @CurrentTime)

			--완료작업인 경우에만 자재를 소진한다
			--PRINT 'EXEC dbo.Process_Material_Moving ''' + @Lot + ''',' + CAST(@Seq as varchar(50)) + ', ''소진'', ''' +CONVERT(varchar(50), @CurrentTime, 21)+''', '''+@EventUser+''''
			EXEC dbo.Process_Material_Moving @Lot, @Seq, '소진', @CurrentTime, @EventUser

			--재작업이면 추가로 원창에서 자재를 가져온다.
			IF @Result = 'NG'
				EXEC dbo.Lot_Material_Moving @Lot, '정상', @Process, @CurrentTime, @EventUser

			--KPI집계를 위하여 RUN시간을 추가반영
			IF @MachineFlag = 'Y'
				EXEC dbo.MachineLoss_Add @Machine,'RUN', @LeadTime, @CurrentTime, @EventUser
		end

		-- Lot의 상태를 변경한다.
		IF @ResultQty = 0
			--현재수량이 없으면 Lot를 폐기처리 한다
			 EXEC dbo.Lot_Lotout_Save @Lot, @CurrentTime, @EventUser
		ELSE
		begin
			--Lot의 Seq는 실적처리한 공정 다음을 가리켜야 하기 때문에 1을 증가시킴
			SET @NextSeq = @Seq + 1
			--현재수량이 있으면 Lot정보를 갱신한다.
			EXEC dbo.Lot_Status_Save @Lot, @NextSeq, @NextRoutingNo, @DefectQty, @CurrentTime, @EventUser
		end

		IF @TranCounter = 0
			COMMIT TRANSACTION
	return 0

	END TRY
	BEGIN CATCH
	   DECLARE @ErrorMessage NVARCHAR(4000)
			   ,@ErrorSeverity INT
			   ,@ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;

END

GO
/****** Object:  StoredProcedure [dbo].[Lot_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	투입계획에의해 투입된 Lot를 조회한다
-- ======================================================================
-- EXEC dbo.Lot_Select 1
CREATE PROCEDURE [dbo].[Lot_Select](
	@PlanID	smallint
)
AS
BEGIN
	SET NOCOUNT ON


	SELECT *
	FROM dbo.Lot WITH(NOLOCK)
	WHERE PlanID = @PlanID
	--AND LotStatus <> '취소'


	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Lot_Status_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Lot정보를 조회한다
-- ======================================================================
-- EXEC dbo.Lot_Status_Save 'L23010024',4,10005,22,GETDATE(),'이승훈'
CREATE PROCEDURE [dbo].[Lot_Status_Save](
	@Lot			varchar(50),
	@Seq			smallint,
	@RoutingNo		int,
	@DefectQty		int,
	@CurrentTime	datetime,
	@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @LotStatus varchar(50)
			,@EndTime datetime

	IF @RoutingNo=99999
	begin
		SET @LotStatus = '종료'
		SET @EndTime = @CurrentTime
	end
	ELSE
	begin
		SET @LotStatus = '진행'
		SET @EndTime = 0
	end

	IF @Seq = 0
		-- 최초공정 투입이 취소되면 Lot 초기화
		UPDATE dbo.Lot
		SET	Seq = 1
			,RoutingNo = @RoutingNo
			,LotStatus = '생성'
			,EndTime = 0
			,DefectQty = 0
			,CurrentQty = 0
			,PrevProcessTime = @CurrentTime
			,EventTime = @CurrentTime
			,EventUser = @EventUser
		WHERE Lot= @Lot
	ELSE
	begin
		IF @RoutingNo=99999
		begin
			SET @LotStatus = '종료'
			SET @EndTime = @CurrentTime
		end
		ELSE
		begin
			SET @LotStatus = '진행'
			SET @EndTime = 0
		end

		--현재수량이 없으면 Lot를 폐기처리 한다
		UPDATE dbo.Lot
		SET	Seq = @Seq
			,RoutingNo = @RoutingNo
			,LotStatus = @LotStatus
			,EndTime = @EndTime
			,DefectQty = DefectQty + @DefectQty
			,CurrentQty = CurrentQty - @DefectQty
			,PrevProcessTime = @CurrentTime
			,EventTime = @CurrentTime
			,EventUser = @EventUser
		WHERE Lot= @Lot
	end

	return 0
END

GO
/****** Object:  StoredProcedure [dbo].[LotStop_Release]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Lot를 중지를 해제 시켜 StopList Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.LotStop_Release 1001,'해제테스트','이승훈' 
CREATE PROCEDURE [dbo].[LotStop_Release](
	 @StopID		int
	,@ReleaseReason	varchar(4000)
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @CurrentTime	datetime
			,@TranCounter	int
			,@Cnt			int
			,@Lot			varchar(50)
			,@PrevLotStatus varchar(50)

	SET @CurrentTime = GETDATE();
    SET @TranCounter = @@TRANCOUNT;  

	SELECT @Lot = Lot, @PrevLotStatus = LotStatus FROM dbo.LotStop WITH(NOLOCK) WHERE StopID = @StopID AND Status = '중지'
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.LotStopiet_Release : 중지중인 Data가 없습니다.[StopID = %d]', 16, -1, @StopID)
		return -10
	end

	BEGIN TRY
	IF @TranCounter = 0
		BEGIN TRANSACTION

		UPDATE dbo.LotStop
		SET Status = '해제'
			,ReleaseTime = @CurrentTime
			,ReleaseReason = @ReleaseReason
			,ReleaseWorker = @EventUser
			,EventTime = @CurrentTime
			,EventUser = @EventUser
		WHERE StopID = @StopID

		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.LotStopiet_Release : 저장 에러 발생[StopID = %d]', 16, -1, @StopID)
			return -100
		end

		UPDATE dbo.Lot
		SET LotStatus = @PrevLotStatus
		WHERE Lot = @Lot
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.LotStopiet_Release : Lot상태변경 에러 발생[Lot = %s]', 16, -1, @Lot)
			return -110
		end


		IF @TranCounter = 0
			COMMIT TRANSACTION

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[LotStop_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	LotStop Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.LotStop_Select 'L23010025'
CREATE PROCEDURE [dbo].[LotStop_Select](
	@Lot	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON
	DECLARE @CurrentProcess smallint

	EXEC dbo.Lot_Info_Lengthwise @Lot, @CurrentProcess OUTPUT

	SELECT
		s.StopID
		,s.Lot
		,s.Seq
		,s.Alarm
		,a.[Name]
		,s.[Status]
		,s.StopTime
		,s.StopReason
		,s.StopWorker
		,s.ReleaseTime
		,s.ReleaseReason
		,s.ReleaseWorker
		,s.EventTime
		,s.EventUser
	FROM dbo.LotStop s WITH(NOLOCK)
		LEFT JOIN Alarm a WITH(NOLOCK) ON a.Alarm = s.Alarm
	WHERE s.Lot = @Lot
	

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[LotStop_Stop]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Lot를 중지시켜 StopList Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.LotStop_Stop 'L23010025', 13, 1000,'중지테스트','이승훈' 
CREATE PROCEDURE [dbo].[LotStop_Stop](
	 @Lot			varchar(50)
	,@Seq			smallint
	,@Alarm			varchar(50)
	,@StopReason	varchar(4000)
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @CurrentTime	datetime
			,@TranCounter	int
			,@Cnt			int
			,@LotStatus		varchar(50)

	SET @CurrentTime = GETDATE();
    SET @TranCounter = @@TRANCOUNT;  

	SELECT @LotStatus = LotStatus FROM dbo.Lot WITH(NOLOCK) WHERE Lot = @Lot
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Lot_StopList_Stop : Lot 지정이 잘못되었습니다.[Lot = %s]', 16, -1, @Lot)
		return -10
	end

	IF @LotStatus NOT IN ('생성','진행')
	begin
		raiserror('dbo.Lot_StopList_Stop : Lot가 중지할수 있는 상태가 아닙니다.[상태 = %s]', 16, -1, @LotStatus)
		return -20
	end

	IF NOT EXISTS (SELECT * FROM dbo.Alarm WITH(NOLOCK) WHERE Alarm = @Alarm)
	begin
		raiserror('dbo.Lot_StopList_Stop : 알람코드 지정이 잘못되었습니다.[Alarm = %s]', 16, -1, @Alarm)
		return -30
	end

	SET @Cnt = LEN(@StopReason) 
	IF @Cnt < 5
	begin
		raiserror('dbo.Lot_StopList_Stop : 중지사유는 5글자 이상지정해야 합니다.[글자수 = %d]', 16, -1, @Cnt)
		return -20
	end
	
	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		INSERT INTO dbo.LotStop (Lot,	Seq,	Alarm,	Status,	StopTime,	StopReason,	StopWorker,
				LotStatus	,ReleaseTime,	ReleaseReason,	 ReleaseWorker,	EventTime,	EventUser)  
		VALUES (@Lot, @Seq, @Alarm, '중지', @CurrentTime, @StopReason, @EventUser,
				@LotStatus, 0, '',  '', @CurrentTime, @EventUser);  

		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Lot_StopList_Stop : 저장 에러 발생[Lot = %s, Seq = %d, Alarm = %s]', 16, -1, @Lot,@Seq,@Alarm)
			return -100
		end

		UPDATE dbo.Lot
		SET LotStatus = '중지'
		WHERE Lot = @Lot
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Lot_StopList_Stop : Lot상태변경 에러 발생[Lot = %s]', 16, -1, @Lot)
			return -110
		end

		IF @TranCounter = 0
			COMMIT TRANSACTION
		return 0

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[Machine_Lengthwise]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Machine정보를 조회한다
-- ======================================================================
-- EXEC dbo.Machine_Select_Lengthwise 'M0001'
CREATE PROCEDURE [dbo].[Machine_Lengthwise](
	@Machine	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @Name			varchar(50)
			,@Factory		varchar(50)
			,@Line			varchar(50)
			,@Process		varchar(50)
			,@ProcessName	varchar(50)
			,@CycleType		varchar(50)
			,@Cycle			varchar(50)
			,@StopID		varchar(50)
			,@Status		varchar(50)
			,@EventTime		varchar(50)
			,@EventUser		varchar(50);

	SELECT	 @Name = [Name]
			,@Factory = CAST(Factory as varchar(50))
			,@Line = CAST(Line as varchar(50))
			,@Process = CAST(Process as varchar(50))
			,@CycleType = CycleType
			,@Cycle = CAST(Cycle as varchar(50))
			,@StopID = CAST(StopID as varchar(50))
			,@Status = [Status]
			,@EventTime = CONVERT(varchar(50), EventTime, 23)
			,@EventUser = EventUser
	FROM dbo.Machine WITH(NOLOCK)
	WHERE Machine = @Machine

	SELECT	@ProcessName = Name FROM dbo.Process  WITH(NOLOCK) WHERE Process = @Process


	SELECT @Factory + '공장 ' + @Line +' Line' as XXXX
	UNION ALL SELECT @Name
	UNION ALL SELECT @Process
	UNION ALL SELECT @ProcessName
	UNION ALL SELECT @Cycle + ' ' + @CycleType
	UNION ALL SELECT @StopID
	UNION ALL SELECT @Status
	UNION ALL SELECT @EventTime
	UNION ALL SELECT @EventUser

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[MachineLoss_Add]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	MachineLoss Table에 Data를 추가한다
-- ======================================================================
-- EXEC dbo.MachineLoss_Add 'M0001','RUN', 10, '2023-01-01', '이승훈' 
CREATE PROCEDURE [dbo].[MachineLoss_Add](
	 @Machine	varchar(50)
	,@Loss		varchar(50)
	,@LossTime	int
	,@EventTime	datetime
	,@EventUser	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @SumDate		date

	SET @SumDate =  CAST(@EventTime as date)

	IF NOT EXISTS (SELECT * FROM dbo.Code WITH(NOLOCK) WHERE KeyID = 'MachineLoss.Loss' AND Name = @Loss)
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.MachineLoss_Add : Code테이블에 정의되지 않응 Loss(%s)입니다.', 16, -1, @Loss)
		return -10
	end


	UPDATE dbo.MachineLoss
	SET 
		LossTime = LossTime + @LossTime,	-- 기존시간에 추가된 시간을 더해준다
		EventTime = @EventTime,
		EventUser = @EventUser
	WHERE SumDate = @SumDate 
	AND Machine = @Machine
	AND Loss = @Loss

	IF @@ROWCOUNT = 0
		INSERT INTO dbo.MachineLoss VALUES(
				@SumDate	,@Machine	,@Loss	,@LossTime	,@EventTime	,@EventUser)


	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[MachineLoss_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	MachineLoss Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.MachineLoss_Save 5
CREATE PROCEDURE [dbo].[MachineLoss_Save](
       @DayCount	smallint
)
AS
BEGIN
	SET NOCOUNT ON

    DECLARE  @SumDate		datetime
			,@TranCounter	int;

	SET @SumDate = GETDATE() - @DayCount
    SET @TranCounter = @@TRANCOUNT;  

	CREATE TABLE #Imsi (
		[SumDate] [date] NOT NULL,
		[Machine] [varchar](50) NOT NULL,
		[Loss] [varchar](50) NOT NULL,
		[LossTime] [int] NOT NULL,
		[EventTime] [datetime] NOT NULL,
		[EventUser] [varchar](50) NOT NULL,
	 ) 
	-- 생산실적에서 RUN시간을 집계 한다
	INSERT INTO #Imsi
	SELECT CAST(FinishTime as date) as SumDate
		,Machine
		,N'RUN' as Loss
		,SUM(DATEDIFF(SECOND, InputTime, FinishTime)-StopTime) as LossTime
		,GETDATE() as EventTime
		,'SYSTEM' as EventUser
	FROM dbo.ProcessResult WITH(NOLOCK)
	WHERE FinishTime > @SumDate
	GROUP BY CAST(FinishTime as date), Machine

	--설비중지 이력에서 유실시간을 집계 한다.
	INSERT INTO #Imsi
	SELECT CAST(ReleaseTime as date) as SumDate
		,Machine
		,StopCode as Loss
		,SUM(DATEDIFF(SECOND, StopTime, ReleaseTime)) as LossTime
		,GETDATE() as EventTime
		,'SYSTEM' as EventUser
	FROM dbo.MachineStop WITH(NOLOCK)
	WHERE ReleaseTime > @SumDate
	GROUP BY CAST(ReleaseTime as date), Machine, StopCode

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		INSERT INTO dbo.MachineLoss
		SELECT a.*
		FROM #Imsi a
			LEFT JOIN dbo.MachineLoss b ON b.SumDate = a.SumDate AND b.Machine = a.Machine AND b.Loss = a.Loss
		WHERE b.SumDate is NULL


		UPDATE a
		SET LossTime = b.LossTime
			,EventTime = b.EventTime
			,EventUser = b.EventUser
		FROM dbo.MachineLoss a
			JOIN #Imsi b ON b.SumDate = a.SumDate AND b.Machine = a.Machine AND b.Loss = a.Loss

		DROP TABLE #Imsi

		IF @TranCounter = 0
			COMMIT TRANSACTION
		return 0

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

	IF @TranCounter = 0
		ROLLBACK TRANSACTION

		DROP TABLE #Imsi

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[MachineStop_Release]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Machine를 중지를 해제 시켜 StopList Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.MachineStop_Release 1001,'해제테스트','이승훈' 
CREATE PROCEDURE [dbo].[MachineStop_Release](
	 @StopID		int
	,@ReleaseReason	varchar(4000)
	,@EventUser		varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE	  @CurrentTime	datetime
			, @TranCounter	int  
			, @Cnt			int
			, @Machine		varchar(50)
			, @StopCode		varchar(50)
			, @PrevStatus	varchar(50)
			, @LeadTime		int;

	SET @CurrentTime = GETDATE();
    SET @TranCounter = @@TRANCOUNT;  

	SELECT	  @Machine = Machine
			, @StopCode = StopCode
			, @PrevStatus = PrevStatus
			, @LeadTime = DATEDIFF(SECOND, StopTime, @CurrentTime)
	FROM dbo.MachineStop WITH(NOLOCK)
	WHERE StopID = @StopID
	AND Status = 'STOP';
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.MachineStop_Release : 중지중인 Data가 없습니다.[StopID = %d]', 16, -1, @StopID)
		return -10
	end

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		UPDATE dbo.MachineStop
		SET Status = 'RELEASE'
			,ReleaseTime = @CurrentTime
			,ReleaseReason = @ReleaseReason
			,ReleaseWorker = @EventUser
			,EventTime = @CurrentTime
			,EventUser = @EventUser
		WHERE StopID = @StopID

		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.MachineStop_Release : 저장 에러 발생[StopID = %d]', 16, -1, @StopID)
			return -100
		end

		UPDATE dbo.Machine
		SET Status = @PrevStatus
			,StopID = 0
		WHERE Machine = @Machine
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.MachineStop_Release : Machine상태변경 에러 발생[Machine = %s]', 16, -1, @Machine)
			return -110
		end

		--KPI집계를 위하여 STOP시간을 추가반영
		--PRINT '---> EXEC dbo.MachineLoss_Add ''' + @Machine +''', '''+ @StopCode +''', '+ @LeadTime +', '''+ CONVERT(varchar(50), @CurrentTime, 21) +''', '''+ @EventUser+''''
		EXEC dbo.MachineLoss_Add @Machine, @StopCode, @LeadTime, @CurrentTime, @EventUser

		IF @TranCounter = 0
			COMMIT TRANSACTION

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[MachineStop_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	MachineStop Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.MachineStop_Select 'M0001'
CREATE PROCEDURE [dbo].[MachineStop_Select](
	@Machine	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	EXEC dbo.Machine_Lengthwise @Machine

	SELECT *
	FROM dbo.MachineStop s WITH(NOLOCK)
		--LEFT JOIN Alarm a WITH(NOLOCK) ON a.Alarm = s.Alarm
	WHERE s.Machine = @Machine
	

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[MachineStop_Stop]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Machine를 중지시켜 StopList Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.MachineStop_Stop 'M0001', '설비고장', '중지테스트','이승훈' 
CREATE PROCEDURE [dbo].[MachineStop_Stop](
	 @Machine		varchar(50)
	,@StopCode		varchar(50)
	,@StopReason	varchar(4000)
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE	 @CurrentTime	datetime
			,@TranCounter	int
			,@StopID		int
			,@PrevStatus	varchar(50)
			,@Cnt			smallint;

	SET @CurrentTime = GETDATE();
    SET @TranCounter = @@TRANCOUNT;

	SELECT @PrevStatus = [Status], @StopID = StopID FROM dbo.Machine WITH(NOLOCK) WHERE Machine = @Machine
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.MachineStop_Stop : Machine 지정이 잘못되었습니다.[Machine = %s]', 16, -1, @Machine)
		return -10
	end

	IF @PrevStatus = 'STOP'
	begin
		raiserror('dbo.MachineStop_Stop : 설비가 이미 중지되어 있습니다.[상태 = %s]', 16, -1, @PrevStatus)
		return -20
	end

	SET @Cnt = LEN(@StopReason) 
	IF @Cnt < 5
	begin
		raiserror('dbo.MachineStop_Stop : 중지사유는 5글자 이상지정해야 합니다.[글자수 = %d]', 16, -1, @Cnt)
		return -30
	end
	
	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		INSERT INTO dbo.MachineStop
					(Machine,	StopCode,		[Status],		StopTime,		StopReason,		StopWorker,
					PrevStatus,	ReleaseTime,	ReleaseReason,	ReleaseWorker,	EventTime,		EventUser)  
			VALUES (@Machine,	@StopCode,		'STOP',			@CurrentTime,	@StopReason,	@EventUser,
					@PrevStatus,0,				'',				'',				@CurrentTime,	@EventUser);  
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.MachineStop_Stop : 저장 에러 발생[Machine = %s, StopCode = %s, Status = %s]', 16, -1, @Machine,@StopCode,@PrevStatus)
			return -100
		end

		UPDATE dbo.Machine
		SET Status = 'STOP'
			,StopID = @@IDENTITY
		WHERE Machine = @Machine
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.MachineStop_Stop : Machine상태변경 에러 발생[Machine = %s]', 16, -1, @Machine)
			return -110
		end

		IF @TranCounter = 0
			COMMIT TRANSACTION

		return 0

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[Management_AllSelect]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호를 신규로 생성한다
-- ======================================================================
-- EXEC dbo.Management_Select 'HP22120001'
CREATE PROCEDURE [dbo].[Management_AllSelect](
	@Management	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	EXEC dbo.Management_Lengthwise @Management

	SELECT m.Process, m.Spec, s.Name, s.Type, m.value, m.Min, m.Max, m.EventTime, m.EventUser
	FROM dbo.ManagementSpec m WITH(NOLOCK)
		JOIN dbo.Spec s WITH(NOLOCK) ON s.Spec = m.Spec
	WHERE m.Management = @Management

	--EXEC dbo.BillOfMaterial_Treeview @Management
END
GO
/****** Object:  StoredProcedure [dbo].[Management_Create]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호를 신규로 생성한다
-- ======================================================================
-- EXEC dbo.Management_Create 1, 1, 11, 2, '이승훈' 
CREATE PROCEDURE [dbo].[Management_Create](
	@Product	varchar(50),
	@Routing	int,
	@Customer	varchar(50),
	@Memory		varchar(50),
	@PCB		varchar(50),
	@Lens		varchar(50),
	@Battery	varchar(50),
	@CPU		varchar(50),
	@Screen		varchar(50),
	@LotSize	smallint,
	@EventTime	datetime,
	@EventUser	varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @TranCounter	int
			,@Management	varchar(50)
			,@Return smallint
	
    SET @TranCounter = @@TRANCOUNT;  

	-- 관리번호를 생성
	EXEC @Return = dbo.LastSerial_Create 'MANAGEMENTID', @EventUser , @Management OUT
	IF @Return < 0
	begin
		raiserror('dbo.Management_Create : dbo.LastSerial_Create 호출시 관리번호 생성오류', 16, -1)
		return -100
	end

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		--생성된 Lot를 저장한다.
		INSERT INTO dbo.Management
					( Management,	Name,		Routing,	Customer,	Memory
					, PCB,			Lens,		Battery,	CPU,		Screen
					, LotSize,		EventTime,	EventUser)
			VALUES(	  @Management,	@Product,	@Routing,	@Customer,	@Memory
					, @PCB,			@Lens,		@Battery,	@CPU,		@Screen
					, @LotSize,		@EventTime,	@EventUser)
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Management_Create : 관리번호 저장중 에러 발생[Management = %s]', 16, -1, @Management)
			return -110
		end

		--자재코드를 저장.
		INSERT INTO dbo.Material (Material,	[Name],	[Type],	EventTime,	EventUser)
					VALUES(@Management,	@Product,	'FERT',	@EventTime,	@EventUser)
		IF @@ROWCOUNT = 0
		begin
			raiserror('dbo.Management_Create : 자재코드를 저장중 에러 발생[Material = %s]', 16, -1, @Management)
			return -120
		end

		IF @TranCounter = 0
			COMMIT TRANSACTION
		return 0

	END TRY
	BEGIN CATCH
		DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[Management_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Management Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.Management_Delete 10
CREATE PROCEDURE [dbo].[Management_Delete](
	@Management varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	IF EXISTS (SELECT * FROM dbo.ManagementSpec WITH(NOLOCK) WHERE Management = @Management)
	begin
		raiserror('dbo.Management_Delete : dbo.ManagementSpec에 사양정보가 존재하기 때문에 삭제 불가[Management = %s]', 16, -1, @Management)
		return -10
	end

	IF EXISTS (SELECT * FROM dbo.BillOfMaterial WITH(NOLOCK) WHERE Management = @Management)
	begin
		raiserror('dbo.Management_Delete : dbo.BillOfMaterial에 BOM정보가 존재하기 때문에 삭제 불가[Management = %s]', 16, -1, @Management)
		return -20
	end

	DELETE
	FROM dbo.Management
	WHERE Management = @Management
	
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Management_Delete : 삭제 에러 발생[Management = %d]', 16, -1, @Management)
		return -30
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Management_Lengthwise]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Management정보를 조회한다
-- ======================================================================
-- EXEC dbo.Management_Lengthwise 'HP22120001'
CREATE PROCEDURE [dbo].[Management_Lengthwise](
	 @Management	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @Name		varchar(50)
			,@Routing	int
			,@Customer	varchar(50)
			,@Memory	varchar(50)
			,@PCB		varchar(50)
			,@Lens		varchar(50)
			,@Battery	varchar(50)
			,@CPU		varchar(50)
			,@Screen	varchar(50)
			,@LotSize	varchar(50)
			,@EventTime	datetime
			,@EventUser	varchar(50)









	SELECT	 @Name		= Name
			,@Routing	= Routing
			,@Customer	= Customer
			,@Memory	= Memory
			,@PCB		= PCB
			,@Lens		= Lens
			,@Battery	= Battery
			,@CPU		= CPU
			,@Screen	= Screen
			,@LotSize	= LotSize
			,@EventTime	= EventTime
			,@EventUser	= EventUser
	FROM dbo.Management WITH(NOLOCK)
	WHERE Management = @Management


	SELECT @Management as Management
	UNION ALL SELECT @Name
	UNION ALL SELECT cast(@Routing as varchar(50))
	UNION ALL SELECT @Customer
	UNION ALL SELECT @Memory
	UNION ALL SELECT @PCB
	UNION ALL SELECT @Lens
	UNION ALL SELECT @Battery
	UNION ALL SELECT @CPU
	UNION ALL SELECT @Screen
	UNION ALL SELECT cast(@LotSize as varchar(50))
	UNION ALL SELECT CONVERT(varchar(50), @EventTime, 20)
	UNION ALL SELECT @EventUser

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Management_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Management Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.Management_Save 10,'투입','시작/완료','작업공정', 'N', '이승훈' 
CREATE PROCEDURE [dbo].[Management_Save](
	@Management varchar(50),
	@Name varchar(50),
	@Routing int,
	@Customer varchar(50),
	@Memory varchar(50),
	@PCB varchar(50),
	@Lens varchar(50),
	@Battery varchar(50),
	@CPU varchar(50),
	@Screen varchar(50),
	@LotSize smallint,
	@EventTime as datetime,	--Sheet에서 전달 받기는 하지만 사용하지 않음.
	@EventUser varchar(50) = 'SYSTEM'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime datetime
	SET @CurrentTime = GETDATE()

	--SELECT Code FROM dbo.Code WHERE keyID = 'Management.Work' AND [name] = @Work
	--IF @@ROWCOUNT = 0
	--begin
	--	raiserror('dbo.Management_Save : Work 지정 오류[Work = %s]', 16, -1, @Work)
	--	return -10
	--end

	--SELECT Code FROM dbo.Code WHERE keyID = 'Management.Type' AND [name] = @Type
	--IF @@ROWCOUNT = 0
	--begin
	--	raiserror('dbo.Management_Save : Type 지정 오류[Type = %s]', 16, -1, @Type)
	--	return -20
	--end

	IF @Name = ''
	begin
		raiserror('dbo.Management_Create : 제품명이 지정 않됨.[Product = %s]', 16, -1, @Name)
		return -10
	end

	-- Routing번호가 존재하는지 검사
	IF NOT EXISTS(SELECT * FROM dbo.Routing WITH(NOLOCK) WHERE Routing= @Routing)
	begin
		raiserror('dbo.Management_Create : ROUTING번호 없음[Routing = %d]', 16, -1, @Routing)
		return -20
	end

	IF @Customer = ''
	begin
		raiserror('dbo.Management_Create : 고객명을 공백으로 지정할수 없습니다.', 16, -1)
		return -30
	end

	IF @LotSize > 1000
	begin
		raiserror('dbo.Management_Create : Lot Size는 1000 이하로 지정해야 합니다.[LotSize = %d]', 16, -1, @LotSize)
		return -40
	end

	-- 이미 Management번호가 있는지 확인, 찾지 못하면 새로추가한다
	IF NOT EXISTS (SELECT * FROM dbo.Management WHERE Management = @Management)
		EXEC dbo.Management_Create @Name, @Routing, @Customer, @Memory, @PCB, @Lens, @Battery, @CPU, @Screen, @LotSize, @EventTime, @EventUser
	else
		UPDATE dbo.Management
		SET [Name] = @Name,
			Routing = @Routing,
			Customer = @Customer,
			Memory = @Memory,
			PCB = @PCB,
			Lens = @Lens,
			Battery = @Battery,
			CPU = @CPU,
			Screen = @Screen,
			LotSize = @LotSize,
			EventTime = @CurrentTime,
			EventUser = @EventUser
		WHERE Management = @Management

	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Management_Save : 저장 에러 발생[Management = %s]', 16, -1, @Management)
		return -30
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Management_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Management Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.Management_Select '전체'
-- EXEC dbo.Management_Select 'HP22120001'
CREATE PROCEDURE [dbo].[Management_Select](
	@Management	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	IF @Management = '전체'
		SELECT *
		FROM dbo.Management WITH(NOLOCK)
	else
		SELECT *
		FROM dbo.Management WITH(NOLOCK)
		WHERE Management = @Management


	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[ManagementSpec_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ManagementSpec Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.ManagementSpec_Delete 'HP22120001', 10, 199
CREATE PROCEDURE [dbo].[ManagementSpec_Delete](
	@Management varchar(50),
	@Process smallint,
	@Spec smallint
)
AS
BEGIN
	SET NOCOUNT ON

	DELETE
	FROM dbo.ManagementSpec
	WHERE Management = @Management
	AND Process = @Process
	AND Spec = @Spec

	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.ManagementSpec_Delete : 삭제 에러 발생[Management = %s, Process = %d, Spec = %d]', 16, -1, @Management, @Process, @Spec)
		return -30
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[ManagementSpec_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ManagementSpec Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.ManagementSpec_Save 10,'투입','시작/완료','작업공정', 'N', '이승훈' 
CREATE PROCEDURE [dbo].[ManagementSpec_Save](
	@Management varchar(50),
	@Process smallint,
	@ProcName varchar(50),	--Sheet에서 전달 받기는 하지만 사용하지 않음.
	@Spec smallint,
	@Name varchar(50),	--Sheet에서 전달 받기는 하지만 사용하지 않음.
	@Type varchar(50),
	@Combo varchar(50),
	@Value varchar(50),
	@Min varchar(50),
	@Max varchar(50),
	@EventTime as datetime,	--Sheet에서 전달 받기는 하지만 사용하지 않음.
	@EventUser varchar(50) = 'SYSTEM'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime datetime
	SET @CurrentTime = GETDATE()

	IF NOT EXISTS(SELECT * FROM dbo.Management WITH(NOLOCK) WHERE Management= @Management)
	begin
		raiserror('dbo.ManagementSpec_Create : 관리번호 지정이 잘못됨.[Management = %s]', 16, -1, @Management)
		return -10
	end

	IF NOT EXISTS(SELECT * FROM dbo.Process WITH(NOLOCK) WHERE Process= @Process)
	begin
		raiserror('dbo.ManagementSpec_Create : 관리번호 지정이 잘못됨.[Management = %d]', 16, -1, @Process)
		return -20
	end

	IF NOT EXISTS(SELECT * FROM dbo.Spec WITH(NOLOCK) WHERE Spec= @Spec)
	begin
		raiserror('dbo.ManagementSpec_Create : Spec 코드 지정이 잘못됨.[Management = %d]', 16, -1, @Spec)
		return -30
	end


	-- 이미 ManagementSpec번호가 있는지 확인, 찾지 못하면 새로추가한다
	IF NOT EXISTS (SELECT * FROM dbo.ManagementSpec WHERE Management = @Management AND Process = @Process AND Spec = @Spec)
		INSERT INTO dbo.ManagementSpec VALUES(@Management, @Process, @Spec, @Value, @Min, @Max, @CurrentTime, @EventUser)
	else
		UPDATE dbo.ManagementSpec
		SET Value = @Value,
			Min = @Min,
			Max = @Max,
			EventTime = @CurrentTime,
			EventUser = @EventUser
		WHERE Management = @Management
		AND Process = @Process
		AND Spec = @Spec

	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.ManagementSpec_Save : 저장 에러 발생[Management = %s, Process = %d, Spec = %d]', 16, -1, @Management, @Process, @Spec)
		return -40
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[ManagementSpec_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ManagementSpecSpec Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.ManagementSpec_Select 'HP22120001'
CREATE PROCEDURE [dbo].[ManagementSpec_Select](
	@Management	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	EXEC dbo.Management_Lengthwise @Management

	if exists (SELECT * FROM dbo.ManagementSpec WITH(NOLOCK) WHERE Management = @Management)
		SELECT ms.Management, ms.Process, p.Name as ProcName, ms.Spec, s.Name, s.Type, s.Combo, ms.value, ms.min, ms.max, ms.EventTime, ms.EventUser
		FROM dbo.ManagementSpec ms WITH(NOLOCK)
			JOIN dbo.Process p WITH(NOLOCK) ON p.Process = ms.Process
			JOIN dbo.Spec s WITH(NOLOCK) ON s.Spec = ms.Spec
		WHERE ms.Management = @Management
	else
		SELECT @Management as Management, 0 as Process, null as ProcName, s.Spec, s.Name, S.Type, s.Combo, Null as Value, Null as Min, Null As Max, getdate() as EventTime, 'System' as EventUser
		FROM dbo.Spec s



	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[MaterialInventory_Add]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	MaterialInventory Table에 Data를 추가한다
-- ======================================================================
-- EXEC dbo.MaterialInventory_Add '100','CASE0001','정상', 10, '2023-01-01', '이승훈' 
CREATE PROCEDURE [dbo].[MaterialInventory_Add](
	 @WhereHouse	varchar(50)
	,@Material		varchar(50)
	,@Status		varchar(50)
	,@Qty			int
	,@EventTime		datetime
	,@EventUser		varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	UPDATE dbo.MaterialInventory
	SET 
		WhereHouse = @WhereHouse,
		Material = @Material,
		Status = @Status,
		Qty = Qty + @Qty,	-- 기존수량에 추가된 수량을 더해준다
		EventTime = @EventTime,
		EventUser = @EventUser
	WHERE WhereHouse = @WhereHouse 
	AND Material = @Material
	AND Status = @Status

	IF @@ROWCOUNT = 0
		INSERT INTO dbo.MaterialInventory VALUES(
				@WhereHouse	,@Material	,@Status	,@Qty	,@EventTime	,@EventUser)


	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[MaterialInventory_Create]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	원자재 창고에 재고를 생성시킵니다.
-- ======================================================================
-- EXEC dbo.MaterialInventory_Create '100', 'CASE0001', '정상', 11, '이승훈'
CREATE PROCEDURE [dbo].[MaterialInventory_Create](
	@WhereHouse		varchar(50),
	@Material		varchar(50),
	@Status			varchar(50),
	@Qty			int,
	@EventUser		varchar(50) = 'SYSTEM'

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime	datetime
	DECLARE @HouseType		varchar(50)
	DECLARE @Return smallint

	SET @CurrentTime = GETDATE()


	SELECT @HouseType = Type FROM dbo.WhereHouse WITH(NOLOCK) WHERE WhereHouse = @WhereHouse
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.MaterialInventory_Create : WhereHouse정보 없음[WhereHouse = %s]', 16, -1, @WhereHouse)
		return -10
	end
	IF @HouseType <> '원자재창고'
	begin
		raiserror('dbo.MaterialInventory_Create : 자재 생성은 원자재 창도에서만 가능[Type = %s]', 16, -1, @HouseType)
		return -20
	end
	
	IF NOT EXISTS(SELECT * FROM dbo.Material WITH(NOLOCK) WHERE Material = @Material)
	begin
		raiserror('dbo.MaterialInventory_Create : 자재정보 없음[Material = %s]', 16, -1, @Material)
		return -30
	end

	IF NOT EXISTS(SELECT * FROM dbo.Code WITH(NOLOCK) WHERE KeyID = 'MaterialInventory.Status' AND Name = @Status)
	begin
		raiserror('dbo.MaterialInventory_Create : 자재상태 정보 없음[Status = %s]', 16, -1, @Status)
		return -40
	end


	EXEC dbo.MaterialMove_Moving @Material, @Qty, '', '입고', @WhereHouse, @Status, @CurrentTime, @EventUser 

	return 0

END

GO
/****** Object:  StoredProcedure [dbo].[MaterialInventory_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	MaterialInventory Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.MaterialInventory_Select 'WH100'
CREATE PROCEDURE [dbo].[MaterialInventory_Select](
	@WhereHouse	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	IF @WhereHouse = '전체'
		SELECT	  a.WhereHouse, b.Name, b.Type
				, CASE WHEN b.Type = '현장창고' THEN
					(SELECT TOP 1 WhereHouse FROM dbo.WhereHouse WHERE Factory = b.Factory AND Line = 0)
				  ELSE '' END as PHouse
				, b.Factory, b.Line, a.Material, c.Name, a.Status, a.Qty, a.EventTime, a.EventUser
		FROM dbo.MaterialInventory a WITH(NOLOCK)
			JOIN dbo.WhereHouse b WITH(NOLOCK) ON b.WhereHouse = a.WhereHouse
			JOIN dbo.Material c WITH(NOLOCK) ON c.Material = a.Material

	ELSE
		SELECT	  a.WhereHouse, b.Name, b.Type
				, CASE WHEN b.Type = '현장창고' THEN
					(SELECT TOP 1 WhereHouse FROM dbo.WhereHouse WHERE Factory = b.Factory AND Line = 0)
				  ELSE '' END as PHouse
				, b.Factory, b.Line, a.Material, c.Name, a.Status, a.Qty, a.EventTime, a.EventUser
		FROM dbo.MaterialInventory a WITH(NOLOCK)
			JOIN dbo.WhereHouse b WITH(NOLOCK) ON b.WhereHouse = a.WhereHouse
			JOIN dbo.Material c WITH(NOLOCK) ON c.Material = a.Material
		WHERE a.WhereHouse = @WhereHouse

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[MaterialMove_Moving]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	MaterialMove Table에 Data를 추가한다
-- ======================================================================
-- EXEC dbo.MaterialMove_Moving 'CASE0001', 1, 'WH100', '정상', 'WH111', '정상', '2023-01-01', '이승훈' 
CREATE PROCEDURE [dbo].[MaterialMove_Moving](
	 @Material		varchar(50)
	,@Qty			int
	,@WhereHouse	varchar(50)
	,@Status		varchar(50)
	,@MoveHouse		varchar(50)
	,@MoveStatus	varchar(50)
	,@EventTime		datetime
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @TranCounter	int
			,@MinusQty		int
			,@PrevQty		int

    SET @TranCounter = @@TRANCOUNT;  

--PRINT '---------------- SQL Scripting -------------------'
--PRINT 'EXEC dbo.MaterialMove_Moving ''' + @Material + ''', '+ CAST(@Qty as varchar(50)) + ',''' + @WhereHouse + ''', ''' + @Status + ''', ''' + @MoveHouse + ''', ''' + @MoveStatus + ''', ''' + CONVERT(varchar(50), @EventTime, 21)+ ''', ''' + @EventUser + ''''


	--자재입고는 이동정 창고지정이 없음.
	IF @WhereHouse <> ''
	begin
		IF NOT EXISTS(SELECT * FROM dbo.WhereHouse WITH(NOLOCK) WHERE WhereHouse = @WhereHouse)
		begin
			raiserror('dbo.MaterialMove_Moving : 이동전 창고(%s) 정보가 없습니다.', 16, -1, @WhereHouse)
			return -10
		end
	end

	IF NOT EXISTS(SELECT * FROM dbo.WhereHouse WITH(NOLOCK) WHERE WhereHouse = @MoveHouse)
	begin
		raiserror('dbo.MaterialMove_Moving : 이동후 창고(%s) 정보가 없습니다.', 16, -1, @MoveHouse)
		return -20
	end

	IF NOT EXISTS(SELECT * FROM dbo.Code WITH(NOLOCK) WHERE KeyID = 'MaterialMove.Status' AND [Name] = @Status)
	begin
		raiserror('dbo.MaterialMove_Moving : dbo.Code 테이블에 이동전 상태정보(%s)가 없습니다.', 16, -1, @Status)
		return -30
	end

	IF NOT EXISTS(SELECT * FROM dbo.Code WITH(NOLOCK) WHERE KeyID = 'MaterialMove.Status' AND [Name] = @MoveStatus)
	begin
		raiserror('dbo.MaterialMove_Moving : dbo.Code 테이블에 이동후 상태정보(%s)가 없습니다.', 16, -1, @MoveStatus)
		return -40
	end

	--신규입고는 이동전 수량검사 제외
	--실적취소의 경우에도 수량검사 제외
	--실적에 의한 자재소진은 재고가 없어도 Minus수량으로 남겨서 향후 자재가 입고되면 소진되어야 하기 때문에 검사 제외
	IF @Status in ('정상','폐기')       -- not in ('입고','취소','소진')
	begin
		--이동전 수량이 있는지 검사
		SELECT @PrevQty = ISNULL(Qty, 0)
		FROM dbo.MaterialInventory WITH(NOLOCK)
		WHERE WhereHouse = @WhereHouse
		AND Material = @Material
		AND Status = @Status

		IF @PrevQty < @Qty
		begin
			raiserror('dbo.MaterialMove_Moving : %s 창고에 %s 재고가 %d보다 작습니다.', 16, -1, @WhereHouse, @Material, @Qty)
			return -50
		end
	end


	SET @MinusQty = @Qty * -1

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		INSERT INTO dbo.MaterialMove (MoveTime	,Material		,Qty		,WhereHouse		,[Status]
									,MoveHouse	,MoveStatus		,EventTime	,EventUser)
							VALUES(@EventTime	,@Material		,@Qty		,@WhereHouse	,@Status
									,@MoveHouse	,@MoveStatus	,@EventTime	,@EventUser)
		--SET @MoveID = @@IDENTITY 


		IF @Status in ('정상','폐기')
			--이동전 창고의 재고를 감소시킨다.
			EXEC dbo.MaterialInventory_Add @WhereHouse, @Material, @Status, @MinusQty, @EventTime, @EventUser

		-- 이동후 상태가 소진은 공정실적 입력으로 사용완료이므로 증가시키지 않는다.
		IF @MoveStatus <> '소진'
			--이동후 창고의 재고를 증가시킨다.
			EXEC dbo.MaterialInventory_Add @MoveHouse, @Material, @MoveStatus, @Qty, @EventTime, @EventUser 

		IF @TranCounter = 0
			COMMIT TRANSACTION
		return 0

	END TRY
	BEGIN CATCH
		Declare @ErrorMessage NVARCHAR(4000);
		Declare @ErrorSeverity INT;
		Declare @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[MaterialMove_Moving2]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	MaterialMove Table에 Data를 추가한다
-- ======================================================================
-- EXEC dbo.MaterialMove_Moving2 'CASE0001', 1, 'WH111', '정상', '이승훈' 
CREATE PROCEDURE [dbo].[MaterialMove_Moving2](
	 @Material		varchar(50)
	,@Qty			int
	,@MoveHouse		varchar(50)
	,@MoveStatus	varchar(50)
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @CurrentTime	datetime
			,@WhereHouse	varchar(50)

	SET @CurrentTime = GETDATE()

--PRINT '---------------- SQL Scripting -------------------'
--PRINT 'EXEC dbo.MaterialMove_Moving2 ''' + @Material + ''', '+ CAST(@Qty as varchar(50)) + ',''' + @MoveHouse + ''', ''' + @MoveStatus + ''', ''' + CONVERT(varchar(50), @EventTime, 21)+ ''', ''' + @EventUser + ''''

	--원자재 창고를 찾아온다
	SELECT TOP 1 @WhereHouse = WhereHouse
	FROM dbo.WhereHouse
	WHERE Line = 0
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.MaterialMove_Moving2 : %s의 원자재 창고가 없습니다.', 16, -1, @MoveHouse)
		return -10
	end

	EXEC dbo.MaterialMove_Moving @Material, @Qty, @WhereHouse, @MoveStatus, @MoveHouse, @MoveStatus, @CurrentTime, @EventUser

	return 0
END

GO
/****** Object:  StoredProcedure [dbo].[One_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	구분자중 하나의 값을 반환한다
-- ======================================================================
-- EXEC dbo.One_Select '작업자', '이승훈'
-- EXEC dbo.One_Select '설비명', 'M0001'
CREATE PROCEDURE [dbo].[One_Select](
	@Gubun	 varchar(50),
	@Value	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	IF @Gubun = '로트번호'
		SELECT TOP 1 [Lot] FROM dbo.Lot WITH(NOLOCK) WHERE Lot = @Value
	ELSE IF @Gubun = '설비명'
		SELECT TOP 1 [Name] FROM dbo.Machine WITH(NOLOCK) WHERE Machine = @Value
	ELSE IF @Gubun = '사원번호'
		SELECT TOP 1 [Employee] FROM dbo.Employee WITH(NOLOCK) WHERE [Name] = @Value
	ELSE IF @Gubun = '창고명'
		SELECT TOP 1 [Name] FROM dbo.WhereHouse WITH(NOLOCK) WHERE WhereHouse = @Value
	ELSE IF @Gubun = '자재명'
		SELECT TOP 1 [Name] FROM dbo.Material WITH(NOLOCK) WHERE Material = @Value
	ELSE IF @Gubun = '알람명'
		SELECT TOP 1 [Name] FROM dbo.Alarm WITH(NOLOCK) WHERE Alarm = @Value
	ELSE IF @Gubun = '업그래이드'
		SELECT TOP 1
			'Private Const ThisModuleVersion As Integer = ' + cast(h.Version as varchar(50)) + char(10) + char(13) + h.Data
		FROM dbo.UpgradeMaster m WITH(NOLOCK)
			JOIN dbo.UpgradeHistory h WITH(NOLOCK) ON h.HistoryID = m.historyID
		WHERE m.FileName = @Value
	ELSE IF @Gubun = '업그래이드이력조회'
		SELECT TOP 1 Data
		FROM dbo.UpgradeHistory WITH(NOLOCK)
		WHERE HistoryID = @Value

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Process_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Process Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.Process_Delete 10
CREATE PROCEDURE [dbo].[Process_Delete](
	@Process smallint
)
AS
BEGIN
	SET NOCOUNT ON

	DELETE
	FROM dbo.Process
	WHERE Process = @Process
	
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Delete : 삭제 에러 발생[Process = %d]', 16, -1, @Process)
		return -10
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Process_Material_Moving]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	LOT 생산실적 완료시에 해당 공정의 자재를 소진 시킨다.
--				자재가 없어도 minus로 소진하고 향휴 Backlog처리 하도록 한다.
-- ======================================================================
-- EXEC dbo.Process_Material_Moving 'L23010025', 1, '소진', '2023-01-01', '이승훈' 
-- EXEC dbo.Process_Material_Moving 'L23010025', 1, '취소', '2023-01-01', '이승훈' 
CREATE PROCEDURE [dbo].[Process_Material_Moving](
	 @Lot			varchar(50)
	,@Seq			smallint
	,@Action		varchar(50)
	,@EventTime		datetime
	,@EventUser		varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE	 @TranCounter	int
			,@Management	varchar(50)
			,@Factory		smallint
			,@Line			smallint
			,@Process		smallint
			,@Material		varchar(50)
			,@WhereHouse	varchar(50)
			,@MoveHouse		varchar(50)
			,@Status		varchar(50)
			,@MoveStatus	varchar(50)
			,@MoveQty		int;

    SET @TranCounter = @@TRANCOUNT;  

	--Lot 정보에서 관리번호를 가져온다
	SELECT	 @Management = Management
			,@Factory = Factory
			,@Line = Line
	FROM dbo.Lot WITH(NOLOCK)
	WHERE Lot = @Lot
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Material_Moving : Lot 없음[Lot = %s]', 16, -1, @Lot)
		return -10
	end

	SELECT	 @MoveQty = InputQty
			,@Process = Process
	FROM dbo.ProcessResult WITH(NOLOCK)
	WHERE Lot = @Lot
	AND Seq = @Seq
	AND Work = '완료'
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Material_Moving : ProcessResult실적 없음[Lot = %s, Seq = %d, Work = 완료]', 16, -1, @Lot, @Seq)
		return -10
	end

	SELECT @MoveHouse = WhereHouse FROM dbo.WhereHouse WITH(NOLOCK) WHERE [Type] = '현장창고' AND Factory = @Factory AND Line = @Line
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Material_Moving : %d 공장의 %d 라인에 지정된 현장 창고가 없음', 16, -1, @Factory, @Line)
		return -30
	end


	IF @Action = '소진'
	begin
		SET @Status = '정상'
		SET @MoveStatus = '소진'
		SET @WhereHouse = @MoveHouse
	end
	ELSE IF @Action = '취소'
	begin
		SET @Status = '취소'
		SET @MoveStatus = '정상'
		SET @WhereHouse = @MoveHouse
	end
	ELSE
	begin
		raiserror('dbo.Process_Material_Moving : Action(%s)의 지정이 잘못되었습니다.', 16, -1, @Status)
		return -30
	end

	DECLARE Process_Material_Cursor CURSOR FOR   
		SELECT a.Material, a.Qty * @MoveQty as MoveQty
		FROM dbo.BillOfMaterial a
			JOIN dbo.Material b on b.Material = a.Material AND b.Type = 'ROH'
		WHERE a.Management = @Management
		AND a.Process = @Process ;  
  
	OPEN Process_Material_Cursor  
  
	FETCH NEXT FROM Process_Material_Cursor INTO @Material, @MoveQty

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION
  
		WHILE @@FETCH_STATUS = 0  
		BEGIN 
			--정상인 상태의 자재만 이동
			EXEC dbo.MaterialMove_Moving @Material, @MoveQty, @MoveHouse, @Status, @MoveHouse, @MoveStatus, @EventTime, @EventUser



			FETCH NEXT FROM Process_Material_Cursor INTO @Material, @MoveQty
		END   
		CLOSE Process_Material_Cursor;  
		DEALLOCATE Process_Material_Cursor;

	IF @TranCounter = 0
		COMMIT TRANSACTION
	return 0

	END TRY
	BEGIN CATCH
		Declare @ErrorMessage NVARCHAR(4000);
		Declare @ErrorSeverity INT;
		Declare @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		CLOSE Process_Material_Cursor;  
		DEALLOCATE Process_Material_Cursor;

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;

END
GO
/****** Object:  StoredProcedure [dbo].[Process_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Process Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.Process_Save 10,'투입','시작/완료','작업공정', 'N', '이승훈' 
CREATE PROCEDURE [dbo].[Process_Save](
	@Process smallint,
	@Name varchar(50),
	@Work varchar(50),
	@Type varchar(50),
	@MachineFlag nchar(1),
	@EventTime as datetime,	--Sheet에서 전달 받기는 하지만 사용하지 않음.
	@EventUser varchar(50) = 'SYSTEM'
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentTime datetime

	SET @CurrentTime = GETDATE()


	SELECT Code FROM dbo.Code WHERE keyID = 'Process.Work' AND [name] = @Work
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Save : Work 지정 오류[Work = %s]', 16, -1, @Work)
		return -10
	end


	SELECT Code FROM dbo.Code WHERE keyID = 'Process.Type' AND [name] = @Type
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Save : Type 지정 오류[Type = %s]', 16, -1, @Type)
		return -20
	end


	-- 이미 Process번호가 있는지 확인, 찾지 못하면 새로추가한다
	IF (SELECT COUNT(*) FROM dbo.Process WHERE Process = @Process) = 0
		INSERT INTO dbo.Process VALUES(@Process, @Name, @Work, @Type, @MachineFlag, @CurrentTime, @EventUser);
	else
		UPDATE dbo.Process
		SET [Name] = @Name,
			Work = @Work,
			[Type] = @Type,
			MachineFlag = @MachineFlag,
			EventTime = @CurrentTime,
			EventUser = @EventUser
		WHERE Process = @Process

	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.Process_Save : 저장 에러 발생[Process = %s]', 16, -1, @Process)
		return -30
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[Process_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	Process Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.Process_Select '전체'
-- EXEC dbo.Process_Select '작업공정'
CREATE PROCEDURE [dbo].[Process_Select](
	@Gubun	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	IF @Gubun = '전체'
		SELECT *
		FROM dbo.Process WITH(NOLOCK)
	else
		SELECT *
		FROM dbo.Process WITH(NOLOCK)
		WHERE Type = @Gubun


	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[ProcessResult_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ProcessResult Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.ProcessResult_Delete 10
CREATE PROCEDURE [dbo].[ProcessResult_Delete](
	@Lot varchar(50),
	@Seq smallint
)
AS
BEGIN
	SET NOCOUNT ON

	--변경이력을 History 테이블에 저장
	EXEC dbo.ProcessResultHistory_Save 'DELETE', @Lot, @Seq

	DELETE
	FROM dbo.ProcessResult
	WHERE Lot = @Lot
	AND	Seq = @Seq
	
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.ProcessResult_Delete : 삭제 에러 발생[Lot번호 = %s, Seq =%d]', 16, -1, @Lot, @Seq)
		return -10
	end

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[ProcessResult_Employee]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ProcessResult Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.ProcessResult_Employee '2023-01-01', '2023-03-01'
CREATE PROCEDURE [dbo].[ProcessResult_Employee](
	@StartDate	datetime
	,@EndDate	datetime
)
AS
BEGIN
	SET NOCOUNT ON


	SELECT ISNULL(EventUser, '전체합계') as EventUser
		, ISNULL(CAST(Process as varchar(50)), '인별합계') as Process
		, sum(datediff(MINUTE, InputTime, FinishTime)) as WorkTime
		, sum(InputQty) as InputQty
		, sum(DefectQty) as DefectQty
		, sum(ResultQty) as ResultQty
		, sum(Case When StopTime = 0 then 0 else 1 end) as StopCount
	FROM TESTDB.dbo.ProcessResult
	WHERE Work = '완료'
	AND FinishTime between @StartDate and @EndDate
	GROUP BY ROLLUP(EventUser, Process)
	

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[ProcessResult_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ProcessResult Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.ProcessResult_Save 10,'투입','시작/완료','작업공정', 'N', '이승훈' 
CREATE PROCEDURE [dbo].[ProcessResult_Save](
		@Lot		varchar(50)
      ,@Seq			smallint
      ,@RoutingNo	int
      ,@Process		smallint
      ,@RepeatSeq	smallint
      ,@Work		varchar(50)
      ,@PlanTime	datetime
      ,@InputTime	datetime
      ,@FinishTime	datetime
      ,@InputQty	int
      ,@DefectQty	int
      ,@ResultQty	int
      ,@Machine		varchar(50)
      ,@StopTime	int
      ,@EventTime	datetime
      ,@EventUser	varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE  @TranCounter	int
			,@SaveType		varchar(50)

	SET @TranCounter = @@TRANCOUNT; 

	--Lot의 총중지 시간을 구한다.
	SELECT @StopTime = ISNULL(SUM(DATEDIFF(minute,  StopTime, ReleaseTime)),0)
	FROM dbo.LotStop WITH(NOLOCK)
	WHERE Lot = @Lot
	AND Seq = @Seq
	AND [Status] = '해제'

	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		-- 이미 ProcessResult번호가 있는지 확인, 찾지 못하면 새로추가한다
		IF NOT EXISTS (SELECT * FROM dbo.ProcessResult WHERE Lot = @Lot AND Seq = @Seq)
		begin
			SET @SaveType = 'UPDATE'

			INSERT INTO dbo.ProcessResult VALUES(
					@Lot		,@Seq		,@RoutingNo	,@Process		,@RepeatSeq
					,@Work		,@PlanTime	,@InputTime	,@FinishTime	,@InputQty
					,@DefectQty	,@ResultQty	,@Machine	,@StopTime		,@EventTime
					,@EventUser);
			IF @@ROWCOUNT = 0
			begin
				raiserror('dbo.ProcessResult_Save : INSERT 에러 발생[Lot = %s, Seq = %d]', 16, -1, @Lot,@Seq)
				return -10
			end
		end
		ELSE
		begin
			SET @SaveType = 'INSERT'

			UPDATE dbo.ProcessResult
			SET 
				RoutingNo = @RoutingNo,
				Process = @Process,
				RepeatSeq = @RepeatSeq,
				Work = @Work,
				PlanTime = @PlanTime,
				InputTime = @InputTime,
				FinishTime = @FinishTime,
				InputQty = @InputQty,
				DefectQty = @DefectQty,
				ResultQty = @ResultQty,
				Machine = @Machine,
				StopTime = @StopTime,
				EventTime = @EventTime,
				EventUser = @EventUser
			WHERE Lot = @Lot AND Seq = @Seq
			IF @@ROWCOUNT = 0
			begin
				raiserror('dbo.ProcessResult_Save : UPDATE 에러 발생[Lot = %s, Seq = %d]', 16, -1, @Lot,@Seq)
				return -20
			end
		end

		--변경이력을 History 테이블에 저장
		EXEC dbo.ProcessResultHistory_Save @SaveType, @Lot, @Seq

		IF @TranCounter = 0
			COMMIT TRANSACTION

		return 0

	END TRY
	BEGIN CATCH
		Declare @ErrorMessage NVARCHAR(4000);
		Declare @ErrorSeverity INT;
		Declare @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[ProcessResult_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ProcessResult Table에 Data를 조회한다
-- ======================================================================
-- EXEC dbo.ProcessResult_Select 'L23010024'
CREATE PROCEDURE [dbo].[ProcessResult_Select](
	@Lot	 varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON


	SELECT *
	FROM dbo.ProcessResult WITH(NOLOCK)
	WHERE Lot = @Lot
	

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[ProcessResultHistory_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	ProcessResultHistory Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.ProcessResultHistory_Save 'DELETE', 'L23010025', 14 
CREATE PROCEDURE [dbo].[ProcessResultHistory_Save](
	 @Event		varchar(50)
	,@Lot		varchar(50)
	,@Seq		smallint
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @SaveType varchar(50)

	INSERT INTO dbo.ProcessResultHistory (
			[Event]		,Lot		,Seq		,RoutingNo		,Process
			,RepeatSeq	,Work		,PlanTime	,InputTime		,FinishTime
			,InputQty	,DefectQty	,ResultQty	,Machine		,StopTime
			,EventTime	,EventUser)
	SELECT	@Event		,Lot		,Seq		,RoutingNo		,Process
			,RepeatSeq	,Work		,PlanTime	,InputTime		,FinishTime
			,InputQty	,DefectQty	,ResultQty	,Machine		,StopTime
			,EventTime	,EventUser
	FROM dbo.ProcessResult WITH(NOLOCK)
	WHERE Lot = @Lot
	AND Seq = @Seq
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.ProcessResultHistory_Save : 이력저장 에러 발생[Lot = %s, Seq = %d]', 16, -1, @Lot,@Seq)
		return -10
	end
	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[SpecResult_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	SpecResult Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.SpecResult_Delete 10
CREATE PROCEDURE [dbo].[SpecResult_Delete](
	@Lot	varchar(50),
	@Seq	smallint
)
AS
BEGIN
	SET NOCOUNT ON

	DELETE
	FROM dbo.SpecResult
	WHERE Lot = @Lot
	AND	Seq = @Seq


	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[SpecResult_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	SpecResult Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.SpecResult_Save 'L23010025', 8, '100,21,NG,101,A,NG', '이승훈'
CREATE PROCEDURE [dbo].[SpecResult_Save](
	 @Lot		varchar(50)
	,@Seq		smallint
	,@SpecInfo	varchar(8000)
	,@EventUser	varchar(50)

)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @SpecList table(
		Spec			varchar(50),
		Result			varchar(50),
		Judgment		varchar(50)
		)
	DECLARE  @CurrentTime	datetime
			,@Management	varchar(50)
			,@RoutingNo		int
			,@Process		smallint
			,@Spec			smallint


    DECLARE @TranCounter INT;  
    SET @TranCounter = @@TRANCOUNT;  

	SET @CurrentTime = GETDATE()

	SELECT @Management = Management, @RoutingNo = RoutingNo FROM dbo.Lot WITH(NOLOCK) WHERE Lot = @Lot
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.SpecResult_Save : Lot(%s)가 존재하지 않습니다.', 16, -1, @Lot)
		return -10
	end

	SELECT @Process = Process FROM dbo.RoutingProcess WITH(NOLOCK) WHERE RoutingNo = @RoutingNo
	IF @@ROWCOUNT = 0
	begin
		raiserror('dbo.SpecResult_Save : RoutingNo(%d)가 존재하지 않습니다.', 16, -1, @RoutingNo)
		return -20
	end

	--문자열 불량정보를 테이블형태로 변환하여 임시테이블로 저장
	INSERT INTO @SpecList
	SELECT SUBSTRING(value, 1, CHARINDEX(',', value)-1) AS Spec
		,SUBSTRING(value, CHARINDEX(',', value) + 1,CHARINDEX(',', value,CHARINDEX(',', value)+1)-CHARINDEX(',', value)-1) AS Result
		,SUBSTRING(value, CHARINDEX(',', value,CHARINDEX(',', value) + 1) + 1, LEN(value)) AS Judgment
	FROM STRING_SPLIT(@SpecInfo, ';') 


	SELECT TOP 1 @Spec = a.Spec
	FROM @SpecList a
		LEFT JOIN dbo.ManagementSpec b on b.Management = @Management AND b.Process = @Process AND b.Spec = a.Spec
	WHERE b.Management is null
	IF @@ROWCOUNT = 1
	begin
		raiserror('dbo.SpecResult_Save : 잘못 지정된 사양코드(%d)가 있습니다.', 16, -1, @Spec)
		return -30
	end


	BEGIN TRY
		IF @TranCounter = 0
			BEGIN TRANSACTION

		--없으면 새로추가
		INSERT INTO dbo.SpecResult
		SELECT @Lot, @Seq, d.Spec, d.Result, d.Judgment, @CurrentTime, @EventUser
		FROM @SpecList d
			Join Spec s ON s.Spec = d.Spec
		WHERE NOT EXISTS (SELECT * FROM dbo.SpecResult WHERE Lot = @Lot AND Seq = @Seq AND Spec = d.Spec)

		--기존에 있으면 변경
		UPDATE dbo.SpecResult
		SET Result = d.Result
			,Judgment = d.Judgment
			,EventTime = @CurrentTime
			,EventUser = @EventUser
		FROM dbo.SpecResult sr
			Join @SpecList d ON d.Spec = sr.Spec
		WHERE sr.Lot = @Lot AND sr.Seq = @Seq

		IF @TranCounter = 0
			COMMIT TRANSACTION
		return 0

	END TRY
	BEGIN CATCH
		Declare @ErrorMessage NVARCHAR(4000);
		Declare @ErrorSeverity INT;
		Declare @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[SpecResult_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호 SPEC을 조회합니다.
-- ======================================================================
-- EXEC dbo.SpecResult_Select 'HP22120001', 'L23010025', 40, 11
CREATE PROCEDURE [dbo].[SpecResult_Select](
	@Lot		varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @CurrentProcess smallint

	EXEC dbo.Lot_Info_Lengthwise @Lot, @CurrentProcess OUTPUT


	SELECT p.RoutingNo, p.Process, m.Spec, s.Name, s.Type, m.Value, m.Min, m.Max, s.Combo, r.Result, r.Judgment, r.EventTime, r.EventUser
	FROM dbo.Lot l WITH(NOLOCK)
		JOIN dbo.RoutingProcess p ON p.RoutingNo = l.RoutingNo
		JOIN ManagementSpec m ON m.Management = l.Management AND m.Process = p.Process
		JOIN dbo.Spec s ON s.Spec = m.Spec
		LEFT JOIN dbo.SpecResult r ON r.Lot = l.Lot AND r.Seq = l.Seq AND r.Spec = m.Spec 
	WHERE l.Lot = @Lot


	--SELECT pr.seq, pr.Process, ms.Spec, s.Name, s.Type, ms.Value, ms.Min, ms.Max, s.Combo, r.Result, r.Judgment, r.EventTime, r.EventUser
	--FROM dbo.Lot l WITH(NOLOCK)
	--	JOIN dbo.ProcessResult pr ON pr.Lot = l.Lot
	--	JOIN dbo.SpecResult r ON r.Lot = l.Lot AND r.Seq = pr.Seq --AND r.Spec = m.Spec 
	--	JOIN ManagementSpec ms ON ms.Management = l.Management AND ms.Process = pr.Process
	--	JOIN dbo.Spec s ON s.Spec = ms.Spec
	--WHERE l.Lot = @Lot

	--UNION ALL

	--SELECT p.RoutingNo, p.Process, ms.Spec, s.Name, s.Type, ms.Value, ms.Min, ms.Max, s.Combo, '' as Result, '' as Judgment, 0 as EventTime, '' as EventUser
	--FROM dbo.Lot l WITH(NOLOCK)
	--	JOIN Management m ON m.Management = l.Management
	--	JOIN dbo.RoutingProcess p ON p.Routing = m.Routing AND p.RoutingNo >= l.RoutingNo
	--	JOIN ManagementSpec ms ON ms.Management = m.Management AND ms.Process = p.Process
	--	JOIN dbo.Spec s ON s.Spec = ms.Spec
	--WHERE l.Lot = @Lot
		
	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[UpgradeFiles_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호 SPEC을 조회합니다.
-- ======================================================================
-- EXEC dbo.UpgradeFiles_Select
CREATE PROCEDURE [dbo].[UpgradeFiles_Select]
AS
BEGIN
	SET NOCOUNT ON

	SELECT	FileName, Version, EventTime, EventUser
	FROM dbo.UpgradeFiles

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[UpgradeHistory_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호 SPEC을 조회합니다.
-- ======================================================================
-- EXEC dbo.UpgradeHistory_Select 15
CREATE PROCEDURE [dbo].[UpgradeHistory_Select](
	 @FileID	int
)
AS
BEGIN
	SET NOCOUNT ON

	SELECT TOP 10
			 Version
			,HistoryID
			,EventDate
			,EventUser
	FROM dbo.UpgradeHistory WITH(NOLOCK)
	WHERE FileID = @FileID
	ORDER BY HistoryID DESC

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[UpgradeHistory_Update]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호 SPEC을 조회합니다.
-- ======================================================================
-- EXEC dbo.UpgradeHistory_Update 15
CREATE PROCEDURE [dbo].[UpgradeHistory_Update](
	  @HistoryID	int
	, @TextData		varchar(MAX)
	, @EventUser	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	UPDATE dbo.UpgradeHistory
	SET Data = @TextData
		,EventDate = getdate()
		,EventUser = @EventUser
	WHERE HistoryID = @HistoryID

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[UpgradeMaster_Delete]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	UpgradeMaster Table에 Data를 삭제한다
-- ======================================================================
-- EXEC dbo.UpgradeMaster_Delete 'MES_InputPlan', 'Excel_Sheet'
CREATE PROCEDURE [dbo].[UpgradeMaster_Delete](
	 @FileName		varchar(50)
	,@Type			varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	UPDATE dbo.UpgradeMaster
	SET IsUse = 'N'
	WHERE FileName = @FileName
	AND Type = @Type

	return 0
END
GO
/****** Object:  StoredProcedure [dbo].[UpgradeMaster_Save]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	UpgradeMaster Table에 Data를 저장한다
-- ======================================================================
-- EXEC dbo.UpgradeMaster_Save 'xxxx', 'Test', 'aaaabbbbccccddddeeee', '이승훈'
CREATE PROCEDURE [dbo].[UpgradeMaster_Save](
	  @FileName		varchar(50)
	, @Type			varchar(50)
	, @TextData		varchar(MAX)
	, @EventUser	varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE	  @CurrentTime	datetime
			, @TranCounter	int
			, @FileID		int
			, @Version		smallint
			, @HistoryID	int
			, @IsUse		char(1);


	SET @CurrentTime = GETDATE();
    SET @TranCounter = @@TRANCOUNT;  

	BEGIN TRY
	IF @TranCounter = 0
		BEGIN TRANSACTION

		SELECT @FileID = FileID, @HistoryID = HistoryID FROM dbo.UpgradeMaster WITH(NOLOCK) WHERE FileName = @FileName AND Type = @Type
		IF @@ROWCOUNT = 0
		begin
			INSERT INTO dbo.UpgradeMaster (	FileName,	Type,	HistoryID,	IsUse,	EventDate,		EventUser)
									VALUES(	@FileName,	@Type,	0,			'Y',	@CurrentTime,	@EventUser	)

			SET @FileID = @@IDENTITY

			INSERT INTO dbo.UpgradeHistory	(	FileID,	Version,	Data,		EventDate,		EventUser)
									VALUES(	@FileID,	1,			@TextData,	@CurrentTime,	@EventUser	)

			SET @HistoryID = @@IDENTITY

		end
		ELSE
		begin
			SELECT @Version = Version+1 FROM dbo.UpgradeHistory WITH(NOLOCK) WHERE HistoryID = @HistoryID AND Data <> @TextData
			IF @@ROWCOUNT = 0
			begin
				--변경된 내용이 없으면 바로 종료
				IF @TranCounter = 0
					ROLLBACK TRANSACTION
				return 0
			end

			INSERT INTO dbo.UpgradeHistory	(	FileID,	Version,	Data,	EventDate,		EventUser)
									VALUES(	@FileID,	@Version,	@TextData,	@CurrentTime,	@EventUser	)

			SET @HistoryID = @@IDENTITY

		end

		UPDATE dbo.UpgradeMaster
		SET HistoryID = @HistoryID
		WHERE FileName = @FileName
		AND Type = @Type
		IF @@ROWCOUNT = 0
			raiserror('dbo.UpgradeMaster_Save : %s 에서 변경된 내용이 없습니다.', 16, -1, @FileName)

		IF @TranCounter = 0
			COMMIT TRANSACTION
		return 0

	END TRY
	BEGIN CATCH
		Declare @ErrorMessage NVARCHAR(4000);
		Declare @ErrorSeverity INT;
		Declare @ErrorState INT;

		SELECT @ErrorMessage = ERROR_MESSAGE(), @ErrorSeverity = ERROR_SEVERITY(), @ErrorState = ERROR_STATE();

		IF @TranCounter = 0
			ROLLBACK TRANSACTION

		RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
		return -999
	END CATCH;
END
GO
/****** Object:  StoredProcedure [dbo].[UpgradeMaster_Select]    Script Date: 2023-02-21 오후 11:43:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






-- ======================================================================
-- Author:		Seunghoon Lee
-- Create date: 2022-12-30
-- Description:	관리번호 SPEC을 조회합니다.
-- ======================================================================
-- EXEC dbo.UpgradeMaster_Select '%', '%'
-- EXEC dbo.UpgradeMaster_Select 'MES_InputPlan', 'Excel_Sheet'
CREATE PROCEDURE [dbo].[UpgradeMaster_Select](
	 @FileName	varchar(50)
	,@Type		varchar(50)
)
AS
BEGIN
	SET NOCOUNT ON

	SELECT	m.FileName, m.Type, m.FileID, h.Version
	FROM dbo.UpgradeMaster m
		Join dbo.UpgradeHistory h WITH(NOLOCK) ON h.HistoryID = m.HistoryID
	WHERE m.FileName Like @FileName
	AND m.Type Like @Type
	AND m.IsUse = 'Y'
	ORDER BY m.FileID
	


	return 0
END
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이상발생코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Alarm', @level2type=N'COLUMN',@level2name=N'Alarm'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이상발생명' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Alarm', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Alarm', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Alarm', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'생산을 위한 공정진행순서 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'BillOfMaterial', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'부모자재코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'BillOfMaterial', @level2type=N'COLUMN',@level2name=N'Parents'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'관리번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'BillOfMaterial', @level2type=N'COLUMN',@level2name=N'Material'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'고객업체코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'BillOfMaterial', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'관리번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'BillOfMaterial', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Code', @level2type=N'COLUMN',@level2name=N'Code'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'코드명' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Code', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Code', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Code', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'불량코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Defect', @level2type=N'COLUMN',@level2name=N'Defect'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'불량명' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Defect', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Defect', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Defect', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'DefectResult', @level2type=N'COLUMN',@level2name=N'Lot'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'사양순서' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'DefectResult', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'불량코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'DefectResult', @level2type=N'COLUMN',@level2name=N'Defect'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'불량수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'DefectResult', @level2type=N'COLUMN',@level2name=N'Qty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'DefectResult', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'DefectResult', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'사원번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Employee', @level2type=N'COLUMN',@level2name=N'Employee'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'사원이름' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Employee', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'배치된 공정코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Employee', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'정상, 퇴사, 휴직' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Employee', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Employee', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Employee', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Factory', @level2type=N'COLUMN',@level2name=N'Factory'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정명' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Factory', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Factory', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Factory', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'투입계획일' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InputPlan', @level2type=N'COLUMN',@level2name=N'PlanDate'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'투입할 생상기종' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InputPlan', @level2type=N'COLUMN',@level2name=N'Management'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'계획수립, 생산완료' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InputPlan', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'투입 계획량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InputPlan', @level2type=N'COLUMN',@level2name=N'PlanQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'투입실적' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InputPlan', @level2type=N'COLUMN',@level2name=N'ResultQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InputPlan', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'InputPlan', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'생성기준 년월' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LastSerial', @level2type=N'COLUMN',@level2name=N'YearMonth'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'LotID, ManagementID' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LastSerial', @level2type=N'COLUMN',@level2name=N'SerialType'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Serial의 마지막 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LastSerial', @level2type=N'COLUMN',@level2name=N'MaxSerial'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LastSerial', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LastSerial', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Line', @level2type=N'COLUMN',@level2name=N'Line'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정명' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Line', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Line', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Line', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'Lot'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ProcessResult테이블의 Seq' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공장' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'Factory'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'라인' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'Line'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'관리번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'Management'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Routing Seq' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'RoutingNo'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot상태(Planning, Activate, Stop, Lotend)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'LotStatus'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot 시작일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'StartTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot계획 완료일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'PlanTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot 완료일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'EndTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot 투입수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'InputQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'불량수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'DefectQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot 현재수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'CurrentQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Lot', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지 시리얼 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'StopID'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지 Lot번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'Lot'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot별 중지순서' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이상발생코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'Alarm'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'상태(중지/해제)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지시간' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'StopTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지사유' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'StopReason'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'StopWorker'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'해제일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'ReleaseTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'해제사유' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'ReleaseReason'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'해제작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'ReleaseWorker'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LotStop', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'설비코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'Machine'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'설비이름' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공장' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'Factory'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'라인' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'Line'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'설비 사용 공정' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'd:일, w:주, m:월, y:년' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'CycleType'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'보전주기' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'Cycle'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'설비상태(RUN, STOP, Maintenance, 유휴, 폐기)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Machine', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'KPI 집계일' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineLoss', @level2type=N'COLUMN',@level2name=N'SumDate'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'집계 대상 설비코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineLoss', @level2type=N'COLUMN',@level2name=N'Machine'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'살비상태(RUN, STOP, Maintenance)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineLoss', @level2type=N'COLUMN',@level2name=N'Loss'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1일 1440분중 유실 시간' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineLoss', @level2type=N'COLUMN',@level2name=N'LossTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineLoss', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineLoss', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'설비변경이력번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineMaterial', @level2type=N'COLUMN',@level2name=N'HistoryKey'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재사용순서' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineMaterial', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineMaterial', @level2type=N'COLUMN',@level2name=N'Material'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재 사용수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineMaterial', @level2type=N'COLUMN',@level2name=N'Qty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineMaterial', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineMaterial', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지 시리얼 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'StopID'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지 Machine번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'Machine'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이상발생코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'StopCode'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'상태(중지/해제)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지시간' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'StopTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지사유' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'StopReason'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'중지작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'StopWorker'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'해제일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'ReleaseTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'해제사유' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'ReleaseReason'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'해제작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'ReleaseWorker'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MachineStop', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'관리번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Management', @level2type=N'COLUMN',@level2name=N'Management'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'생산을 위한 공정진행순서 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Management', @level2type=N'COLUMN',@level2name=N'Routing'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'고객업체코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Management', @level2type=N'COLUMN',@level2name=N'Customer'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'관리번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Management', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'관리번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'Management'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'사양코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'Spec'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'사양값' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'Value'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'+공차' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'Min'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'-공차' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'Max'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ManagementSpec', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Material', @level2type=N'COLUMN',@level2name=N'Material'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재이름' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Material', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'완제품, 원자재' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Material', @level2type=N'COLUMN',@level2name=N'Type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Material', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Material', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'창고코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialInventory', @level2type=N'COLUMN',@level2name=N'WhereHouse'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'재고 자재 코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialInventory', @level2type=N'COLUMN',@level2name=N'Material'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'재고 자재 상태(A:정상, R:예약, S:사용불가)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialInventory', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'재고 자재 수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialInventory', @level2type=N'COLUMN',@level2name=N'Qty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재이동 시리얼 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'MoveID'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재 이동일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'MoveTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'Material'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'자재수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'Qty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이동전 창고코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'WhereHouse'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이동전 자재상태' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'Status'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이동후 창고코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'MoveHouse'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'이동후 자재 상태' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'MoveStatus'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'MaterialMove', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Process', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정명' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Process', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정시작완료/공정완료만' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Process', @level2type=N'COLUMN',@level2name=N'Work'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'작업공정, 검사공정' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Process', @level2type=N'COLUMN',@level2name=N'Type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정에서 설비사용유무' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Process', @level2type=N'COLUMN',@level2name=N'MachineFlag'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Process', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Process', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'Lot'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot의 공정진행순서' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Routing Seq' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'RoutingNo'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'반복횟수' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'RepeatSeq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정계획 완료일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'PlanTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 시작일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'InputTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 완료일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'FinishTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 투입수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'InputQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 불량수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'DefectQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 완성수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'ResultQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 작업 설비' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'Machine'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResult', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'INSERT,UPDATE,DELETE' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'Event'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot 번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'Lot'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot의 공정진행순서' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Routing Seq' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'RoutingNo'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'반복횟수' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'RepeatSeq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정계획 완료일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'PlanTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 시작일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'InputTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 완료일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'FinishTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 투입수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'InputQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 불량수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'DefectQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 완성수량' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'ResultQty'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정 작업 설비' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'Machine'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ProcessResultHistory', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Routing', @level2type=N'COLUMN',@level2name=N'Routing'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정명' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Routing', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Routing', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Routing', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정순서(1~999)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'RoutingProcess', @level2type=N'COLUMN',@level2name=N'RoutingNo'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정순서번호(10000~)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'RoutingProcess', @level2type=N'COLUMN',@level2name=N'Routing'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공정코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'RoutingProcess', @level2type=N'COLUMN',@level2name=N'Process'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'정상작업 다음공정' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'RoutingProcess', @level2type=N'COLUMN',@level2name=N'NextNo'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'재작업시 다음공정' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'RoutingProcess', @level2type=N'COLUMN',@level2name=N'ReworkNo'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'RoutingProcess', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'RoutingProcess', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'스팩코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Spec', @level2type=N'COLUMN',@level2name=N'Spec'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'스팩이름' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Spec', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1:문자, 2:숫자, 3:선택' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Spec', @level2type=N'COLUMN',@level2name=N'Type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'TYPE이 3:선택일 경우 ","로 구분된 COMBO List' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Spec', @level2type=N'COLUMN',@level2name=N'COMBO'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Spec', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'Spec', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Lot번호' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'SpecResult', @level2type=N'COLUMN',@level2name=N'Lot'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'사양순서' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'SpecResult', @level2type=N'COLUMN',@level2name=N'Seq'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'사양코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'SpecResult', @level2type=N'COLUMN',@level2name=N'Spec'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'측정결과' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'SpecResult', @level2type=N'COLUMN',@level2name=N'Result'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'판정결과(OK,NG)' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'SpecResult', @level2type=N'COLUMN',@level2name=N'Judgment'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'SpecResult', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'마지막 Update작업자' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'SpecResult', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'창고코드' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'WhereHouse', @level2type=N'COLUMN',@level2name=N'WhereHouse'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'창고이름' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'WhereHouse', @level2type=N'COLUMN',@level2name=N'Name'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'원자재창고, 현장창고' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'WhereHouse', @level2type=N'COLUMN',@level2name=N'Type'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'공장' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'WhereHouse', @level2type=N'COLUMN',@level2name=N'Factory'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'라인' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'WhereHouse', @level2type=N'COLUMN',@level2name=N'Line'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경일시' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'WhereHouse', @level2type=N'COLUMN',@level2name=N'EventTime'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'변경한사람' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'WhereHouse', @level2type=N'COLUMN',@level2name=N'EventUser'
GO
USE [master]
GO
GO
