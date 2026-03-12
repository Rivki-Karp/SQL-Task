-- יצירת המבנה
CREATE TABLE MyNumbers (
    val INT
);

-- הזנת הערכים בדיוק לפי התמונה
INSERT INTO MyNumbers (val) VALUES 
(20), 
(5), 
(-10), 
(6), 
(-16), 
(30), 
(103), 
(12), 
(-86), 
(0);


--1
DECLARE @TargetSum INT = 32

SELECT 
    a.val AS num1, 
    b.val AS num2, 
    c.val AS num3
FROM MyNumbers a
JOIN MyNumbers b ON a.val <> b.val
JOIN MyNumbers c ON c.val <> a.val AND c.val <> b.val
WHERE (a.val + b.val + c.val) = @TargetSum

--2

DECLARE @TargetSum2 INT = 32; 
SELECT 
    a.val AS num1, 
    b.val AS num2, 
    c.val AS num3
FROM MyNumbers a
JOIN MyNumbers b ON a.val < b.val
JOIN MyNumbers c ON b.val < c.val
WHERE (a.val + b.val + c.val) = @TargetSum2

--3 
DECLARE @TargetSum3 INT = 32

;with cte as(
SELECT 
    a.val AS num1, 
    b.val AS num2, 
    c.val AS num3
FROM MyNumbers a
JOIN MyNumbers b ON a.val < b.val
JOIN MyNumbers c ON b.val < c.val
WHERE (a.val + b.val + c.val) = @TargetSum3)

SELECT TOP 1 WITH TIES
    num1, 
    num2, 
    num3, 
    (num1 * num2 * num3) AS Product
FROM cte
ORDER BY Product DESC