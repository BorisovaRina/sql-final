USE ProductionDB;
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Region](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [Code] [varchar](10) NOT NULL,
    [DeliveryMultiplier] [decimal](3,2) DEFAULT 1.0,
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_Region] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[City](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [RegionID] [int] NOT NULL,
    [PostalCode] [varchar](6),
    [Latitude] [decimal](9,6),
    [Longitude] [decimal](9,6),
    CONSTRAINT [PK_City] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_City_Region] FOREIGN KEY([RegionID]) REFERENCES [dbo].[Region]([ID])
);

CREATE TABLE [dbo].[UserRole](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [RoleName] [nvarchar](50) NOT NULL,
    [Description] [nvarchar](255),
    [Permissions] [nvarchar](max),
    CONSTRAINT [PK_UserRole] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[User](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Login] [nvarchar](50) NOT NULL,
    [PasswordHash] [varchar](255) NOT NULL,
    [Email] [nvarchar](255),
    [FirstName] [nvarchar](50),
    [LastName] [nvarchar](50),
    [MiddleName] [nvarchar](50),
    [Phone] [nvarchar](20),
    [IsActive] [bit] DEFAULT 1,
    [CreatedAt] [datetime] DEFAULT GETDATE(),
    [LastLoginAt] [datetime],
    [FailedLoginCount] [int] DEFAULT 0,
    [UserRoleID] [int],
    CONSTRAINT [PK_User] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_User_UserRole] FOREIGN KEY([UserRoleID]) REFERENCES [dbo].[UserRole]([ID])
);

CREATE TABLE [dbo].[Department](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [Description] [nvarchar](255),
    [HeadEmployeeID] [int],
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_Department] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[Position](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](100) NOT NULL,
    [Description] [nvarchar](255),
    [BaseSalary] [decimal](10,2),
    [RequiredExperience] [int],
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_Position] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[Employee](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [PersonalNumber] [varchar](20) NOT NULL,
    [FirstName] [nvarchar](50) NOT NULL,
    [LastName] [nvarchar](50) NOT NULL,
    [MiddleName] [nvarchar](50),
    [BirthDate] [date],
    [PassportSeries] [varchar](4),
    [PassportNumber] [varchar](6),
    [PassportIssueDate] [date],
    [PassportIssuer] [nvarchar](255),
    [BankAccount] [varchar](20),
    [BankBIC] [varchar](9),
    [INN] [varchar](12),
    [SNILS] [varchar](14),
    [Phone] [nvarchar](20),
    [Email] [nvarchar](255),
    [Address] [nvarchar](500),
    [HireDate] [date],
    [FireDate] [date],
    [DepartmentID] [int],
    [PositionID] [int],
    [UserID] [int],
    [HasFamily] [bit],
    [HealthRestrictions] [nvarchar](max),
    [Specialization] [nvarchar](max),
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_Employee] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_Employee_Department] FOREIGN KEY([DepartmentID]) REFERENCES [dbo].[Department]([ID]),
    CONSTRAINT [FK_Employee_Position] FOREIGN KEY([PositionID]) REFERENCES [dbo].[Position]([ID]),
    CONSTRAINT [FK_Employee_User] FOREIGN KEY([UserID]) REFERENCES [dbo].[User]([ID])
);

CREATE TABLE [dbo].[AccessPoint](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [Location] [nvarchar](255),
    [Type] [nvarchar](20),
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_AccessPoint] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[NFCCard](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [CardNumber] [varchar](20) NOT NULL,
    [EmployeeID] [int] NOT NULL,
    [IssueDate] [datetime] DEFAULT GETDATE(),
    [ExpiryDate] [datetime],
    [IsActive] [bit] DEFAULT 1,
    [IsBlocked] [bit] DEFAULT 0,
    CONSTRAINT [PK_NFCCard] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_NFCCard_Employee] FOREIGN KEY([EmployeeID]) REFERENCES [dbo].[Employee]([ID])
);

CREATE TABLE [dbo].[AccessLog](
    [ID] [bigint] IDENTITY(1,1) NOT NULL,
    [EmployeeID] [int] NOT NULL,
    [AccessPointID] [int] NOT NULL,
    [AccessTime] [datetime] NOT NULL,
    [AccessType] [varchar](10),
    [IsSuccessful] [bit] DEFAULT 1,
    [CardNumber] [varchar](20),
    CONSTRAINT [PK_AccessLog] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_AccessLog_Employee] FOREIGN KEY([EmployeeID]) REFERENCES [dbo].[Employee]([ID]),
    CONSTRAINT [FK_AccessLog_AccessPoint] FOREIGN KEY([AccessPointID]) REFERENCES [dbo].[AccessPoint]([ID])
);

CREATE TABLE [dbo].[Shift](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](50) NOT NULL,
    [StartTime] [time] NOT NULL,
    [EndTime] [time] NOT NULL,
    [BreakDuration] [int] DEFAULT 60,
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_Shift] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[WorkSchedule](
    [ID] [bigint] IDENTITY(1,1) NOT NULL,
    [EmployeeID] [int] NOT NULL,
    [WorkDate] [date] NOT NULL,
    [ShiftID] [int] NOT NULL,
    [ActualStartTime] [datetime],
    [ActualEndTime] [datetime],
    [Status] [nvarchar](20),
    [Notes] [nvarchar](255),
    CONSTRAINT [PK_WorkSchedule] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_WorkSchedule_Employee] FOREIGN KEY([EmployeeID]) REFERENCES [dbo].[Employee]([ID]),
    CONSTRAINT [FK_WorkSchedule_Shift] FOREIGN KEY([ShiftID]) REFERENCES [dbo].[Shift]([ID])
);

CREATE TABLE [dbo].[OrderStatus](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [StatusName] [nvarchar](50) NOT NULL,
    [Description] [nvarchar](255),
    [SortOrder] [int],
    [Color] [varchar](7),
    CONSTRAINT [PK_OrderStatus] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[PaymentType](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](50) NOT NULL,
    [Description] [nvarchar](255),
    [RequiresAdvance] [bit] DEFAULT 0,
    [AdvancePercent] [decimal](5,2),
    CONSTRAINT [PK_PaymentType] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[Order](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [OrderNumber] [varchar](20) NOT NULL,
    [AgentID] [int] NOT NULL,
    [ManagerID] [int] NOT NULL,
    [CreateDate] [datetime] DEFAULT GETDATE(),
    [RequiredDate] [date],
    [CompletedDate] [datetime],
    [OrderStatusID] [int] NOT NULL,
    [PaymentTypeID] [int] NOT NULL,
    [TotalAmount] [decimal](15,2),
    [PaidAmount] [decimal](15,2) DEFAULT 0,
    [DiscountPercent] [decimal](5,2) DEFAULT 0,
    [Notes] [nvarchar](255),
    [CancelDate] [datetime],
    CONSTRAINT [PK_Order] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_Order_Agent] FOREIGN KEY([AgentID]) REFERENCES [dbo].[Agent]([ID]),
    CONSTRAINT [FK_Order_Manager] FOREIGN KEY([ManagerID]) REFERENCES [dbo].[Employee]([ID]),
    CONSTRAINT [FK_Order_OrderStatus] FOREIGN KEY([OrderStatusID]) REFERENCES [dbo].[OrderStatus]([ID]),
    CONSTRAINT [FK_Order_PaymentType] FOREIGN KEY([PaymentTypeID]) REFERENCES [dbo].[PaymentType]([ID])
);

CREATE TABLE [dbo].[OrderItem](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [OrderID] [int] NOT NULL,
    [ProductID] [int] NOT NULL,
    [Quantity] [int] NOT NULL,
    [UnitPrice] [decimal](10,2) NOT NULL,
    [TotalPrice] [decimal](15,2) NOT NULL,
    [ProductionStartDate] [datetime],
    [ProductionEndDate] [datetime],
    [QualityCheckDate] [datetime],
    [QualityStatus] [nvarchar](20),
    [QualityNotes] [nvarchar](255),
    CONSTRAINT [PK_OrderItem] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_OrderItem_Order] FOREIGN KEY([OrderID]) REFERENCES [dbo].[Order]([ID]),
    CONSTRAINT [FK_OrderItem_Product] FOREIGN KEY([ProductID]) REFERENCES [dbo].[Product]([ID])
);

CREATE TABLE [dbo].[Workshop](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Number] [int] NOT NULL,
    [Name] [nvarchar](100),
    [Description] [nvarchar](255),
    [MaxCapacity] [int],
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_Workshop] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[Equipment](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [SerialNumber] [varchar](50),
    [WorkshopID] [int] NOT NULL,
    [InstallDate] [date],
    [LastMaintenanceDate] [date],
    [NextMaintenanceDate] [date],
    [Status] [nvarchar](20),
    [RequiredSpecialization] [nvarchar](max),
    CONSTRAINT [PK_Equipment] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_Equipment_Workshop] FOREIGN KEY([WorkshopID]) REFERENCES [dbo].[Workshop]([ID])
);

CREATE TABLE [dbo].[ProductionTask](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [OrderItemID] [int] NOT NULL,
    [WorkshopID] [int] NOT NULL,
    [ResponsibleEmployeeID] [int] NOT NULL,
    [PlannedStartDate] [datetime] NOT NULL,
    [PlannedEndDate] [datetime] NOT NULL,
    [ActualStartDate] [datetime],
    [ActualEndDate] [datetime],
    [Status] [nvarchar](20),
    [Priority] [int] DEFAULT 5,
    [Notes] [nvarchar](max),
    CONSTRAINT [PK_ProductionTask] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_ProductionTask_OrderItem] FOREIGN KEY([OrderItemID]) REFERENCES [dbo].[OrderItem]([ID]),
    CONSTRAINT [FK_ProductionTask_Workshop] FOREIGN KEY([WorkshopID]) REFERENCES [dbo].[Workshop]([ID]),
    CONSTRAINT [FK_ProductionTask_Employee] FOREIGN KEY([ResponsibleEmployeeID]) REFERENCES [dbo].[Employee]([ID])
);

