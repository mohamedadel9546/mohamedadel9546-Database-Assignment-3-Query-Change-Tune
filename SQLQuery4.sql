-- Task 1

--Answer 1.1

select

[Id] as InvoiceId,

[InvoiceNumber],
i.DueAtUtc,
(select [StudentNumber] from [identity].[StudentProfiles] as sp
where i.Id= sp.Id ) AS StudentNumber,

[TotalAmount],

[PaidAmount],

([TotalAmount] - [PaidAmount] ) as RemainingAmount,
DATEDIFF(day,DueAtUtc,SYSUTCDATETIME()) as DayLate

into #FinanceMeetingInvoices1

from [finance].[Invoices] as i

where DueAtUtc < SYSUTCDATETIME() and [PaidAmount] < [TotalAmount]


SELECT * FROM  #FinanceMeetingInvoices1

-- answer 1.2
ALTER TABLE #FinanceMeetingInvoices1
ADD InvoicePriority varchar(10)

update #FinanceMeetingInvoices1
set  InvoicePriority=
case
when DueAtUtc < DATEADD(MONTH, -2 ,SYSUTCDATETIME()) or RemainingAmount > 10000
then 'Urgant'
when DueAtUtc < DATEADD(MONTH, -1 ,SYSUTCDATETIME()) 
then 'Midum'
else 'Low'
end

-- answer 1.3


SELECT * FROM  #FinanceMeetingInvoices1
order by 
case 
when Invoicepriority='Urgant' then 1
when Invoicepriority='Midum' then 2
else 3
end ,RemainingAmount desc 


-- Task 2
-- Answer 2.1

insert into [academic].[Departments]([Code],[Name])
values('DSAI','Data Science & Artificial Intelligence')

-- Answer 2.2

insert into [academic].[Courses]([DepartmentId],[Code],[Title],[CreditHours],[PassingScore])
values(1056,'DSAI-101','Introduction to Data Analysis',3,60)
 
-- Answer 2.3

insert into [delivery].[AcademicTerms]([AcademicYear],[TermCode],[Name],[StartDate],[EndDate],
[RegistrationStartDate],[RegistrationEndDate])
values(2027,'Summer','Summer 2027','2027-01-15','2027-08-31','2027-05-01','2027-06-10')

-- Answer 2.4
insert into [communication].[Announcements]([Title],[Body],[PublishedAtUtc],[CreatedByUserId],[Status])
values('Welcome To DSAI-101','Summer 2027 registration Open','2027-05-01',1,2)

-- Answer 2.5

insert into [identity].[Roles]([Code],[Name],[Description])
values('TEACHING_ASSISTANT','Teaching Assistant','Assists instructors with course activities, student support, grading, and academic tasks')


--Task 3

--Answer 3.1
create sequence finance.InvoiceNumberSeq
as int 
start with 1
INCREMENT  by 1
no cycle

alter table [finance].[Invoices]
add constraint DF_InvoiceNumber default 'LAB-INV-' + cast(year(sysutcdatetime()) as nvarchar(4))
+ '-' + right('000000' + cast(next value for [finance].[InvoiceNumberSeq] as nvarchar(10)) ,6) for [InvoiceNumber]

--Answer 3.2
insert into [finance].[Invoices]([StudentId],[TermId],[CurrencyCode],[IssuedAtUtc],[DueAtUtc],[TotalAmount],[PaidAmount],
[Status])
values(1,5,'EGP',SYSUTCDATETIME(),dateadd(day,30,SYSUTCDATETIME()),4500,0,1);


--Answer 3.3
BEGIN TRANSACTION;
    SELECT NEXT VALUE FOR finance.InvoiceNumberSeq AS TakenInsideTransaction;
ROLLBACK TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceNumberSeq AS NextNumberAfterRollback;


--Task 4
declare @TermID int=(select id from [delivery].[AcademicTerms]
where name='Summer 2027')

insert into [delivery].[Sections]
(CourseId,TermId,[SectionCode],Capacity,Location,CreatedAtUtc,DeliveryMode,Status)
select
CourseId,
@TermID,
SectionCode,
Capacity,
Location,
SYSUTCDATETIME(),
DeliveryMode,
Status
from [delivery].[Sections]
where [TermId]=
(select top(1) id from [delivery].[AcademicTerms]
order by StartDate desc)

select top(10) with ties * from [delivery].[Sections]
order by TermId desc

-- Task 5

-- Answer 5.1
select [Code],[Title],[CreditHours]
from [academic].[Courses]
order by [CreditHours] desc ,[Title] asc

-- Answer 5.2

