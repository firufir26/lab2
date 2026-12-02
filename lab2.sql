-- 1. Вывести трек-номера для всех отправлений, где сумма марок не совпадает с итоговой стоимостью отправки.
SELECT c.track_number, c.stamps_amount, mr.total_cost
FROM correspondence c
JOIN mail_reception mr ON c.track_number = mr.track_number
WHERE c.stamps_amount <> mr.total_cost;

-- 2. Вывести информацию о корреспонденции, отправленной за предыдущие 30 дней.
SELECT c.*, mr.dispatch_datetime
FROM correspondence c
JOIN mail_reception mr ON c.track_number = mr.track_number
WHERE mr.dispatch_datetime >= CURRENT_TIMESTAMP - INTERVAL '30 days';

-- 3. Создать таблицу, содержащую данные 1 запроса с указанием информации о приеме и отправке корреспонденции.
CREATE TABLE mismatched_stamps AS
SELECT c.track_number, c.stamps_amount, mr.post_office_code, mr.reception_datetime, mr.total_cost, mr.is_paid, mr.dispatch_datetime
FROM correspondence c
JOIN mail_reception mr ON c.track_number = mr.track_number
WHERE c.stamps_amount <> mr.total_cost;

-- 4. Добавить в созданную таблицу все посылки, которые находились на каком-либо отделении больше недели.
INSERT INTO mismatched_stamps
SELECT c.track_number, c.stamps_amount, mr.post_office_code, mr.reception_datetime, mr.total_cost, mr.is_paid, mr.dispatch_datetime
FROM correspondence c
JOIN mail_reception mr ON c.track_number = mr.track_number
WHERE mr.dispatch_datetime - mr.reception_datetime > INTERVAL '7 days';

-- 5. В созданной таблице убрать отметку об оплате для всех посылок, если для оплаты итоговой стоимости требуется сдача с купюр номиналом 50, 100 и 200 рублей.
UPDATE mismatched_stamps
SET is_paid = FALSE
WHERE total_cost % 50 <> 0;

-- 6. Удалить из созданной таблицы все трек-номера, в записи которых все цифры одинаковые.
DELETE FROM mismatched_stamps
WHERE track_number ~ '^(.)\1+$';

-- 7. Посчитать количество почтовых отделений, на которых была произведена оплата для каждого трек-номера отправленной корреспонденции.
SELECT track_number, COUNT(DISTINCT post_office_code) AS paid_offices_count
FROM mail_reception
WHERE is_paid = TRUE
GROUP BY track_number;
