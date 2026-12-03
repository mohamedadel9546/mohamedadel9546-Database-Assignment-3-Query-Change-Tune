
## 5.3 => [like] And [Len] Ignore [tab-spaces]  the solution in (DataLen) Compare Bytes Of The Email Before And After Trimming

## 5.4 => The Default Collate Case-Insensetive. I Put Collate Case-Sensetive In The Query To Compare The Email Before And After Trimming. The Result Is The Same. So, I Think The Collate Case-Insensetive Is Not The Problem.

## 5.7 => THE LASTLOGIN COLUMN THE ALL VALUES IS NULL . I ORDERD  BY LASTLOGIN DESC BUT IN EVERY EXCECUTION THE ORDER NOT DETERMINISTIC.
      I PUT ID COLUMN IN THE ORDER BY CLAUSE TO MAKE THE ORDER DETERMINISTIC.


## 5.11 => The EGYPTION NUMBER START (+201[0125]) OR (01[0125]) I USED THIS IN LIKE CLAUSE TO FIND THE EGYPTION NUMBER.


## Task 6 — Reading the Plan

## THE GUESS
  =>  1- SELECT OPERTAOR TO SCAN THE DATA FROM PAGES
      2- INNER JOIN OPERTAOR TO JOIN THE TWO TABLES and excecute by three ways [] (Nested Loop Join, Merge Join, Hash Join),
           the optimization engine will choose the best way to excecute the query based on the statistics of the tables and the indexes.
        I expected Hash Match because Invoices is large (about 400k rows pass the filter),
        and I assumed Nested Loops would be too slow with that many rows.
      3- WHERE OPERTOR to filter the data based on the condition in the WHERE clause.
      4- TOP OPERTAOR to limit the number of rows returned by the query.
      5- SORT OPERTAOR to sort the data based on the ORDER BY clause.
      6- CASE OPERTAOR to evaluate the CASE expression in the SELECT clause.
## THE MESUREMENTS --> (screenshots/task6-statistics-io-time.png)
  =>  1-   I READ FROM physical reads 1 AND logical reads 477
      2-  Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0, read-ahead reads 372
      3-  Table 'Invoices'. Scan count 13, logical reads 11007, physical reads 0 ,read-ahead reads 0
      4-  Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0,read-ahead reads 0
      5- CPU time = 952 ms,  elapsed time = 182 ms.
   
## THE ACTUAL PLAN ---> (screenshots/task6-actual-plan.png)
       
Missing index suggested by SQL Server (impact 59%):
`CREATE NONCLUSTERED INDEX ... ON finance.Invoices (DueAtUtc) INCLUDE (InvoiceNumber, StudentId, TotalAmount, PaidAmount)`.
Not created, because the task only asks to read the plan.

### 4. Operators (right to left, the direction rows flow)

| # | Operator | What it does | Why SQL Server chose it | Est. rows | Actual rows |
|---|---|---|---|---|---|
| 1 | Clustered Index Scan (PK_Invoices), 73% | Reads every Invoices row and applies the predicate `PaidAmount < TotalAmount AND DueAtUtc < SYSUTCDATETIME()` | The predicate compares two columns and the only index is the clustered one, so there is nothing to seek on | 205,331 | 401,643 |
| 2 | Compute Scalar | Calculates `Remaining = TotalAmount - PaidAmount` | ORDER BY needs it before sorting | – | – |
| 3 | Sort (Top N Sort), 27%, with warning | Sorts by Remaining DESC and keeps only the top 15 rows per thread | TOP + ORDER BY with no index on Remaining. Top N keeps only 15 rows per thread instead of sorting 400k | 15 | 159 (about 12 threads × 15) |
| 4 | Nested Loops (Inner Join) | For each row from the outer input (the Sort), looks up the student in the inner input | Few outer rows (about 159) and a cheap PK seek on the inner side, so no need for Hash Match | 15 | 159 |
| 5 | Clustered Index Seek (PK_StudentProfiles) | Finds the student by `sp.Id = i.StudentId` | Seek Predicate on the primary key | 16 per execution | 159 in total (Number of Executions = 159) |
| 6 | Parallelism (Gather Streams) | Merges the rows of all threads into one stream | The scan ran in parallel because its estimated cost was above the parallelism threshold | 15 | 15 |
| 7 | Top | Takes the first 15 rows and stops | TOP (15) | 15 | 15 |
| 8 | Compute Scalar | Calculates `Urgency` (the CASE) | Computed after Top, so only on 15 rows instead of 400k | – | – |
| 9 | SELECT | Returns the result | – | – | – |