select top(5) * from [identity].[StudentProfiles]
order by newid() 


-- Answer 5.3

SELECT Id, Email, LEN(Email) AS LenBefore
FROM [identity].[Users]
WHERE Email <> LTRIM(RTRIM(Email))
   OR DATALENGTH(Email) <> DATALENGTH(LTRIM(RTRIM(Email)));


-- Answer 5.4
SELECT Id, Email
FROM [identity].[Users]
WHERE Email <> LOWER(Email) COLLATE Latin1_General_BIN;
--Prof That
SELECT Email
FROM (VALUES (N'Ahmed@Test.com'), (N'ali@test.com'), (N'SARA@TEST.COM')) AS t(Email)
WHERE Email <> LOWER(Email) COLLATE Latin1_General_BIN;


-- Answer 5.5

select id,email
from [identity].[Users]
where Email like '@%'
OR Email NOT LIKE '%@%'
OR SUBSTRING(Email,CHARINDEX('@',EMAIL)+1,320) NOT LIKE '%.%'


-- Answer 5.6

SELECT DISTINCT SUBSTRING(Email,CHARINDEX('@',EMAIL)+1,320) AS Email
FROM [identity].[Users]
ORDER BY Email ASC

-- Answer 5.7

SELECT * FROM  [identity].[Users]
ORDER BY
CASE
WHEN  LastLoginAtUtc IS NOT NULL THEN 1
ELSE 2
END  ,LastLoginAtUtc DESC,ID
 

 -- Answer 5.8

 SELECT * FROM  [finance].[Payments]
 WHERE PaidAtUtc >= '2026-10-01' AND PaidAtUtc < '2026-11-01' 

 
 -- Answer 5.9

select 
id,
InvoiceId,
Amount,
PaidAtUtc at time zone 'UTC' at time zone 'Egypt Standard Time' As PaidAtCairo 
from [finance].[Payments]
where datepart(HOUR,PaidAtUtc at time zone 'UTC' at time zone 'Egypt Standard Time') < 5

 -- Answer 5.10
 SELECT *
FROM [attendance].[AttendanceSessions]
WHERE DATEDIFF(DAY, '1900-01-01', startsatutc) % 7 = 4;


 -- Answer 5.11
 select id,PhoneNumber
from [identity].[Users]
where PhoneNumber like '+201[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
or PhoneNumber like '01[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'

-- Answer 5.12

SELECT
ID ,
PhoneNumber,
LEFT(PhoneNumber,3)+
REPLICATE('*',LEN(PhoneNumber)-5)+
RIGHT(PhoneNumber,2) AS MASKEDNUMBER
FROM [identity].[Users]


-- Answer 5.13

SELECT  
InvoiceNumber,
TRY_CAST(RIGHT(InvoiceNumber, CHARINDEX('-', REVERSE(InvoiceNumber)+'-') - 1 ) AS INT) AS RUNNINGNUMBER 
FROM [finance].[Invoices]
ORDER BY 
CASE
WHEN TRY_CAST(RIGHT(InvoiceNumber, CHARINDEX('-', REVERSE(InvoiceNumber)+'-') - 1 ) AS INT) IS  NULL THEN 1
ELSE 0
END ,RUNNINGNUMBER ASC

-- Answer 5.14

SELECT EstimatedMinutes ,
CASE 
WHEN EstimatedMinutes=0 OR  EstimatedMinutes IS NULL THEN 'NO SET'
WHEN  EstimatedMinutes>0 THEN CAST(EstimatedMinutes/60 AS VARCHAR(10))+ ' H ' + CAST(EstimatedMinutes% 60 AS VARCHAR(10)) +' M '
END AS Estimated
FROM [content].[Lessons]

-- Answer 5.15

SELECT *
FROM  [communication].[Announcements]
WHERE Body LIKE '%[0-9]%[%]%'

-- Answer 5.16

SELECT TOP(5) WITH TIES StudentId,InvoiceNumber,TotalAmount FROM [finance].[Invoices]
ORDER BY [TotalAmount] DESC

-- Answer 5.17
SELECT TOP(10) PERCENT *FROM [finance].[Payments]
ORDER BY [Amount] DESC


-- Answer 5.18
 SELECT * FROM [delivery].[Sections]
 WHERE Location NOT LIKE '%HALL A%' OR Location IS NULL

 -- Answer 5.19

 SELECT InvoiceNumber,PaidAmount, TotalAmount,