CREATE TABLE [dbo].[Warehouse](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [Address] [nvarchar](255),
    [ResponsibleEmployeeID] [int],
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_Warehouse] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_Warehouse_Employee] FOREIGN KEY([ResponsibleEmployeeID]) REFERENCES [dbo].[Employee]([ID])
);

CREATE TABLE [dbo].[WarehouseZone](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [WarehouseID] [int] NOT NULL,
    [ZoneName] [nvarchar](50) NOT NULL,
    [Temperature] [decimal](4,1),
    [Humidity] [decimal](5,2),
    [IsClimateControlled] [bit] DEFAULT 0,
    CONSTRAINT [PK_WarehouseZone] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_WarehouseZone_Warehouse] FOREIGN KEY([WarehouseID]) REFERENCES [dbo].[Warehouse]([ID])
);

CREATE TABLE [dbo].[MaterialLocation](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [MaterialID] [int] NOT NULL,
    [WarehouseZoneID] [int] NOT NULL,
    [Quantity] [decimal](10,3) NOT NULL,
    [ReservedQuantity] [decimal](10,3) DEFAULT 0,
    [LastUpdateDate] [datetime] DEFAULT GETDATE(),
    CONSTRAINT [PK_MaterialLocation] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_MaterialLocation_Material] FOREIGN KEY([MaterialID]) REFERENCES [dbo].[Material]([ID]),
    CONSTRAINT [FK_MaterialLocation_WarehouseZone] FOREIGN KEY([WarehouseZoneID]) REFERENCES [dbo].[WarehouseZone]([ID])
);

CREATE TABLE [dbo].[SystemLog](
    [ID] [bigint] IDENTITY(1,1) NOT NULL,
    [LogDate] [datetime] DEFAULT GETDATE(),
    [LogLevel] [varchar](10),
    [UserID] [int],
    [Action] [nvarchar](100),
    [TableName] [nvarchar](50),
    [RecordID] [int],
    [OldValues] [nvarchar](max),
    [NewValues] [nvarchar](max),
    [IPAddress] [varchar](45),
    [UserAgent] [nvarchar](255),
    CONSTRAINT [PK_SystemLog] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_SystemLog_User] FOREIGN KEY([UserID]) REFERENCES [dbo].[User]([ID])
);

CREATE TABLE [dbo].[NotificationTemplate](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [Subject] [nvarchar](255),
    [Body] [nvarchar](max),
    [Type] [varchar](20),
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_NotificationTemplate] PRIMARY KEY ([ID])
);

CREATE TABLE [dbo].[Notification](
    [ID] [bigint] IDENTITY(1,1) NOT NULL,
    [TemplateID] [int] NOT NULL,
    [RecipientID] [int] NOT NULL,
    [Subject] [nvarchar](255),
    [Body] [nvarchar](max),
    [Type] [varchar](20),
    [Status] [varchar](20),
    [CreateDate] [datetime] DEFAULT GETDATE(),
    [SendDate] [datetime],
    [ReadDate] [datetime],
    [ErrorMessage] [nvarchar](255),
    CONSTRAINT [PK_Notification] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_Notification_Template] FOREIGN KEY([TemplateID]) REFERENCES [dbo].[NotificationTemplate]([ID])
);

CREATE TABLE [dbo].[ReportTemplate](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Name] [nvarchar](100) NOT NULL,
    [Description] [nvarchar](255),
    [SQLQuery] [nvarchar](max),
    [Parameters] [nvarchar](max),
    [CreatedBy] [int],
    [CreatedDate] [datetime] DEFAULT GETDATE(),
    [IsActive] [bit] DEFAULT 1,
    CONSTRAINT [PK_ReportTemplate] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_ReportTemplate_User] FOREIGN KEY([CreatedBy]) REFERENCES [dbo].[User]([ID])
);

CREATE TABLE [dbo].[AgentSalesPlan](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [AgentID] [int] NOT NULL,
    [Year] [int] NOT NULL,
    [Month] [int] NOT NULL,
    [PlannedAmount] [decimal](15,2),
    [ActualAmount] [decimal](15,2) DEFAULT 0,
    [BonusPercent] [decimal](5,2),
    [CreatedDate] [datetime] DEFAULT GETDATE(),
    CONSTRAINT [PK_AgentSalesPlan] PRIMARY KEY ([ID]),
    CONSTRAINT [FK_AgentSalesPlan_Agent] FOREIGN KEY([AgentID]) REFERENCES [dbo].[Agent]([ID])
);

