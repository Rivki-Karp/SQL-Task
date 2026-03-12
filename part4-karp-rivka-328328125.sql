CREATE OR ALTER FUNCTION dbo.MyReverse (@String NVARCHAR(MAX))
RETURNS NVARCHAR(MAX)
AS 
BEGIN
    DECLARE @i INT = 1;
    DECLARE @res NVARCHAR(MAX) = '';
    DECLARE @len INT = LEN(@String);

    WHILE @i <= @len
    BEGIN
        SET @res = SUBSTRING(@String, @i, 1) + @res;
        SET @i += 1;
    END

    RETURN @res;
END

go
SELECT 
    'SQL Server' AS Original,
    dbo.MyReverse('SQL Server') AS Reversed;