TotalAmount-PaidAmount AS REMAININGAMOUNT ,
 CASE
 WHEN PaidAmount=0 THEN 'NOT PAID'
 WHEN PaidAmount<TotalAmount THEN 'PARTIALLY PAID'
 END AS PAYMENTSTATUS,
 CASE
 WHEN DueAtUtc<SYSUTCDATETIME() THEN 'Overdue'
 ELSE 'NOT Overdue'
 END AS OverdueStatus,
 CAST(ROUND((PaidAmount * 100.0)/ NULLIF(TotalAmount,0),1) AS decimal(5,1)) AS PercentPaid
 FROM [finance].[Invoices]
 WHERE PaidAmount<TotalAmount
 ORDER BY REMAININGAMOUNT DESC


  -- Answer 5.20
  DECLARE @PAGESIZE INT =20
  DECLARE @PAGENUMBER INT =3

  SELECT
  CONCAT(FirstName,' ',LastName) ,
  PhoneNumber
  FROM [identity].[Users] 
  ORDER BY ID 
  OFFSET ( (@PAGENUMBER-1)* @PAGESIZE) ROWS
  FETCH NEXT  @PAGESIZE ROWS ONLY

 -- Answer 5.21
 DECLARE @LASTID BIGINT=1000

 SELECT TOP(50) *
 FROM [operations].[AuditLogs]
 WHERE Id>@LASTID

  -- Answer 5.22
  SELECT TOP(10) * FROM [finance].[Payments]
  ORDER BY [CreatedAtUtc] DESC,ID


  -- Answer 5.23
  SELECT DISTINCT TOP(10)
  TRIM(UPPER(Title)) AS TITLE,
  LEN(TRIM(Title)) AS LENTITLE ,
  CASE
  WHEN EstimatedMinutes IS NULL THEN 'Not set'
  WHEN EstimatedMinutes<=15 THEN 'quick'
  WHEN EstimatedMinutes>15 AND EstimatedMinutes<=45 THEN 'standard'
  ELSE 'LONG'
  END AS MINUTESSTATUS
  FROM [content].[Lessons]
  WHERE IsPublished=1 AND  LEN(TRIM(Title))>40
  ORDER BY LENTITLE DESC


    -- Answer 5.24


    select
    TOP(12)
    format(DueAtUtc,'yyyy-MM')as DueMonth,
    CurrencyCode,
    case
    when PaidAmount=0 then 'NOT PAID'
    ELSE 'PARTIALLY PAID'
    end as PaymentState,
    COUNT(*) AS INVOICECOUNT,
    SUM(TotalAmount-PaidAmount)AS TOTALREMAINING
    from [finance].[Invoices]
    where [DueAtUtc]<SYSUTCDATETIME() and PaidAmount<TotalAmount 
    GROUP BY  format(DueAtUtc,'yyyy-MM'),
               CurrencyCode, 
                CASE
                when PaidAmount=0 then 'NOT PAID'
                ELSE 'PARTIALLY PAID'
                END
    ORDER BY DueMonth DESC, CurrencyCode, PaymentState;

SET STATISTICS IO,TIME ON 

    SELECT TOP (15)
i.InvoiceNumber,
sp.StudentNumber,
i.TotalAmount - i.PaidAmount AS Remaining,
CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END
AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].[StudentProfiles]AS sp ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY Remaining DESC
SET STATISTICS IO,TIME OFF



CREATE INDEX IX_Users_Email ON [identity].[Users] (Email) INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName ON  [identity].[Users] (LastName) INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].[Users] (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number ON finance.Invoices (InvoiceNumber);

-- 7.1
--BEFORE
SET STATISTICS IO,TIME ON 
SELECT Id, Email
FROM  [identity].[Users] 
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3;
SET STATISTICS IO,TIME OFF
--AFTER
SET STATISTICS IO,TIME ON 
SELECT Id, Email
FROM  [identity].[Users] 
WHERE (CreatedAtUtc >= '2026-03-01' AND  CreatedAtUtc < '2026-04-01')
SET STATISTICS IO,TIME OFF


-- 7.2
--BEFORE
SET STATISTICS IO,TIME ON 
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc,
      SYSUTCDATETIME()) <= 30;
SET STATISTICS IO,TIME OFF
--AFTER
SET STATISTICS IO,TIME ON 
 SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY,-30,SYSUTCDATETIME())
SET STATISTICS IO,TIME OFF


-- 7.3
--BEFORE
SET STATISTICS IO,TIME ON 
SELECT Id, FirstName, LastName
FROM  [identity].[Users] 
WHERE LEFT(LastName, 3) = N'Abd';
SET STATISTICS IO,TIME OFF
--AFTER
SET STATISTICS IO,TIME ON 
SELECT Id, FirstName, LastName
FROM  [identity].[Users] 
WHERE LastName LIKE N'Abd%'
SET STATISTICS IO,TIME OFF

