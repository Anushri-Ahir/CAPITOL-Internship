

DROP TABLE IF EXISTS tar;
DROP TABLE IF EXISTS sour;
GO


CREATE TABLE tar (
    ID INT PRIMARY KEY,
    Name VARCHAR(50)
);

INSERT INTO tar VALUES
(1, 'A'),
(2, 'B'),
(3, 'C');


CREATE TABLE sour (
    ID INT PRIMARY KEY,
    Name VARCHAR(50)
);

INSERT INTO sour VALUES
(2, 'B_Updated'), 
(4, 'D');          



MERGE tar AS T
USING sour AS S
    ON T.ID = S.ID

WHEN MATCHED THEN
    UPDATE SET T.Name = S.Name       

WHEN NOT MATCHED BY TARGET THEN
    INSERT (ID, Name)
    VALUES (S.ID, S.Name)           

WHEN NOT MATCHED BY SOURCE THEN
    DELETE;                         

SELECT * FROM tar;
GO
