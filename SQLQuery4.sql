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