-- 7.4
--BEFORE
SET STATISTICS IO,TIME ON 
SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;
SET STATISTICS IO,TIME OFF

--AFTER
SET STATISTICS IO,TIME ON 
SELECT *
FROM operations.AuditLogs
WHERE Id = 5000;
SET STATISTICS IO,TIME OFF


-- 7.5
--BEFORE
SET STATISTICS IO,TIME ON

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
= N'LAB-INV-2026-000001';

SET STATISTICS IO,TIME OFF
--AFTER

SET STATISTICS IO,TIME ON

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
= 'LAB-INV-2026-000001';

SET STATISTICS IO,TIME OFF

-- 7.6
--BEFORE
SET STATISTICS IO,TIME ON

DECLARE @Email NVARCHAR(320) = N'...';
SELECT Id, FirstName, LastName
FROM [identity].[Users]
WHERE UPPER(Email) = UPPER(@Email);

SET STATISTICS IO,TIME OFF
--AFTER
SET STATISTICS IO,TIME ON

SELECT Id, FirstName, LastName
FROM [identity].[Users]
WHERE (Email) = (@Email);

SET STATISTICS IO,TIME OFF


-- 7.7.1
--BEFORE
SET STATISTICS IO,TIME ON

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE CAST(InvoiceNumber AS nvarchar(30)) 
= N'LAB-INV-2026-000001';

SET STATISTICS IO,TIME OFF

--AFTER
SET STATISTICS IO,TIME ON

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
= 'LAB-INV-2026-000001';

SET STATISTICS IO,TIME OFF

--7.7.2
--BEFORE
SET STATISTICS IO,TIME ON

SELECT Id, InvoiceNumber FROM finance.Invoices
WHERE ISNULL(PaidAmount, 0) = 0;

SET STATISTICS IO,TIME OFF

--AFTER
SET STATISTICS IO,TIME ON

SELECT Id, InvoiceNumber FROM finance.Invoices
WHERE PaidAmount = 0 OR PaidAmount IS NULL;

SET STATISTICS IO,TIME OFF


--TASK 8
SET STATISTICS IO,TIME ON
CREATE TABLE dbo.BigSortTest (
    Id INT IDENTITY PRIMARY KEY,
    RandomValue INT,
    Padding CHAR(200) DEFAULT 'x'
);

INSERT INTO dbo.BigSortTest(RandomValue)
SELECT TOP(1000000) 
ABS(CHECKSUM(NEWID())) % 1000000
FROM sys.all_objects a CROSS JOIN sys.all_objects b;

DECLARE @T TABLE(Id INT, RandomValue INT, Padding CHAR(200))

INSERT INTO @T
SELECT  Id,RandomValue,Padding FROM dbo.BigSortTest


SELECT * FROM @t ORDER BY RandomValue;  

SET STATISTICS IO,TIME Off
-- AFTER

SET STATISTICS IO,TIME On
select *
into #Ttable
from dbo.BigSortTest

CREATE CLUSTERED INDEX IX_Ttable_RandomValue
ON #Ttable(RandomValue);

select * from #Ttable ORDER BY RandomValue

SET STATISTICS IO,TIME Off


--TASK 9

--NOT SORTED
SET STATISTICS IO,TIME On
SELECT DISTINCT RandomValue FROM dbo.BigSortTest
SET STATISTICS IO,TIME Off
--SORTED
SET STATISTICS IO,TIME On
SELECT DISTINCT RandomValue FROM #Ttable
SET STATISTICS IO,TIME Off

--TASK 11.1
UPDATE  [academic].[Courses]
SET PassingScore=65
WHERE Code LIKE 'DSAI%'

--TASK 11.2

UPDATE [delivery].[Enrollments]
SET FinalGrade=
CASE
    WHEN FinalScore >= 90 THEN 'A'
        WHEN FinalScore >= 80 THEN 'B'
        WHEN FinalScore >= 70 THEN 'C'
        WHEN FinalScore >= 60 THEN 'D'
        ELSE 'F'
END
WHERE CompletedAtUtc IS NOT NULL AND FinalScore IS NOT NULL 


--TASK 11.3
DELETE FROM [identity].[Roles]
WHERE CODE ='TEACHING_ASSISTANT' 

--TASK 11.4

SELECT TOP(3) *
INTO #PaymentStaging
FROM  [finance].[Payments]

TRUNCATE TABLE #PaymentStaging

