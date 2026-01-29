

DROP TABLE IF EXISTS #Students;
DROP TABLE IF EXISTS #Scores;
GO


CREATE TABLE #Students (
    StudentID INT,
    Name VARCHAR(20)
);

CREATE TABLE #Scores (
    StudentID INT,
    Score INT
);
GO


INSERT INTO #Students (StudentID, Name) VALUES
(1, 'Ava'),
(2, 'Ben'),
(3, 'Cara');  

INSERT INTO #Scores (StudentID, Score) VALUES
(1, 80),
(1, 90),
(2, 75),
(2, 85);
GO


SELECT 'Students' AS WhichTable, * FROM #Students;
SELECT 'Scores'   AS WhichTable, * FROM #Scores;
GO

 --  CROSS APPLY 
 
SELECT 
    S.StudentID,
    S.Name,
    X.TopScore
FROM #Students AS S
CROSS APPLY (
    SELECT TOP (1) Score AS TopScore
    FROM #Scores
    WHERE StudentID = S.StudentID
    ORDER BY Score DESC
) AS X
ORDER BY S.StudentID;
GO


--   OUTER APPLY 

SELECT 
    S.StudentID,
    S.Name,
    X.TopScore
FROM #Students AS S
OUTER APPLY (
    SELECT TOP (1) Score AS TopScore
    FROM #Scores
    WHERE StudentID = S.StudentID
    ORDER BY Score DESC
) AS X
ORDER BY S.StudentID;
GO