CREATE TABLE [dbo].[Agent](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](150) NOT NULL,
    [AgentTypeID] [int] NOT NULL,
    [Address] [nvarchar](300) NULL,
    [INN] [varchar](12) NOT NULL,
    [KPP] [varchar](9) NULL,
    [DirectorName] [nvarchar](100) NULL,
    [Phone] [nvarchar](20) NOT NULL,
    [Email] [nvarchar](255) NULL,
    [Logo] [nvarchar](100) NULL,
    [Priority] [int] NOT NULL,
    CONSTRAINT [PK_Agent] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[AgentPriorityHistory](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [AgentID] [int] NOT NULL,
    [ChangeDate] [datetime] NOT NULL,
    [PriorityValue] [int] NOT NULL,
    CONSTRAINT [PK_AgentPriorityHistory] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[AgentType](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](50) NOT NULL,
    [Image] [nvarchar](100) NULL,
    CONSTRAINT [PK_AgentType] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[Material](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](100) NOT NULL,
    [CountInPack] [int] NOT NULL,
    [Unit] [nvarchar](10) NOT NULL,
    [CountInStock] [float] NULL,
    [MinCount] [float] NOT NULL,
    [Description] [nvarchar](max) NULL,
    [Cost] [decimal](10, 2) NOT NULL,
    [Image] [nvarchar](100) NULL,
    [MaterialTypeID] [int] NOT NULL,
    CONSTRAINT [PK_Material] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[MaterialCountHistory](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [MaterialID] [int] NOT NULL,
    [ChangeDate] [datetime] NOT NULL,
    [CountValue] [float] NOT NULL,
    CONSTRAINT [PK_MaterialCountHistory] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[MaterialSupplier](
    [MaterialID] [int] NOT NULL,
    [SupplierID] [int] NOT NULL,
    CONSTRAINT [PK_MaterialSupplier] PRIMARY KEY CLUSTERED ([MaterialID] ASC, [SupplierID] ASC)
);

CREATE TABLE [dbo].[MaterialType](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](50) NOT NULL,
    [DefectedPercent] [float] NOT NULL,
    CONSTRAINT [PK_MaterialType] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[Product](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](100) NOT NULL,
    [ProductTypeID] [int] NULL,
    [ArticleNumber] [nvarchar](10) NOT NULL,
    [Description] [nvarchar](max) NULL,
    [Image] [nvarchar](100) NULL,
    [ProductionPersonCount] [int] NULL,
    [ProductionWorkshopNumber] [int] NULL,
    [MinCostForAgent] [decimal](10, 2) NOT NULL,
    CONSTRAINT [PK_Product] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[ProductCostHistory](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [ProductID] [int] NOT NULL,
    [ChangeDate] [datetime] NOT NULL,
    [CostValue] [decimal](10, 2) NOT NULL,
    CONSTRAINT [PK_ProductCostHistory] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[ProductMaterial](
    [ProductID] [int] NOT NULL,
    [MaterialID] [int] NOT NULL,
    [Count] [float] NULL,
    CONSTRAINT [PK_ProductMaterial] PRIMARY KEY CLUSTERED ([ProductID] ASC, [MaterialID] ASC)
);

CREATE TABLE [dbo].[ProductSale](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [AgentID] [int] NOT NULL,
    [ProductID] [int] NOT NULL,
    [SaleDate] [date] NOT NULL,
    [ProductCount] [int] NOT NULL,
    CONSTRAINT [PK_ProductSale] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[ProductType](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](50) NOT NULL,
    [DefectedPercent] [float] NOT NULL,
    CONSTRAINT [PK_ProductType] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[Shop](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](150) NOT NULL,
    [Address] [nvarchar](300) NULL,
    [AgentID] [int] NOT NULL,
    CONSTRAINT [PK_Shop] PRIMARY KEY CLUSTERED ([ID] ASC)
);

CREATE TABLE [dbo].[Supplier](
    [ID] [int] IDENTITY(1,1) NOT NULL,
    [Title] [nvarchar](150) NOT NULL,
    [INN] [varchar](12) NOT NULL,
    [StartDate] [date] NOT NULL,
    [QualityRating] [int] NULL,
    [SupplierType] [nvarchar](20) NULL,
    CONSTRAINT [PK_Supplier] PRIMARY KEY CLUSTERED ([ID] ASC)
);

ALTER TABLE [dbo].[Agent] WITH CHECK ADD CONSTRAINT [FK_Agent_AgentType] FOREIGN KEY([AgentTypeID]) REFERENCES [dbo].[AgentType] ([ID]);
ALTER TABLE [dbo].[Agent] CHECK CONSTRAINT [FK_Agent_AgentType];
ALTER TABLE [dbo].[AgentPriorityHistory] WITH CHECK ADD CONSTRAINT [FK_AgentPriorityHistory_Agent] FOREIGN KEY([AgentID]) REFERENCES [dbo].[Agent] ([ID]);
ALTER TABLE [dbo].[AgentPriorityHistory] CHECK CONSTRAINT [FK_AgentPriorityHistory_Agent];
ALTER TABLE [dbo].[Material] WITH CHECK ADD CONSTRAINT [FK_Material_MaterialType] FOREIGN KEY([MaterialTypeID]) REFERENCES [dbo].[MaterialType] ([ID]);
ALTER TABLE [dbo].[Material] CHECK CONSTRAINT [FK_Material_MaterialType];
ALTER TABLE [dbo].[MaterialCountHistory] WITH CHECK ADD CONSTRAINT [FK_MaterialCountHistory_Material] FOREIGN KEY([MaterialID]) REFERENCES [dbo].[Material] ([ID]);
ALTER TABLE [dbo].[MaterialCountHistory] CHECK CONSTRAINT [FK_MaterialCountHistory_Material];
ALTER TABLE [dbo].[MaterialSupplier] WITH CHECK ADD CONSTRAINT [FK_MaterialSupplier_Material] FOREIGN KEY([MaterialID]) REFERENCES [dbo].[Material] ([ID]);
ALTER TABLE [dbo].[MaterialSupplier] CHECK CONSTRAINT [FK_MaterialSupplier_Material];
ALTER TABLE [dbo].[MaterialSupplier] WITH CHECK ADD CONSTRAINT [FK_MaterialSupplier_Supplier] FOREIGN KEY([SupplierID]) REFERENCES [dbo].[Supplier] ([ID]);
ALTER TABLE [dbo].[MaterialSupplier] CHECK CONSTRAINT [FK_MaterialSupplier_Supplier];
ALTER TABLE [dbo].[Product] WITH CHECK ADD CONSTRAINT [FK_Product_ProductType] FOREIGN KEY([ProductTypeID]) REFERENCES [dbo].[ProductType] ([ID]);
ALTER TABLE [dbo].[Product] CHECK CONSTRAINT [FK_Product_ProductType];
ALTER TABLE [dbo].[ProductCostHistory] WITH CHECK ADD CONSTRAINT [FK_ProductCostHistory_Product] FOREIGN KEY([ProductID]) REFERENCES [dbo].[Product] ([ID]);
ALTER TABLE [dbo].[ProductCostHistory] CHECK CONSTRAINT [FK_ProductCostHistory_Product];
ALTER TABLE [dbo].[ProductMaterial] WITH CHECK ADD CONSTRAINT [FK_ProductMaterial_Material] FOREIGN KEY([MaterialID]) REFERENCES [dbo].[Material] ([ID]);
ALTER TABLE [dbo].[ProductMaterial] CHECK CONSTRAINT [FK_ProductMaterial_Material];
ALTER TABLE [dbo].[ProductMaterial] WITH CHECK ADD CONSTRAINT [FK_ProductMaterial_Product] FOREIGN KEY([ProductID]) REFERENCES [dbo].[Product] ([ID]);
ALTER TABLE [dbo].[ProductMaterial] CHECK CONSTRAINT [FK_ProductMaterial_Product];
ALTER TABLE [dbo].[ProductSale] WITH CHECK ADD CONSTRAINT [FK_ProductSale_Agent] FOREIGN KEY([AgentID]) REFERENCES [dbo].[Agent] ([ID]);
ALTER TABLE [dbo].[ProductSale] CHECK CONSTRAINT [FK_ProductSale_Agent];
ALTER TABLE [dbo].[ProductSale] WITH CHECK ADD CONSTRAINT [FK_ProductSale_Product] FOREIGN KEY([ProductID]) REFERENCES [dbo].[Product] ([ID]);
ALTER TABLE [dbo].[ProductSale] CHECK CONSTRAINT [FK_ProductSale_Product];
ALTER TABLE [dbo].[Shop] WITH CHECK ADD CONSTRAINT [FK_Shop_Agent] FOREIGN KEY([AgentID]) REFERENCES [dbo].[Agent] ([ID]);
ALTER TABLE [dbo].[Shop] CHECK CONSTRAINT [FK_Shop_Agent];
ALTER TABLE [dbo].[Department] WITH CHECK ADD CONSTRAINT [FK_Department_Employee] FOREIGN KEY([HeadEmployeeID]) REFERENCES [dbo].[Employee]([ID]);
ALTER TABLE [dbo].[Department] CHECK CONSTRAINT [FK_Department_Employee];

INSERT INTO [dbo].[Region] ([Name], [Code], [DeliveryMultiplier], [IsActive])
VALUES
    ('Центральный федеральный округ', 'ЦФО', 1.0, 1),
    ('Северо-Западный федеральный округ', 'СЗФО', 1.2, 1),
    ('Южный федеральный округ', 'ЮФО', 1.1, 1),
    ('Северо-Кавказский федеральный округ', 'СКФО', 1.3, 1),
    ('Приволжский федеральный округ', 'ПФО', 1.1, 1),
    ('Уральский федеральный округ', 'УФО', 1.2, 1),
    ('Сибирский федеральный округ', 'СФО', 1.4, 1),
    ('Дальневосточный федеральный округ', 'ДВФО', 1.6, 1);

INSERT INTO [dbo].[City] ([Name], [RegionID], [PostalCode], [Latitude], [Longitude])
VALUES
    ('Москва', 1, '101000', 55.7558, 37.6176),
    ('Санкт-Петербург', 2, '190000', 59.9311, 30.3609),
    ('Новосибирск', 7, '630000', 55.0084, 82.9357),
    ('Екатеринбург', 6, '620000', 56.8431, 60.6454),
    ('Нижний Новгород', 5, '603000', 56.2965, 43.9361),
    ('Казань', 5, '420000', 55.8304, 49.0661),
    ('Челябинск', 6, '454000', 55.1644, 61.4368),
    ('Омск', 7, '644000', 54.9885, 73.3242),
    ('Самара', 5, '443000', 53.2001, 50.15),
    ('Ростов-на-Дону', 3, '344000', 47.2357, 39.7015),
    ('Уфа', 5, '450000', 54.7388, 55.9721),
    ('Красноярск', 7, '660000', 56.0184, 92.8672),
    ('Воронеж', 1, '394000', 51.6720, 39.1843),
    ('Пермь', 5, '614000', 58.0105, 56.2502),
    ('Волгоград', 3, '400000', 48.7080, 44.5133);

INSERT INTO [dbo].[UserRole] ([RoleName], [Description], [Permissions])
VALUES
    ('Администратор', 'Полный доступ к системе', '{"users": "full", "orders": "full", "reports": "full", "settings": "full"}'),
    ('Менеджер', 'Управление агентами и заказами', '{"agents": "full", "orders": "full", "reports": "read"}'),
    ('Мастер производства', 'Управление производством', '{"production": "full", "materials": "full", "equipment": "read"}'),
    ('Аналитик', 'Работа с отчетами и аналитикой', '{"reports": "full", "analytics": "full", "orders": "read"}'),
    ('Кладовщик', 'Управление складом', '{"materials": "full", "warehouse": "full", "inventory": "full"}'),
    ('Агент', 'Просмотр своих данных', '{"profile": "read", "orders": "own"}'),
    ('Бухгалтер', 'Финансовые операции', '{"payments": "full", "reports": "financial", "agents": "read"}'),
    ('Оператор', 'Базовый доступ', '{"orders": "read", "materials": "read", "reports": "basic"}');

INSERT INTO [dbo].[User] ([Login], [PasswordHash], [Email], [FirstName], [LastName], [MiddleName], [Phone], [IsActive], [UserRoleID])
VALUES
    ('смирнов.к1', 'hash1', 'смирнов.к1@company.ru', 'Кирилл', 'Смирнов', 'Дмитриевич', '+79870631944', 1, 3),
    ('соколов.т2', 'hash2', 'соколов.т2@company.ru', 'Татьяна', 'Соколов', 'Алексеевна', '+79741473243', 1, 4),
    ('михайлова.д3', 'hash3', 'михайлова.д3@company.ru', 'Дмитрий', 'Михайлова', 'Максимович', '+79328426893', 1, 7),
    ('смирнов.а4', 'hash4', 'смирнов.а4@company.ru', 'Алексей', 'Смирнов', 'Максимович', NULL, 1, 7),
    ('попова.а5', 'hash5', 'попова.а5@company.ru', 'Александр', 'Попова', 'Дмитриевич', NULL, 1, 8),
    ('михайлов.к6', 'hash6', 'михайлов.к6@company.ru', 'Кирилл', 'Михайлов', 'Сергеевна', NULL, 1, 5),
    ('соколова.т7', 'hash7', 'соколова.т7@company.ru', 'Татьяна', 'Соколова', 'Сергеевич', NULL, 1, 8),
    ('новикова.е8', 'hash8', 'новикова.е8@company.ru', 'Елена', 'Новикова', 'Александрович', NULL, 1, 4),
    ('михайлова.м9', 'hash9', 'михайлова.м9@company.ru', 'Мария', 'Михайлова', 'Александрович', NULL, 1, 7),
    ('иванова.с10', 'hash10', 'иванова.с10@company.ru', 'Светлана', 'Иванова', 'Андреевна', NULL, 1, 5),
    ('васильев.а11', 'hash11', 'васильев.а11@company.ru', 'Анна', 'Васильев', 'Андреевич', NULL, 1, 2),
    ('петров.м12', 'hash12', 'петров.м12@company.ru', 'Мария', 'Петров', 'Дмитриевич', NULL, 1, 8),
    ('новиков.и13', 'hash13', 'новиков.и13@company.ru', 'Илья', 'Новиков', 'Александрович', NULL, 1, 8),
    ('попова.а14', 'hash14', 'попова.а14@company.ru', 'Алексей', 'Попова', 'Александровна', NULL, 1, 6),
    ('попова.а15', 'hash15', 'попова.а15@company.ru', 'Анна', 'Попова', 'Дмитриевич', NULL, 1, 3),
    ('михайлов.м16', 'hash16', 'михайлов.м16@company.ru', 'Максим', 'Михайлов', 'Алексеевич', NULL, 1, 8),
    ('васильев.е17', 'hash17', 'васильев.е17@company.ru', 'Елена', 'Васильев', 'Сергеевна', NULL, 1, 3),
    ('соколова.и18', 'hash18', 'соколова.и18@company.ru', 'Ирина', 'Соколова', 'Дмитриевич', NULL, 1, 2),
    ('иванов.и19', 'hash19', 'иванов.и19@company.ru', 'Илья', 'Иванов', 'Максимович', NULL, 1, 6),
    ('кузнецова.с20', 'hash20', 'кузнецова.с20@company.ru', 'Сергей', 'Кузнецова', 'Сергеевич', NULL, 1, 2),
    ('соколова.ю21', 'hash21', 'соколова.ю21@company.ru', 'Юлия', 'Соколова', 'Андреевич', NULL, 1, 7),
    ('смирнова.и22', 'hash22', 'смирнова.и22@company.ru', 'Илья', 'Смирнова', 'Алексеевна', NULL, 1, 2),
    ('кузнецов.е23', 'hash23', 'кузнецов.е23@company.ru', 'Екатерина', 'Кузнецов', 'Андреевна', NULL, 1, 3),
    ('михайлова.м24', 'hash24', 'михайлова.м24@company.ru', 'Максим', 'Михайлова', 'Александрович', NULL, 1, 5),
    ('михайлова.а25', 'hash25', 'михайлова.а25@company.ru', 'Андрей', 'Михайлова', 'Андреевна', NULL, 1, 7),
    ('попов.а26', 'hash26', 'попов.а26@company.ru', 'Александр', 'Попов', 'Александровна', NULL, 1, 3),
    ('соколова.с27', 'hash27', 'соколова.с27@company.ru', 'Светлана', 'Соколова', 'Алексеевич', NULL, 1, 3),
    ('иванов.м28', 'hash28', 'иванов.м28@company.ru', 'Мария', 'Иванов', 'Дмитриевич', NULL, 1, 5),
    ('васильев.н29', 'hash29', 'васильев.н29@company.ru', 'Наталья', 'Васильев', 'Александрович', NULL, 1, 2),
    ('васильева.ю30', 'hash30', 'васильева.ю30@company.ru', 'Юлия', 'Васильева', 'Андреевич', NULL, 1, 3),
    ('иванова.с31', 'hash31', 'иванова.с31@company.ru', 'Сергей', 'Иванова', 'Алексеевна', NULL, 1, 4),
    ('попов.а32', 'hash32', 'попов.а32@company.ru', 'Анна', 'Попов', 'Андреевна', NULL, 1, 4),
    ('михайлова.с33', 'hash33', 'михайлова.с33@company.ru', 'Сергей', 'Михайлова', 'Дмитриевна', NULL, 1, 8),
    ('васильева.е34', 'hash34', 'васильева.е34@company.ru', 'Екатерина', 'Васильева', 'Дмитриевич', NULL, 1, 7),
    ('васильев.к35', 'hash35', 'васильев.к35@company.ru', 'Кирилл', 'Васильев', 'Дмитриевич', NULL, 1, 2),
    ('кузнецов.с36', 'hash36', 'кузнецов.с36@company.ru', 'Сергей', 'Кузнецов', 'Сергеевна', NULL, 1, 8),
    ('попова.с37', 'hash37', 'попова.с37@company.ru', 'Светлана', 'Попова', 'Александровна', NULL, 1, 5),
    ('петров.м38', 'hash38', 'петров.м38@company.ru', 'Максим', 'Петров', 'Андреевич', NULL, 1, 7),
    ('михайлова.д39', 'hash39', 'михайлова.д39@company.ru', 'Дмитрий', 'Михайлова', 'Алексеевна', NULL, 1, 6),
    ('васильев.с40', 'hash40', 'васильев.с40@company.ru', 'Сергей', 'Васильев', 'Андреевна', NULL, 1, 3),
    ('петров.к41', 'hash41', 'петров.к41@company.ru', 'Кирилл', 'Петров', 'Александрович', NULL, 1, 8),
    ('соколов.м42', 'hash42', 'соколов.м42@company.ru', 'Мария', 'Соколов', 'Алексеевич', NULL, 1, 3),
    ('васильев.т43', 'hash43', 'васильев.т43@company.ru', 'Татьяна', 'Васильев', 'Андреевич', NULL, 1, 3),
    ('васильев.а44', 'hash44', 'васильев.а44@company.ru', 'Александр', 'Васильев', 'Андреевна', '+79252084164', 1, 2),
    ('федоров.ю45', 'hash45', 'федоров.ю45@company.ru', 'Юлия', 'Федоров', 'Максимович', '+79572332571', 1, 6),
    ('смирнова.м46', 'hash46', 'смирнова.м46@company.ru', 'Мария', 'Смирнова', 'Алексеевна', '+79928962488', 1, 4),
    ('иванов.н47', 'hash47', 'иванов.н47@company.ru', 'Наталья', 'Иванов', 'Дмитриевич', '+79827059173', 1, 6),
    ('соколова.е48', 'hash48', 'соколова.е48@company.ru', 'Елена', 'Соколова', 'Алексеевна', '+79722902224', 1, 6),
    ('федоров.е49', 'hash49', 'федоров.е49@company.ru', 'Елена', 'Федоров', 'Александровна', '+79310267607', 1, 4),
    ('иванова.с50', 'hash50', 'иванова.с50@company.ru', 'Сергей', 'Иванова', 'Дмитриевич', '+79791162393', 1, 8);

INSERT INTO [dbo].[Department] ([Name], [Description], [IsActive])
VALUES
    ('Управление', 'Административные функции', 1),
    ('Производство', 'Изготовление продукции', 1),
    ('Склад', 'Складские операции', 1),
    ('Отдел продаж', 'Работа с агентами', 1),
    ('Аналитический отдел', 'Анализ и планирование', 1),
    ('Бухгалтерия', 'Финансовый учет', 1),
    ('IT-отдел', 'Техническая поддержка', 1),
    ('Отдел кадров', 'Управление персоналом', 1),
    ('Служба безопасности', 'Контроль доступа', 1),
    ('Логистика', 'Доставка и транспорт', 1);

INSERT INTO [dbo].[Position] ([Title], [Description], [BaseSalary], [RequiredExperience], [IsActive])
VALUES
    ('Генеральный директор', 'Руководство компанией', 150000, 60, 1),
    ('Менеджер по продажам', 'Работа с агентами', 65000, 12, 1),
    ('Мастер производства', 'Контроль производства', 75000, 24, 1),
    ('Аналитик', 'Анализ данных', 55000, 6, 1),
    ('Кладовщик', 'Складские операции', 40000, 0, 1),
    ('Бухгалтер', 'Ведение учета', 50000, 12, 1),
    ('Системный администратор', 'IT поддержка', 70000, 24, 1),
    ('HR-менеджер', 'Управление персоналом', 60000, 12, 1),
    ('Охранник', 'Обеспечение безопасности', 35000, 0, 1),
    ('Водитель', 'Доставка продукции', 45000, 12, 1),
    ('Оператор производства', 'Работа на оборудовании', 42000, 3, 1),
    ('Контролер качества', 'Проверка продукции', 48000, 6, 1);

INSERT INTO [dbo].[Employee] ([PersonalNumber], [FirstName], [LastName], [MiddleName], [BirthDate], [HireDate], [DepartmentID], [PositionID], [UserID], [Phone], [Email], [HasFamily], [IsActive])
VALUES
    ('EMP0001', 'Кирилл', 'Смирнов', 'Дмитриевич', '1990-04-20', '2023-10-22', 1, 6, 1, '+79870631944', 'смирнов.к1@company.ru', 1, 1),
    ('EMP0002', 'Татьяна', 'Соколов', 'Алексеевна', '1987-06-25', '2021-05-27', 2, 1, 2, '+79741473243', 'соколов.т2@company.ru', 1, 1),
    ('EMP0003', 'Дмитрий', 'Михайлова', 'Максимович', '1983-01-10', '2019-12-28', 4, 5, 3, '+79328426893', 'михайлова.д3@company.ru', 1, 1),
    ('EMP0004', 'Алексей', 'Смирнов', 'Максимович', '1984-11-09', '2021-02-01', 7, 7, 4, NULL, 'смирнов.а4@company.ru', 0, 1),
    ('EMP0005', 'Александр', 'Попова', 'Дмитриевич', '1990-03-15', '2020-06-15', 2, 11, 5, NULL, 'попова.а5@company.ru', 0, 1),
    ('EMP0006', 'Кирилл', 'Михайлов', 'Сергеевна', '1988-07-22', '2022-01-10', 3, 5, 6, NULL, 'михайлов.к6@company.ru', 0, 1),
    ('EMP0007', 'Татьяна', 'Соколова', 'Сергеевич', '1992-09-30', '2021-03-20', 2, 11, 7, NULL, 'соколова.т7@company.ru', 0, 1),
    ('EMP0008', 'Елена', 'Новикова', 'Александрович', '1985-05-12', '2020-08-05', 5, 4, 8, NULL, 'новикова.е8@company.ru', 0, 1),
    ('EMP0009', 'Мария', 'Михайлова', 'Александрович', '1991-11-25', '2021-07-14', 7, 7, 9, NULL, 'михайлова.м9@company.ru', 0, 1),
    ('EMP0010', 'Светлана', 'Иванова', 'Андреевна', '1989-02-18', '2022-04-22', 3, 5, 10, NULL, 'иванова.с10@company.ru', 0, 1),
    ('EMP0011', 'Анна', 'Васильев', 'Андреевич', '1987-12-05', '2020-09-10', 4, 2, 11, NULL, 'васильев.а11@company.ru', 0, 1),
    ('EMP0012', 'Мария', 'Петров', 'Дмитриевич', '1990-06-20', '2021-11-15', 2, 11, 12, NULL, 'петров.м12@company.ru', 0, 1),
    ('EMP0013', 'Илья', 'Новиков', 'Александрович', '1988-08-14', '2020-02-25', 2, 11, 13, NULL, 'новиков.и13@company.ru', 0, 1),
    ('EMP0014', 'Алексей', 'Попова', 'Александровна', '1986-04-30', '2021-05-10', 4, 6, 14, NULL, 'попова.а14@company.ru', 0, 1),
    ('EMP0015', 'Анна', 'Попова', 'Дмитриевич', '1993-01-22', '2022-03-15', 2, 3, 15, NULL, 'попова.а15@company.ru', 0, 1),
    ('EMP0016', 'Максим', 'Михайлов', 'Алексеевич', '1990-10-10', '2021-08-20', 2, 11, 16, NULL, 'михайлов.м16@company.ru', 0, 1),
    ('EMP0017', 'Елена', 'Васильев', 'Сергеевна', '1987-07-25', '2020-04-12', 2, 3, 17, NULL, 'васильев.е17@company.ru', 0, 1),
    ('EMP0018', 'Ирина', 'Соколова', 'Дмитриевич', '1989-03-18', '2021-06-22', 4, 2, 18, NULL, 'соколова.и18@company.ru', 0, 1),
    ('EMP0019', 'Илья', 'Иванов', 'Максимович', '1988-11-11', '2020-07-30', 10, 6, 19, NULL, 'иванов.и19@company.ru', 0, 1),
    ('EMP0020', 'Сергей', 'Кузнецова', 'Сергеевич', '1986-09-15', '2021-02-28', 4, 2, 20, NULL, 'кузнецова.с20@company.ru', 0, 1),
    ('EMP0021', 'Юлия', 'Соколова', 'Андреевич', '1992-05-20', '2021-09-10', 7, 7, 21, NULL, 'соколова.ю21@company.ru', 0, 1),
    ('EMP0022', 'Илья', 'Смирнова', 'Алексеевна', '1987-08-22', '2020-03-15', 4, 2, 22, NULL, 'смирнова.и22@company.ru', 0, 1),
    ('EMP0023', 'Екатерина', 'Кузнецов', 'Андреевна', '1990-04-10', '2021-01-25', 2, 3, 23, NULL, 'кузнецов.е23@company.ru', 0, 1),
    ('EMP0024', 'Максим', 'Михайлова', 'Александрович', '1988-06-15', '2020-05-20', 3, 5, 24, NULL, 'михайлова.м24@company.ru', 0, 1),
    ('EMP0025', 'Андрей', 'Михайлова', 'Андреевна', '1989-02-28', '2021-07-10', 7, 7, 25, NULL, 'михайлова.а25@company.ru', 0, 1),
    ('EMP0026', 'Александр', 'Попов', 'Александровна', '1991-03-12', '2020-09-15', 2, 3, 26, NULL, 'попов.а26@company.ru', 0, 1),
    ('EMP0027', 'Светлана', 'Соколова', 'Алексеевич', '1987-10-20', '2021-04-22', 2, 3, 27, NULL, 'соколова.с27@company.ru', 0, 1),
    ('EMP0028', 'Мария', 'Иванов', 'Дмитриевич', '1990-07-15', '2020-06-10', 3, 5, 28, NULL, 'иванов.м28@company.ru', 0, 1),
    ('EMP0029', 'Наталья', 'Васильев', 'Александрович', '1988-12-05', '2021-08-20', 4, 2, 29, NULL, 'васильев.н29@company.ru', 0, 1),
    ('EMP0030', 'Юлия', 'Васильева', 'Андреевич', '1989-01-22', '2020-02-15', 2, 3, 30, NULL, 'васильева.ю30@company.ru', 0, 1),
    ('EMP0031', 'Сергей', 'Иванова', 'Алексеевна', '1992-04-10', '2021-05-25', 5, 4, 31, NULL, 'иванова.с31@company.ru', 0, 1),
    ('EMP0032', 'Анна', 'Попов', 'Андреевна', '1987-06-15', '2020-07-30', 5, 4, 32, NULL, 'попов.а32@company.ru', 0, 1),
    ('EMP0033', 'Сергей', 'Михайлова', 'Дмитриевна', '1990-09-20', '2021-03-15', 2, 11, 33, NULL, 'михайлова.с33@company.ru', 0, 1),
    ('EMP0034', 'Екатерина', 'Васильева', 'Дмитриевич', '1988-11-25', '2020-04-22', 7, 7, 34, NULL, 'васильева.е34@company.ru', 0, 1),
    ('EMP0035', 'Кирилл', 'Васильев', 'Дмитриевич', '1989-02-10', '2021-06-15', 4, 2, 35, NULL, 'васильев.к35@company.ru', 0, 1),
    ('EMP0036', 'Сергей', 'Кузнецов', 'Сергеевна', '1991-05-20', '2020-08-20', 2, 11, 36, NULL, 'кузнецов.с36@company.ru', 0, 1),
    ('EMP0037', 'Светлана', 'Попова', 'Александровна', '1987-07-15', '2021-09-10', 3, 5, 37, NULL, 'попова.с37@company.ru', 0, 1),
    ('EMP0038', 'Максим', 'Петров', 'Андреевич', '1990-03-22', '2020-05-25', 7, 7, 38, NULL, 'петров.м38@company.ru', 0, 1),
    ('EMP0039', 'Дмитрий', 'Михайлова', 'Алексеевна', '1988-06-10', '2021-02-15', 10, 6, 39, NULL, 'михайлова.д39@company.ru', 0, 1),
    ('EMP0040', 'Сергей', 'Васильев', 'Андреевна', '1989-08-20', '2020-03-20', 2, 3, 40, NULL, 'васильев.с40@company.ru', 0, 1),
    ('EMP0041', 'Кирилл', 'Петров', 'Александрович', '1991-04-15', '2021-07-22', 2, 11, 41, NULL, 'петров.к41@company.ru', 0, 1),
    ('EMP0042', 'Мария', 'Соколов', 'Алексеевич', '1987-09-10', '2020-06-15', 2, 3, 42, NULL, 'соколов.м42@company.ru', 0, 1),
    ('EMP0043', 'Татьяна', 'Васильев', 'Андреевич', '1990-02-25', '2021-08-10', 2, 3, 43, NULL, 'васильев.т43@company.ru', 0, 1),
    ('EMP0044', 'Александр', 'Васильев', 'Андреевна', '1988-05-20', '2023-07-23', 8, 1, 44, '+79252084164', 'васильев.а44@company.ru', 0, 1),
    ('EMP0045', 'Юлия', 'Федоров', 'Максимович', '1978-11-27', '2020-10-21', 3, 11, 45, '+79572332571', 'федоров.ю45@company.ru', 0, 1),
    ('EMP0046', 'Мария', 'Смирнова', 'Алексеевна', '1993-03-06', '2016-09-03', 5, 7, 46, '+79928962488', 'смирнова.м46@company.ru', 0, 1),
    ('EMP0047', 'Наталья', 'Иванов', 'Дмитриевич', '1974-11-26', '2016-02-21', 10, 6, 47, '+79827059173', 'иванов.н47@company.ru', 0, 1),
    ('EMP0048', 'Елена', 'Соколова', 'Алексеевна', '1972-04-07', '2020-04-13', 8, 5, 48, '+79722902224', 'соколова.е48@company.ru', 0, 1),
    ('EMP0049', 'Елена', 'Федоров', 'Александровна', '1973-03-05', '2020-04-11', 5, 10, 49, '+79310267607', 'федоров.е49@company.ru', 1, 1),
    ('EMP0050', 'Сергей', 'Иванова', 'Дмитриевич', '1992-09-01', '2020-01-18', 5, 2, 50, '+79791162393', 'иванова.с50@company.ru', 1, 1);

INSERT INTO [dbo].[AccessPoint] ([Name], [Location], [Type], [IsActive])
VALUES
    ('Главный вход', 'Административное здание - главный вход', 'Turnstile', 1),
    ('Вход в цех №1', 'Производственный корпус - цех 1', 'Door', 1),
    ('Вход в цех №2', 'Производственный корпус - цех 2', 'Door', 1),
    ('Вход в цех №3', 'Производственный корпус - цех 3', 'Door', 1),
    ('Склад сырья', 'Складской комплекс - входная зона', 'Door', 1),
    ('Склад готовой продукции', 'Складской комплекс - отгрузочная зона', 'Door', 1),
    ('Административная зона', 'Офисное здание - 2 этаж', 'Door', 1),
    ('Лаборатория', 'Производственный корпус - лаборатория', 'Door', 1),
    ('Парковка', 'Территория предприятия - шлагбаум', 'Gate', 1),
    ('Столовая', 'Административное здание - столовая', 'Door', 1);

INSERT INTO [dbo].[Shift] ([Name], [StartTime], [EndTime], [BreakDuration], [IsActive])
VALUES
    ('Дневная смена', '08:00:00', '17:00:00', 60, 1),
    ('Ночная смена', '20:00:00', '05:00:00', 60, 1),
    ('Сокращенная смена', '09:00:00', '15:00:00', 30, 1),
    ('Удлиненная смена', '07:00:00', '19:00:00', 90, 1),
    ('Гибкая смена', '10:00:00', '18:00:00', 60, 1);

INSERT INTO [dbo].[OrderStatus] ([StatusName], [Description], [SortOrder], [Color])
VALUES
    ('Новый', 'Заявка создана', 1, '#007bff'),
    ('На рассмотрении', 'Заявка рассматривается менеджером', 2, '#ffc107'),
    ('Подтвержден', 'Заявка подтверждена и ожидает оплаты', 3, '#17a2b8'),
    ('Оплачен', 'Получена предоплата', 4, '#28a745'),
    ('В производстве', 'Продукция запущена в производство', 5, '#fd7e14'),
    ('Готов к отгрузке', 'Производство завершено', 6, '#20c997'),
    ('Отгружен', 'Продукция отгружена', 7, '#6f42c1'),
    ('Доставлен', 'Продукция доставлена агенту', 8, '#198754'),
    ('Завершен', 'Заказ полностью выполнен', 9, '#28a745'),
    ('Отменен', 'Заказ отменен', 99, '#dc3545');

INSERT INTO [dbo].[PaymentType] ([Name], [Description], [RequiresAdvance], [AdvancePercent])
VALUES
    ('Безналичный расчет', 'Перевод на расчетный счет', 1, 30.00),
    ('Наличный расчет', 'Оплата наличными при получении', 0, 0.00),
    ('Банковская карта', 'Оплата картой при получении', 0, 0.00),
    ('Рассрочка', 'Оплата в рассрочку', 1, 50.00),
    ('Постоплата', 'Оплата после доставки', 0, 0.00);

INSERT INTO [dbo].[Workshop] ([Number], [Name], [Description], [MaxCapacity], [IsActive])
VALUES
    (1, 'Цех подготовки материалов', 'Обработка и подготовка сырья', 20, 1),
    (2, 'Цех основного производства', 'Изготовление продукции', 30, 1),
    (3, 'Цех упаковки', 'Упаковка готовой продукции', 15, 1),
    (4, 'Цех контроля качества', 'Проверка качества продукции', 10, 1),
    (5, 'Экспериментальный цех', 'Разработка новой продукции', 8, 1);

INSERT INTO [dbo].[Equipment] ([Name], [SerialNumber], [WorkshopID], [Status], [RequiredSpecialization])
VALUES
    ('Станок токарный ТВ-320', 'SN001234', 1, 'Working', '["токарные работы"]'),
    ('Фрезерный станок ФС-250', 'SN001235', 1, 'Working', '["фрезерные работы"]'),
    ('Линия сборки ЛС-100', 'SN002001', 2, 'Working', '["сборка"]'),
    ('Пресс гидравлический ПГ-500', 'SN002002', 2, 'Working', '["прессование"]'),
    ('Упаковочная машина УМ-50', 'SN003001', 3, 'Working', '["упаковка"]'),
    ('Конвейер упаковки КУ-200', 'SN003002', 3, 'Working', '["упаковка"]'),
    ('Спектрометр анализа СА-М1', 'SN004001', 4, 'Working', '["контроль качества"]'),
    ('Микроскоп цифровой МЦ-100', 'SN004002', 4, 'Working', '["контроль качества"]'),
    ('3D принтер Прототип-1', 'SN005001', 5, 'Maintenance', '["3D печать"]'),
    ('Лазерный гравер ЛГ-20', 'SN005002', 5, 'Working', '["гравировка"]');

INSERT INTO [dbo].[Warehouse] ([Name], [Address], [ResponsibleEmployeeID], [IsActive])
VALUES
    ('Основной склад', 'Складской комплекс корпус А', 25, 1),
    ('Склад готовой продукции', 'Складской комплекс корпус Б', 26, 1),
    ('Временный склад', 'Производственная площадка участок 3', 27, 1);

INSERT INTO [dbo].[WarehouseZone] ([WarehouseID], [ZoneName], [Temperature], [Humidity], [IsClimateControlled])
VALUES
    (1, 'Зона А1', 20.0, 45.0, 1),
    (1, 'Зона А2', 18.0, 40.0, 1),
    (1, 'Зона А3', 22.0, 50.0, 0),
    (2, 'Зона Б1', 20.0, 45.0, 1),
    (2, 'Зона Б2', 20.0, 45.0, 1),
    (3, 'Зона В1', 15.0, 60.0, 0);

INSERT INTO [dbo].[MaterialType] ([Title], [DefectedPercent])
VALUES 
    ('Гранулы', 0.0),
    ('Краски', 0.0),
    ('Нитки', 0.0);

INSERT INTO [dbo].[Supplier] ([Title], [INN], [StartDate], [QualityRating], [SupplierType])
VALUES
    ('ГаражТелекомГор', '1718185951', '2011-12-20', 36, 'МКК'),
    ('Компания Омск', '1878504395', '2012-09-13', 2, 'ОАО'),
    ('ГорМонтаж', '1564667734', '2016-12-23', 79, 'ООО'),
    ('Микро', '2293562756', '2019-05-27', 64, 'МКК'),
    ('Электро', '1755853973', '2015-06-16', 14, 'ЗАО'),
    ('Компания Мотор', '1429908355', '2010-12-27', 50, 'ООО'),
    ('Асбоцем', '1944834477', '2011-04-10', 20, 'МФО'),
    ('ВостокМети', '1488487851', '2012-03-13', 58, 'ООО'),
    ('МясКрепТеле', '2152486844', '2018-11-11', 59, 'ПАО'),
    ('Софт', '1036521658', '2011-11-23', 67, 'МКК'),
    ('Компания СервисМикроО', '1178826599', '2012-07-07', 5, 'ООО'),
    ('ИнфоГазМотор', '1954050214', '2011-07-23', 42, 'ОАО'),
    ('Монтаж', '1163880101', '2016-05-23', 10, 'ОАО'),
    ('ЭлектроЦвет', '1654184411', '2015-06-25', 3, 'ОАО'),
    ('Компания НефтьITИнф', '1685247455', '2017-03-09', 85, 'ООО'),
    ('ТомскНефть', '1002996016', '2015-05-07', 95, 'ООО'),
    ('ТомскТяжРеч', '1102143492', '2014-12-22', 36, 'МФО'),
    ('УралХме', '2291253256', '2015-05-22', 82, 'ООО'),
    ('ВодРыб', '1113468466', '2011-11-25', 21, 'ЗАО'),
    ('УралСервисМон', '1892306757', '2016-12-20', 26, 'МКК'),
    ('Казань', '1965011544', '2015-03-16', 51, 'ОАО'),
    ('Cиб', '1949139718', '2011-11-28', 95, 'ОАО'),
    ('ГаражГазМ', '1740623312', '2011-11-20', 86, 'ОАО'),
    ('МобайлДизайнОмск', '1014490629', '2019-10-28', 73, 'ООО'),
    ('ЖелДорГаз', '1255275062', '2014-09-04', 76, 'МФО'),
    ('ТверьБухГаз', '2167673760', '2013-11-13', 9, 'ОАО'),
    ('ТелекомТранс', '2200735978', '2015-01-11', 8, 'ОАО'),
    ('ГаражГлав', '1404774111', '2013-06-28', 89, 'МКК'),
    ('Компания К', '1468114280', '2018-12-07', 70, 'ПАО'),
    ('ТяжЛифтВостокС', '1032089879', '2012-08-13', 66, 'ОАО'),
    ('Компания Во', '2027005945', '2016-06-22', 11, 'ПАО'),
    ('МоторКаз', '1076279398', '2015-08-23', 37, 'ОАО'),
    ('Сервис', '2031832854', '2011-11-25', 25, 'ОАО'),
    ('ЮпитерТомс', '1551173338', '2011-07-28', 60, 'ПАО'),
    ('Мор', '1906157177', '2011-03-06', 82, 'МКК'),
    ('СеверТехВостокЛизинг', '1846812080', '2011-02-26', 30, 'ООО'),
    ('ЦементОбл', '2021607106', '2015-10-03', 42, 'ООО'),
    ('Компания КазаньАвтоCиб', '1371692583', '2015-10-19', 23, 'МКК'),
    ('ГаражХозФлот', '2164720385', '2018-08-28', 7, 'ОАО'),
    ('Компания МорМетал', '1947163072', '2013-11-18', 33, 'ООО'),
    ('ГлавРыб', '1426268088', '2018-11-09', 46, 'МФО'),
    ('CибCибОрио', '1988313615', '2018-01-13', 95, 'ООО'),
    ('ТелеРыбХм', '2299034130', '2012-02-10', 3, 'ООО'),
    ('ГлавАвтоГазТрест', '2059691335', '2014-08-04', 18, 'МФО'),
    ('ТяжКазаньБашкир', '1794419510', '2015-12-22', 85, 'ПАО'),
    ('Асбоцемент', '1650212184','2015-10-25', 65, 'ООО'),
    ('ТехноПром', '1234567890', '2014-03-15', 75, 'ПАО'),
    ('СеверМеталл', '1987654321', '2013-07-10', 80, 'ООО'),
    ('ПромИнвест', '1456789012', '2016-01-20', 90, 'МКК'),
    ('ЭкоРесурс', '1678901234', '2017-04-12', 70, 'ЗАО');

INSERT INTO [dbo].[AgentType] ([Title], [Image])
VALUES
    ('Дистрибьютор', 'distributor.png'),
    ('Розничный магазин', 'retail.png'),
    ('Оптовый покупатель', 'wholesale.png'),
    ('Партнер', 'partner.png'),
    ('Прямой клиент', 'direct.png');

INSERT INTO [dbo].[Agent] ([Title], [AgentTypeID], [Address], [INN], [KPP], [DirectorName], [Phone], [Email], [Logo], [Priority])
VALUES
    ('ООО Прогресс', 1, 'Москва, ул. Ленина, 10', '1234567890', '123456789', 'Иванов И.И.', '+79001234567', 'progress@company.ru', 'progress_logo.png', 1),
    ('ИП Сидоров', 2, 'Санкт-Петербург, ул. Мира, 5', '9876543210', NULL, 'Сидоров П.П.', '+79009876543', 'sidorov@company.ru', 'sidorov_logo.png', 2),
    ('ЗАО Альфа', 3, 'Новосибирск, ул. Советская, 15', '4567891234', '456789123', 'Петров А.А.', '+79005678901', 'alpha@company.ru', 'alpha_logo.png', 3),
    ('ООО Бета', 4, 'Екатеринбург, ул. Победы, 20', '7891234567', '789123456', 'Кузнецов В.В.', '+79003456789', 'beta@company.ru', 'beta_logo.png', 4),
    ('ООО Гамма', 5, 'Казань, ул. Центральная, 25', '3216549870', '321654987', 'Смирнов Д.Д.', '+79007891234', 'gamma@company.ru', 'gamma_logo.png', 5);

INSERT INTO [dbo].[AgentPriorityHistory] ([AgentID], [ChangeDate], [PriorityValue])
VALUES
    (1, '2023-01-10', 1),
    (1, '2023-06-15', 2),
    (2, '2023-02-20', 2),
    (3, '2023-03-05', 3),
    (4, '2023-04-10', 4);

INSERT INTO [dbo].[Material] ([Title], [CountInPack], [Unit], [CountInStock], [MinCount], [Description], [Cost], [Image], [MaterialTypeID])
VALUES
    ('Пластиковые гранулы', 1000, 'кг', 5000, 1000, 'Гранулы для литья пластика', 150.00, 'granules.png', 1),
    ('Краска акриловая', 50, 'л', 2000, 500, 'Краска для покрытия изделий', 300.00, 'paint.png', 2),
    ('Нитки полиэстер', 100, 'м', 10000, 2000, 'Полиэстеровые нитки для шитья', 50.00, 'thread.png', 3),
    ('Металлические листы', 10, 'шт', 1000, 200, 'Листы стали для конструкций', 500.00, 'metal.png', 1),
    ('Резиновые уплотнители', 500, 'шт', 5000, 1000, 'Уплотнители для сборки', 20.00, 'rubber.png', 1);

INSERT INTO [dbo].[MaterialCountHistory] ([MaterialID], [ChangeDate], [CountValue])
VALUES
    (1, '2023-01-15', 5000),
    (1, '2023-02-20', 4500),
    (2, '2023-01-10', 2000),
    (3, '2023-03-05', 10000),
    (4, '2023-04-12', 1000);

INSERT INTO [dbo].[MaterialSupplier] ([MaterialID], [SupplierID])
VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (3, 4),
    (4, 5);

INSERT INTO [dbo].[ProductType] ([Title], [DefectedPercent])
VALUES
    ('Электроника', 2.5),
    ('Механика', 1.8),
    ('Пластиковые изделия', 1.2),
    ('Тканевые изделия', 0.9),
    ('Металлоконструкции', 1.5);

INSERT INTO [dbo].[Product] ([Title], [ProductTypeID], [ArticleNumber], [Description], [Image], [ProductionPersonCount], [ProductionWorkshopNumber], [MinCostForAgent])
VALUES
    ('Электронный модуль', 1, 'EM001', 'Модуль для электроники', 'module.png', 5, 2, 1000.00),
    ('Механизм привода', 2, 'MD002', 'Привод для механизмов', 'drive.png', 3, 2, 800.00),
    ('Пластиковый корпус', 3, 'PC003', 'Корпус для устройств', 'case.png', 2, 1, 200.00),
    ('Тканевый чехол', 4, 'TC004', 'Чехол для защиты', 'cover.png', 2, 3, 150.00),
    ('Металлическая рама', 5, 'MR005', 'Рама для конструкции', 'frame.png', 4, 2, 1200.00);

INSERT INTO [dbo].[ProductCostHistory] ([ProductID], [ChangeDate], [CostValue])
VALUES
    (1, '2023-01-10', 1000.00),
    (1, '2023-06-15', 1050.00),
    (2, '2023-02-20', 800.00),
    (3, '2023-03-05', 200.00),
    (4, '2023-04-10', 150.00);

INSERT INTO [dbo].[ProductMaterial] ([ProductID], [MaterialID], [Count])
VALUES
    (1, 1, 2.5),
    (1, 2, 0.5),
    (2, 4, 1.0),
    (3, 1, 1.0),
    (4, 3, 5.0);

INSERT INTO [dbo].[ProductSale] ([AgentID], [ProductID], [SaleDate], [ProductCount])
VALUES
    (1, 1, '2023-01-15', 100),
    (2, 2, '2023-02-20', 50),
    (3, 3, '2023-03-10', 200),
    (4, 4, '2023-04-15', 150),
    (5, 5, '2023-05-20', 80);

INSERT INTO [dbo].[Shop] ([Title], [Address], [AgentID])
VALUES
    ('Прогресс-Москва', 'Москва, ул. Ленина, 12', 1),
    ('Сидоров-СПб', 'Санкт-Петербург, ул. Мира, 7', 2),
    ('Альфа-Новосибирск', 'Новосибирск, ул. Советская, 18', 3),
    ('Бета-Екатеринбург', 'Екатеринбург, ул. Победы, 22', 4),
    ('Гамма-Казань', 'Казань, ул. Центральная, 27', 5);

INSERT INTO [dbo].[Order] ([OrderNumber], [AgentID], [ManagerID], [CreateDate], [RequiredDate], [OrderStatusID], [PaymentTypeID], [TotalAmount], [PaidAmount], [DiscountPercent], [Notes])
VALUES
    ('ORD001', 1, 1, '2023-01-10', '2023-02-10', 1, 1, 10000.00, 3000.00, 5.00, 'Срочный заказ'),
    ('ORD002', 2, 2, '2023-02-15', '2023-03-15', 2, 2, 5000.00, 0.00, 0.00, NULL),
    ('ORD003', 3, 3, '2023-03-20', '2023-04-20', 3, 3, 20000.00, 0.00, 10.00, 'Крупный заказ'),
    ('ORD004', 4, 4, '2023-04-25', '2023-05-25', 4, 4, 15000.00, 7500.00, 0.00, NULL),
    ('ORD005', 5, 5, '2023-05-30', '2023-06-30', 5, 5, 8000.00, 0.00, 0.00, 'Экспериментальный заказ');

INSERT INTO [dbo].[OrderItem] ([OrderID], [ProductID], [Quantity], [UnitPrice], [TotalPrice], [QualityStatus], [QualityNotes])
VALUES
    (1, 1, 10, 1000.00, 10000.00, 'Passed', NULL),
    (2, 2, 5, 800.00, 4000.00, 'Pending', NULL),
    (3, 3, 100, 200.00, 20000.00, 'Passed', 'Проверено лабораторией'),
    (4, 4, 50, 150.00, 7500.00, 'Failed', 'Недостаточная прочность'),
    (5, 5, 20, 1200.00, 24000.00, 'Passed', NULL);

INSERT INTO [dbo].[ProductionTask] ([OrderItemID], [WorkshopID], [ResponsibleEmployeeID], [PlannedStartDate], [PlannedEndDate], [Status], [Priority], [Notes])
VALUES
    (1, 2, 1, '2023-01-15', '2023-01-20', 'In Progress', 5, 'Срочное выполнение'),
    (2, 2, 2, '2023-02-20', '2023-02-25', 'Planned', 4, NULL),
    (3, 1, 3, '2023-03-25', '2023-03-30', 'Completed', 3, 'Проверено'),
    (4, 3, 4, '2023-04-30', '2023-05-05', 'Failed', 2, 'Требуется доработка'),
    (5, 2, 5, '2023-06-05', '2023-06-10', 'Planned', 1, NULL);

INSERT INTO [dbo].[MaterialLocation] ([MaterialID], [WarehouseZoneID], [Quantity], [ReservedQuantity])
VALUES
    (1, 1, 5000.000, 1000.000),
    (2, 2, 2000.000, 500.000),
    (3, 3, 10000.000, 2000.000),
    (4, 4, 1000.000, 200.000),
    (5, 5, 5000.000, 1000.000);

INSERT INTO [dbo].[SystemLog] ([LogDate], [LogLevel], [UserID], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [UserAgent])
VALUES
    ('2023-01-10', 'INFO', 1, 'CREATE', 'Order', 1, NULL, '{"OrderNumber": "ORD001"}', '192.168.1.1', 'Mozilla/5.0'),
    ('2023-02-15', 'INFO', 2, 'UPDATE', 'Order', 2, '{"StatusID": 1}', '{"StatusID": 2}', '192.168.1.2', 'Mozilla/5.0'),
    ('2023-03-20', 'ERROR', 3, 'CREATE', 'OrderItem', 3, NULL, NULL, '192.168.1.3', 'Mozilla/5.0'),
    ('2023-04-25', 'INFO', 4, 'DELETE', 'Order', 4, '{"OrderNumber": "ORD004"}', NULL, '192.168.1.4', 'Mozilla/5.0'),
    ('2023-05-30', 'INFO', 5, 'UPDATE', 'Material', 5, '{"CountInStock": 5000}', '{"CountInStock": 4500}', '192.168.1.5', 'Mozilla/5.0');

INSERT INTO [dbo].[NotificationTemplate] ([Name], [Subject], [Body], [Type], [IsActive])
VALUES
    ('OrderCreated', 'Новый заказ создан', 'Уважаемый {User}, создан новый заказ #{OrderNumber}.', 'Email', 1),
    ('OrderStatusChanged', 'Изменение статуса заказа', 'Статус заказа #{OrderNumber} изменен на {Status}.', 'Email', 1),
    ('MaterialLow', 'Низкий уровень материала', 'Материал {Material} ниже минимального уровня.', 'SMS', 1),
    ('TaskAssigned', 'Назначена задача', 'Вам назначена задача #{TaskID} в цеху {Workshop}.', 'Email', 1),
    ('QualityIssue', 'Проблема с качеством', 'Обнаружена проблема с качеством в заказе #{OrderNumber}.', 'Email', 1);

INSERT INTO [dbo].[Notification] ([TemplateID], [RecipientID], [Subject], [Body], [Type], [Status], [CreateDate], [SendDate], [ReadDate], [ErrorMessage])
VALUES
    (1, 1, 'Новый заказ создан', 'Уважаемый Кирилл, создан новый заказ #ORD001.', 'Email', 'Sent', '2023-01-10', '2023-01-10', '2023-01-11', NULL),
    (2, 2, 'Изменение статуса заказа', 'Статус заказа #ORD002 изменен на На рассмотрении.', 'Email', 'Sent', '2023-02-15', '2023-02-15', NULL, NULL),
    (3, 3, 'Низкий уровень материала', 'Материал Пластиковые гранулы ниже минимального уровня.', 'SMS', 'Failed', '2023-03-20', NULL, NULL, 'Invalid phone number'),
    (4, 4, 'Назначена задача', 'Вам назначена задача #1 в цеху Цех основного производства.', 'Email', 'Sent', '2023-04-25', '2023-04-25', '2023-04-26', NULL),
    (5, 5, 'Проблема с качеством', 'Обнаружена проблема с качеством в заказе #ORD004.', 'Email', 'Sent', '2023-05-30', '2023-05-30', NULL, NULL);

INSERT INTO [dbo].[ReportTemplate] ([Name], [Description], [SQLQuery], [Parameters], [CreatedBy], [IsActive])
VALUES
    ('Продажи по агентам', 'Отчет о продажах по агентам за период', 'SELECT a.Title, SUM(oi.TotalPrice) as TotalSales FROM [Order] o JOIN OrderItem oi ON o.ID = oi.OrderID JOIN Agent a ON o.AgentID = a.ID WHERE o.CreateDate BETWEEN @StartDate AND @EndDate GROUP BY a.Title', '{"StartDate": "date", "EndDate": "date"}', 1, 1),
    ('Остатки материалов', 'Отчет об остатках материалов на складе', 'SELECT m.Title, ml.Quantity FROM Material m JOIN MaterialLocation ml ON m.ID = ml.MaterialID WHERE ml.Quantity > 0', '{}', 2, 1),
    ('Производственные задачи', 'Список активных производственных задач', 'SELECT pt.ID, pt.Status, w.Name FROM ProductionTask pt JOIN Workshop w ON pt.WorkshopID = w.ID WHERE pt.Status = ''In Progress''', '{}', 3, 1),
    ('Качество продукции', 'Отчет о качестве продукции', 'SELECT oi.QualityStatus, COUNT(*) as Count FROM OrderItem oi GROUP BY oi.QualityStatus', '{}', 4, 1),
    ('Статус заказов', 'Отчет о статусе заказов', 'SELECT os.StatusName, COUNT(*) as Count FROM [Order] o JOIN OrderStatus os ON o.OrderStatusID = os.ID GROUP BY os.StatusName', '{}', 5, 1);

INSERT INTO [dbo].[AgentSalesPlan] ([AgentID], [Year], [Month], [PlannedAmount], [ActualAmount], [BonusPercent])
VALUES
    (1, 2023, 1, 100000.00, 95000.00, 5.00),
    (2, 2023, 2, 50000.00, 45000.00, 3.00),
    (3, 2023, 3, 200000.00, 180000.00, 7.00),
    (4, 2023, 4, 150000.00, 140000.00, 4.00),
    (5, 2023, 5, 80000.00, 75000.00, 2.00);

INSERT INTO [dbo].[NFCCard] ([CardNumber], [EmployeeID], [IssueDate], [ExpiryDate], [IsActive], [IsBlocked])
VALUES
    ('NFC001', 1, '2023-01-10', '2024-01-10', 1, 0),
    ('NFC002', 2, '2023-02-15', '2024-02-15', 1, 0),
    ('NFC003', 3, '2023-03-20', '2024-03-20', 1, 0),
    ('NFC004', 4, '2023-04-25', '2024-04-25', 1, 0),
    ('NFC005', 5, '2023-05-30', '2024-05-30', 1, 0);

INSERT INTO [dbo].[AccessLog] ([EmployeeID], [AccessPointID], [AccessTime], [AccessType], [IsSuccessful], [CardNumber])
VALUES
    (1, 1, '2023-01-10 08:00:00', 'Entry', 1, 'NFC001'),
    (2, 2, '2023-02-15 09:00:00', 'Entry', 1, 'NFC002'),
    (3, 3, '2023-03-20 10:00:00', 'Entry', 0, 'NFC003'),
    (4, 4, '2023-04-25 11:00:00', 'Exit', 1, 'NFC004'),
    (5, 5, '2023-05-30 12:00:00', 'Entry', 1, 'NFC005');

INSERT INTO [dbo].[WorkSchedule] ([EmployeeID], [WorkDate], [ShiftID], [ActualStartTime], [ActualEndTime], [Status], [Notes])
VALUES
    (1, '2023-01-10', 1, '2023-01-10 08:00:00', '2023-01-10 17:00:00', 'Completed', NULL),
    (2, '2023-02-15', 2, '2023-02-15 20:00:00', '2023-02-16 05:00:00', 'Completed', NULL),
    (3, '2023-03-20', 3, '2023-03-20 09:00:00', '2023-03-20 15:00:00', 'Completed', NULL),
    (4, '2023-04-25', 4, '2023-04-25 07:00:00', '2023-04-25 19:00:00', 'Completed', 'Отработано сверхурочно'),
    (5, '2023-05-30', 5, '2023-05-30 10:00:00', '2023-05-30 18:00:00', 'Completed', NULL);

SELECT * FROM [dbo].[Region];
SELECT * FROM [dbo].[City];
SELECT * FROM [dbo].[UserRole];
SELECT * FROM [dbo].[User];
SELECT * FROM [dbo].[Department];
SELECT * FROM [dbo].[Position];
SELECT * FROM [dbo].[Employee];
SELECT * FROM [dbo].[AccessPoint];
SELECT * FROM [dbo].[NFCCard];
SELECT * FROM [dbo].[AccessLog];
SELECT * FROM [dbo].[Shift];
SELECT * FROM [dbo].[WorkSchedule];
SELECT * FROM [dbo].[OrderStatus];
SELECT * FROM [dbo].[PaymentType];
SELECT * FROM [dbo].[Order];
SELECT * FROM [dbo].[OrderItem];
SELECT * FROM [dbo].[Workshop];
SELECT * FROM [dbo].[Equipment];
SELECT * FROM [dbo].[ProductionTask];
SELECT * FROM [dbo].[Warehouse];
SELECT * FROM [dbo].[WarehouseZone];
SELECT * FROM [dbo].[MaterialLocation];
SELECT * FROM [dbo].[SystemLog];
SELECT * FROM [dbo].[NotificationTemplate];
SELECT * FROM [dbo].[Notification];
SELECT * FROM [dbo].[ReportTemplate];
SELECT * FROM [dbo].[AgentSalesPlan];
SELECT * FROM [dbo].[Agent];
SELECT * FROM [dbo].[AgentPriorityHistory];
SELECT * FROM [dbo].[AgentType];
SELECT * FROM [dbo].[Material];
SELECT * FROM [dbo].[MaterialCountHistory];
SELECT * FROM [dbo].[MaterialSupplier];
SELECT * FROM [dbo].[MaterialType];
SELECT * FROM [dbo].[Product];
SELECT * FROM [dbo].[ProductCostHistory];
SELECT * FROM [dbo].[ProductMaterial];
SELECT * FROM [dbo].[ProductSale];
SELECT * FROM [dbo].[ProductType];
SELECT * FROM [dbo].[Shop];
SELECT * FROM [dbo].[Supplier];


/*
-- Dropping tables in reverse order of dependencies to avoid foreign key constraint issues

-- Drop AgentSalesPlan
DROP TABLE [dbo].[AgentSalesPlan];

-- Drop ReportTemplate
DROP TABLE [dbo].[ReportTemplate];

-- Drop Notification
DROP TABLE [dbo].[Notification];

-- Drop NotificationTemplate
DROP TABLE [dbo].[NotificationTemplate];

-- Drop SystemLog
DROP TABLE [dbo].[SystemLog];

-- Drop MaterialLocation
DROP TABLE [dbo].[MaterialLocation];

-- Drop WarehouseZone
DROP TABLE [dbo].[WarehouseZone];

-- Drop Warehouse
DROP TABLE [dbo].[Warehouse];

-- Drop ProductionTask
DROP TABLE [dbo].[ProductionTask];

-- Drop Equipment
DROP TABLE [dbo].[Equipment];

-- Drop Workshop
DROP TABLE [dbo].[Workshop];

-- Drop OrderItem
DROP TABLE [dbo].[OrderItem];

-- Drop Order
DROP TABLE [dbo].[Order];

-- Drop PaymentType
DROP TABLE [dbo].[PaymentType];

-- Drop OrderStatus
DROP TABLE [dbo].[OrderStatus];

-- Drop WorkSchedule
DROP TABLE [dbo].[WorkSchedule];

-- Drop Shift
DROP TABLE [dbo].[Shift];

-- Drop AccessLog
DROP TABLE [dbo].[AccessLog];

-- Drop NFCCard
DROP TABLE [dbo].[NFCCard];

-- Drop AccessPoint
DROP TABLE [dbo].[AccessPoint];

-- Drop Employee
DROP TABLE [dbo].[Employee];

-- Drop Position
DROP TABLE [dbo].[Position];

-- Drop Department
DROP TABLE [dbo].[Department];

-- Drop User
DROP TABLE [dbo].[User];

-- Drop UserRole
DROP TABLE [dbo].[UserRole];

-- Drop City
DROP TABLE [dbo].[City];

-- Drop Region
DROP TABLE [dbo].[Region];

-- Drop Shop
DROP TABLE [dbo].[Shop];

-- Drop ProductSale
DROP TABLE [dbo].[ProductSale];

-- Drop ProductMaterial
DROP TABLE [dbo].[ProductMaterial];

-- Drop ProductCostHistory
DROP TABLE [dbo].[ProductCostHistory];

-- Drop Product
DROP TABLE [dbo].[Product];

-- Drop ProductType
DROP TABLE [dbo].[ProductType];

-- Drop MaterialSupplier
DROP TABLE [dbo].[MaterialSupplier];

-- Drop MaterialCountHistory
DROP TABLE [dbo].[MaterialCountHistory];

-- Drop Material
DROP TABLE [dbo].[Material];

-- Drop MaterialType
DROP TABLE [dbo].[MaterialType];

-- Drop AgentPriorityHistory
DROP TABLE [dbo].[AgentPriorityHistory];

-- Drop Agent
DROP TABLE [dbo].[Agent];

-- Drop AgentType
DROP TABLE [dbo].[AgentType];

-- Drop Supplier
DROP TABLE [dbo].[Supplier];
*/