--TASK 11.5
DROP TABLE #PaymentStaging
DROP TABLE [dbo].[#Ttable]


-- TASK 12.1

DECLARE @AuditData TABLE
(
    ActorUserId INT,
    ActionCode VARCHAR(20),
    EntitySchema VARCHAR(50),
    EntityName VARCHAR(50),
    EntityKey NVARCHAR(100),
    OldValuesJson NVARCHAR(MAX),
    NewValuesJson NVARCHAR(MAX),
    ClientIpAddress VARCHAR(48)
);

UPDATE [academic].[Courses]
SET PassingScore=65
OUTPUT

1,
'UPDATED',
'academic',
'Courses',
inserted.Id,
JSON_OBJECT('PASSING_SCORE':deleted.PassingScore),
JSON_OBJECT('PASSING_SCORE':inserted.PassingScore),
CONVERT(VARCHAR(48), CONNECTIONPROPERTY('client_net_address'))

INTO @AuditData
WHERE Code LIKE 'DSAI%'

INSERT INTO [operations].[AuditLogs] (ActorUserId,
    ActionCode,
    EntitySchema,
    EntityName,
    EntityKey,
    OldValuesJson,
    NewValuesJson,
    ClientIpAddress)
SELECT ActorUserId,
    ActionCode,
    EntitySchema,
    EntityName,
    EntityKey,
    OldValuesJson,
    NewValuesJson,
    ClientIpAddress
    FROM @AuditData

-- TASK 12.2

SELECT TOP (0) *
INTO [communication].[AnnouncementsArchive]
FROM [communication].[Announcements];

SET IDENTITY_INSERT [communication].[AnnouncementsArchive] ON

DELETE FROM [communication].[Announcements]
OUTPUT
 deleted.Id,
    deleted.SectionId,
    deleted.Title,
    deleted.Body,
    deleted.PublishedAtUtc,
    deleted.ExpiresAtUtc,
    deleted.CreatedByUserId,
    deleted.CreatedAtUtc,
    deleted.UpdatedAtUtc,
    deleted.Status

INTO [communication].[AnnouncementsArchive]
(
    Id,
    SectionId,
    Title,
    Body,
    PublishedAtUtc,
    ExpiresAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    UpdatedAtUtc,
    Status
    )
WHERE ExpiresAtUtc < DATEADD(MONTH,-6,SYSUTCDATETIME())

SET IDENTITY_INSERT [communication].[AnnouncementsArchive] OFF

-- TASK 13


CREATE SCHEMA WEBSITE

SELECT 
TOP(0)
*
INTO WEBSITE.CourseCatalog
FROM [academic].[Courses]

ALTER TABLE [WEBSITE].[CourseCatalog]
ADD IsVisible BIT DEFAULT 1

ALTER TABLE [website].[CourseCatalog]
ADD CONSTRAINT PK_CourseCatalog
PRIMARY KEY (Id);

SET IDENTITY_INSERT  [WEBSITE].[CourseCatalog] ON 

MERGE [website].[CourseCatalog] AS T
USING [academic].[Courses] AS S
    ON T.Id = S.Id

WHEN MATCHED
AND (
       (S.IsActive = 1 AND
           (T.Code <> S.Code
         OR T.Title <> S.Title
         OR T.CreditHours <> S.CreditHours
         OR T.IsVisible = 0))
    OR (S.IsActive = 0 AND T.IsVisible = 1)
)
THEN
    UPDATE SET
        T.Code = CASE WHEN S.IsActive = 1 THEN S.Code ELSE T.Code END,
        T.Title = CASE WHEN S.IsActive = 1 THEN S.Title ELSE T.Title END,
        T.CreditHours = CASE WHEN S.IsActive = 1 THEN S.CreditHours ELSE T.CreditHours END,
        T.IsVisible = S.IsActive

WHEN NOT MATCHED BY TARGET
AND S.IsActive = 1
THEN
    INSERT
    (
        Id,
        DepartmentId,
        Code,
        Title,
        Description,
        CreditHours,
        PassingScore,
        IsActive,
        CreatedAtUtc,
        Price,
        IsVisible
    )
    VALUES
    (
        S.Id,
        S.DepartmentId,
        S.Code,
        S.Title,
        S.Description,
        S.CreditHours,
        S.PassingScore,
        S.IsActive,
        S.CreatedAtUtc,
        S.Price,
        1
    )
OUTPUT
    $action AS ActionType,
    inserted.Id,
    deleted.Code AS OldCode,
    inserted.Code AS NewCode;
    SET IDENTITY_INSERT[WEBSITE].[CourseCatalog]OFF