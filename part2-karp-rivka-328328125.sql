--1
--תהליך החשיבה היה כזה
--אני צריכה לבדוק האם בתוך אותו חלון זמן (דינאמי) היה משתמש טורדני 
--ואיך נגיע למידע שהרי אני רוצה לבדוק כל פעם על 2 בקשות
--באותו זמן אני צריכה לבדוק את הבקשה הנוכחית ובקשה נוספת
--self join לצורך כך הייתי צריכה לעשות
--כאשר אני עושה את החיבור אני דואגת לחבר לפי המשתמש
--וכן שהזמן של הבקשה השניה(כלומר מהצרוף השניה ) יהיה גדול יותר
--וכן זה אכן בטווח של אותם חמש דקות
--?מספיק לי לבדוק רק את החמש דקות שאחרי ולמה
--כי אם על כל בקשה אני בודקת לאחריה זה מכסה את כל המקרים
--וכמובן בתנאי שזה 10 בקשות באותו חלון זמן ואם כך המשתמש אכן טרדן

SELECT r1.UserID,COUNT(r2.RequestID) AS RequestsInWindow
FROM Requests r1 
JOIN Requests r2 ON r1.UserID = r2.UserID 
                AND r2.RequestTime > r1.RequestTime 
                AND r2.RequestTime <= DATEADD(minute, 5, r1.RequestTime)
GROUP BY r1.UserID, r1.RequestID, r1.RequestTime 
HAVING COUNT(r2.RequestID) >= 10
ORDER BY RequestsInWindow DESC

--2
--פתרתי באמצעות CTE רקורסיבי
--לבניית כל רצפי הבקשות האפשריים, תוך חיבור בקשה לבאה אחריה
--רק אם זמן תחילתה מאוחר מזמן סיום קודמתה. בכל שלב נסכם את ה-Priority המצטבר
--ובסיום נשלוף באמצעות TOP 1 ו-ORDER BY את הנתיב שהניב את הסכום המקסימלי.

;with cteRec as(
    select RequestID, ResponseTime, Priority, Priority as sumAll,
           CAST(RequestID AS VARCHAR(MAX)) AS RequestPath
    from [dbo].[Requests]
    where ResponseTime <= ExpirationTime

    union all

    select r.RequestID, r.ResponseTime, r.Priority,
           rec.sumAll + r.Priority,
           rec.RequestPath + ' -> ' + CAST(r.RequestID AS VARCHAR(MAX))
    from [dbo].[Requests] r
    join cteRec rec ON r.RequestTime >= rec.ResponseTime
    where r.ResponseTime <= r.ExpirationTime
    AND rec.RequestPath NOT LIKE '%' + CAST(r.RequestID AS VARCHAR(MAX)) + '%'
)
SELECT TOP 1 RequestPath, sumAll AS MaxPrioritySum
FROM cteRec
ORDER BY sumAll DESC;

--3
--תהליך החשיבה הוא 
--בתחילה צריך ליצור טבלה המכילה את כלל פרקי הזמן האפשרים
--ואיך? נצרף את הטבלה אל עצמה ובכך כל פעם נבדוק 
--האם הצירןף הנוכחי אפשרי כלומר הזמןשל הבקשה הנוכחית קטן מזמן התגובה של הבעיה האחרת 
--לאחר שיש לנו אותם עכשיו צריך לבדוק עבור כל פרקי הזמן 
--נמצא את פרק הזמן שבו ממצוע ההמתה הוא מקסימאלי
--ואז נמיין את הממוצעים ונשלוף את המקסימאלי
--במידה וקיים יותר מערך אחד פשוט תביא את כל הערכים המקסימאליים
;with periodsTimes as(
    select t1.RequestTime, t2.ResponseTime
    from Requests t1
    join Requests t2
        on t1.RequestTime < t2.ResponseTime
)

select top 1 with ties avg(datediff(second,r.RequestTime,r.ResponseTime)/60) as _avg_, p.RequestTime, p.ResponseTime
from periodsTimes p join Requests r on r.requesttime >= p.requesttime
										and r.responsetime <= p.responsetime
group by  p.RequestTime, p.ResponseTime
order by 1 desc