### 5. Operator properties explained (fill the values from F4)
- **Estimated vs Actual Number of Rows**: the optimizer's guess before running vs. what really happened. A big gap means bad statistics or an unknown value.
- **Number of Executions**: how many times the operator ran. The Seek ran 159 times, once per outer row.
- **Estimated Operator Cost / I/O Cost / CPU Cost**: the optimizer's internal cost units. The Scan is mostly I/O cost, and the Sort is mostly CPU cost and memory.
- **Predicate**: a filter applied on rows read (non-seekable). On the Scan: `PaidAmount < TotalAmount AND DueAtUtc < ...`.
- **Seek Predicate**: the condition used to jump to rows through the B-tree. On the Seek: `sp.Id = i.StudentId`.
- **Output List**: the columns the operator passes up. The Scan passes only the columns the query needs.
- **Ordered**: whether the operator reads in index order. [True/False + your value]
- **Defined Values** (Compute Scalar): the expressions it calculates (`Remaining`, the `Urgency` CASE).
- **Memory Grant** (Sort): memory SQL Server reserves for sorting. Granted = [38592] KB, Used = [37824] KB.
- **Sort warning tooltip**: "[paste the exact message from the tooltip]".

### 6. Where my guess was wrong
- [Join type: I expected HASHMATCH, SQL Server used Nested Loops because only about 159 rows reach the join.]
- [Parallelism: I did not expect it, but the scan is large enough to go parallel.]
- **Row estimate**: the Scan estimated 205,331 rows but actually returned 401,643 (about half the real number). `SYSUTCDATETIME()` is only known at run time, so the optimizer cannot use the histogram precisely for `DueAtUtc < SYSUTCDATETIME()`.
- Delete any bullet that does not match your own guess.

### 7. Conclusion
The query is slow mainly because of the Clustered Index Scan, which reads about 11,000 pages (73% of the cost) to return 15 rows. The join is cheap (477 reads). An index on `DueAtUtc` as suggested would let SQL Server skip most of the table.


-------

## Task 7
---> 7.1 
      =>  BEFORE IMPROVEMENT: 
           CPU time = 78 ms,  elapsed time = 137 ms , Table 'Users'. Scan count 1, logical reads 4623,. 
          BECAUSE USED THE BULTIN FUNCTION IN THE QUERY AND THE FUNCTION IS NOT SARGABLE. SOLUTION USED THE DURATION

          AFTER IMPROVEMENT: 
            Table 'Users'. Scan count 1, logical reads 77, CPU time = 16 ms,  elapsed time = 103 ms.

---> 7.2
     =>  =>  BEFORE IMPROVEMENT: 
               Table 'Payments'. Scan count 1, logical reads 1871,  CPU time = 94 ms,  elapsed time = 196 ms.
                 BECAUSE USED THE BULTIN FUNCTION IN THE QUERY AND THE FUNCTION IS NOT SARGABLE. SOLUTION USED THE DURATION

          AFTER IMPROVEMENT: 
             Table 'Payments'. Scan count 1, logical reads 68, CPU time = 0 ms,  elapsed time = 146 ms.

---> 7.3
     =>  =>  BEFORE IMPROVEMENT: 
             Table 'Users'. Scan count 1, logical reads 5684, CPU time = 78 ms,  elapsed time = 191 ms.
                 BECAUSE USED THE BULTIN FUNCTION IN THE QUERY AND THE FUNCTION IS NOT SARGABLE. SOLUTION USED THE DURATION

          AFTER IMPROVEMENT: 
          Table 'Users'. Scan count 1, logical reads 204,   CPU time = 0 ms,  elapsed time = 116 ms.


---> 7.4
     =>  =>  BEFORE IMPROVEMENT: 
                 Table 'AuditLogs'. Scan count 13, logical reads 130937,  CPU time = 2047 ms,  elapsed time = 255 ms.
                 BECAUSE USED THE BULTIN FUNCTION IN THE QUERY AND THE FUNCTION IS NOT SARGABLE. SOLUTION USED THE DURATION

          AFTER IMPROVEMENT: 
             Table 'AuditLogs'. Scan count 0, logical reads 4,  CPU time = 0 ms,  elapsed time = 0 ms.


---> 7.5
     =>  =>  BEFORE IMPROVEMENT: 
                Table 'Invoices'. Scan count 13, logical reads 3426,   CPU time = 108 ms,  elapsed time = 59 ms.
                 BECAUSE USED THE BULTIN FUNCTION IN THE QUERY AND THE FUNCTION IS NOT SARGABLE. SOLUTION USED THE DURATION

          AFTER IMPROVEMENT: 
            Table 'Invoices'. Scan count 1, logical reads 6,   CPU time = 0 ms,  elapsed time = 38 ms.

