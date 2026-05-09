-- Cấu trcus bảng
CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);


-- Trigger sẽ chặn trước khi dữ liệu đưa vào 

-- Mô tả trường hợp
-- new.price > old.price  => log: tăng giá 
-- new.price < old.price => log: giảm giá
-- new.price = old.price => không ghi log 
-- new.price <= 0 => báo lỗi

-- Viết tạo trigger
DELIMITER //

CREATE TRIGGER before_Medicines_update
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

		if new.price > old.price then
			insert into Price_Changes_Log (
				medicine_id,
				old_price,
				new_price,
				change_type,
				difference_amount
            )
            values (
				old.medicine_id,
                old.price,
                new.price,
                'Tang gia san pham',
                new.new_price - old.old_price
            );
		elseif new.price < old.price then
			insert into Price_Changes_Log (
				medicine_id,
				old_price,
				new_price,
				change_type,
				difference_amount
            )
            values (
				old.medicine_id,
                old.price,
                new.price,
                'Giam gia san pham',
                 old.old_price - new.new_price
            );
            
            if new.price <= 0 then
			signal sqlstate '45000' set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
		end if;
END IF;
END //

DELIMITER ;

-- tang gia
UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;

-- giam gia
UPDATE Medicines
SET price = 10000
WHERE medicine_id = 1;

-- gia giu nguyen
UPDATE Medicines
SET stock = 300
WHERE medicine_id = 1;

-- check < 0
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;