---> 7.6
     =>  =>  BEFORE IMPROVEMENT: 
                Table 'Users'. Scan count 1, logical reads 4623,  CPU time = 78 ms,  elapsed time = 118 ms.
                 BECAUSE USED THE BULTIN FUNCTION IN THE QUERY AND THE FUNCTION IS NOT SARGABLE. SOLUTION USED THE DURATION

          AFTER IMPROVEMENT: 
          Table 'Users'. Scan count 1, logical reads 3,CPU time = 0 ms,  elapsed time = 0 ms.


          
---> 7.7.1
      => BEFORE IMPROVEMENT: USED CAST IN THE QUERY AND THE FUNCTION IS NOT SARGABLE .
             Table 'Invoices'. Scan count 13, logical reads 3426,   CPU time = 106 ms,  elapsed time = 55 ms.

         AFTER IMPROVEMENT: Table 'Invoices'. Scan count 1, logical reads 6,   CPU time = 0 ms,  elapsed time = 36 ms.

---> 7.7.2
   => BEFORE IMPROVEMENT: USED THE ISNULL BUILT FUNCTION IN THE QUERY AND THE FUNCTION IS NOT SARGABLE 
       Table 'Invoices'. Scan count 13, logical reads 11007, physical reads 2, CPU time = 986 ms,  elapsed time = 1733 ms.

        AFTER IMPROVEMENT: Table 'Invoices'. Scan count 13, logical reads 11007,   CPU time = 608 ms,  elapsed time = 1824 ms.



## Task 8
  I craete the VARIBLE TABLE AND CREATE TABLE CONTAIN MILION ROW .
  INSERT INTO VARIBLE TABLE FROM TABLE SQL SERVER ESTIMATE 1 ROW TO VARIBLE TABLE LEAD TO THE SPILL TO DISK.
  BECAUSE THE COMING DATA HUGE COMPARE ESTIMATE MEMORY.
  SLOW BEACUSE READ AND WRITE FROM DISK NOT MEMORY 

   => BEFORE IMBROVE : Table '#B5EF59DD'. Scan count 13, logical reads 27028,  CPU time = 4077 ms,  elapsed time = 6982 ms.
   => AFTER IMOVER : USED THE LOCAL TABLE WITH INDEX ON COLUMN  RandomValue , NOT SPILL TO DISK ,THE WARNING GONE
      Scan count 1, logical reads 27832,   CPU time = 891 ms,  elapsed time = 7045 ms.
 
 

## TASK 9
  USED THE DISTINCT IN THE COLUMN NOT CONTIAN THE INDEX THEN SQL CHOOSE BETWEEN (HASH MATCH,DISTINCT SORT)

## TASK 10
  USE INT WITH THE SMALL DATA TO 4 BYTES AND INCREASING ORDERING WITH IDENTITY AND CAN USE INDEX WITH IT AND CONFILCT ON MULTIBLE SERVER.
  USE GUID WITH THE LARGE DATA TO 16 BYTES AND RANDOM ORDERING AND CANNOT USE INDEX WITH IT AND NO CONFILCT ON MULTIBLE SERVER. 
  RESULT => SQL SERVER CHOOSE THE (HASH MATCH) ,   CPU time = 1236 ms,  elapsed time = 2748 ms.
  BEST SOLUTION USE SQL THE STRAEM AGGREGATE WITH SORTED DATA.
  RESULT => SQL USED STRAEM AGGREGATE BECAUSE THE DATA IS SORTED, CPU time = 344 ms,  elapsed time = 2426 ms.


 ## TASK 12.1
 => I UPDATE THE PASSING COURSE AND INSERT THE OLD,NEW VALUES IN AUDIT TABLES THE SQL GIVE ERROR BECAUSE THE AUDIT TABLES HAVE TRIGGER PREVENT UPDATE AND DELETE ON THE TABLES.
    I CREAETE THE LOCAL TABLE AND INSERT THE OLD,NEW VALUES IN IT AND THEN INSERT INTO AUDIT TABLES FROM LOCAL TABLE.

 ## TASK 12.2
   I CRAETE THE TABLE  ANNUNCEMENT_ARCIVE AND INSETR THE DELETED VALUES , INSERT THE IDENTITY ON EVEN IF INSERT THE IDENTITY COLUMN 






