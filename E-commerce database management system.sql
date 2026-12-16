CREATE DATABASE IF NOT EXISTS ecommerce_marketplace;
USE ecommerce_marketplace;
CREATE TABLE CUSTOMER(CustomerID INT AUTO_INCREMENT PRIMARY KEY,Name VARCHAR(100) NOT NULL,Email VARCHAR(150) NOT NULL UNIQUE,Phone VARCHAR(20) UNIQUE,RegistrationDate DATE NOT NULL,AccountStatus VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',CHECK(AccountStatus IN ('ACTIVE','SUSPENDED','CLOSED')));
CREATE TABLE CUSTOMER_ADDRESS(AddressID INT AUTO_INCREMENT PRIMARY KEY,CustomerID INT NOT NULL,HouseOrFlat VARCHAR(50) NOT NULL,Street VARCHAR(100) NOT NULL,Locality VARCHAR(100),City VARCHAR(100) NOT NULL,State VARCHAR(100) NOT NULL,PostalCode VARCHAR(20) NOT NULL,AddressLabel VARCHAR(30) NOT NULL DEFAULT 'HOME',IsDefault BOOLEAN NOT NULL DEFAULT FALSE,FOREIGN KEY(CustomerID) REFERENCES CUSTOMER(CustomerID) ON DELETE CASCADE);
CREATE TABLE SELLER(SellerID INT AUTO_INCREMENT PRIMARY KEY,SellerName VARCHAR(100) NOT NULL,Phone VARCHAR(20),Email VARCHAR(150) NOT NULL UNIQUE,BusinessName VARCHAR(150) NOT NULL,RegistrationDate DATE NOT NULL,Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',CHECK(Status IN ('ACTIVE','SUSPENDED','CLOSED')));
CREATE TABLE PRODUCT_CATEGORY(CategoryID INT AUTO_INCREMENT PRIMARY KEY,CategoryName VARCHAR(100) NOT NULL UNIQUE,Description TEXT,DisplayOrder INT NOT NULL DEFAULT 0,Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',CHECK(Status IN ('ACTIVE','INACTIVE')));
CREATE TABLE PRODUCT(ProductID INT AUTO_INCREMENT PRIMARY KEY,SellerID INT NOT NULL,CategoryID INT NOT NULL,ProductName VARCHAR(200) NOT NULL,Description TEXT,Price DECIMAL(10,2) NOT NULL,Brand VARCHAR(100),StockQuantity INT NOT NULL DEFAULT 0,AvailabilityStatus VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',CHECK(Price>=0),CHECK(StockQuantity>=0),CHECK(AvailabilityStatus IN ('AVAILABLE','OUT_OF_STOCK','INACTIVE')),FOREIGN KEY(SellerID) REFERENCES SELLER(SellerID),FOREIGN KEY(CategoryID) REFERENCES PRODUCT_CATEGORY(CategoryID));
CREATE TABLE CART(CartID INT AUTO_INCREMENT PRIMARY KEY,CustomerID INT NOT NULL UNIQUE,CreatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,UpdatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,CartStatus VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',CHECK(CartStatus IN ('ACTIVE','CHECKED_OUT','ABANDONED')),FOREIGN KEY(CustomerID) REFERENCES CUSTOMER(CustomerID) ON DELETE CASCADE);
CREATE TABLE COUPON(CouponID INT AUTO_INCREMENT PRIMARY KEY,Code VARCHAR(50) NOT NULL UNIQUE,DiscountType VARCHAR(20) NOT NULL,DiscountValue DECIMAL(10,2) NOT NULL,MinimumOrderValue DECIMAL(10,2) NOT NULL DEFAULT 0,ValidFrom DATE NOT NULL,ValidTo DATE NOT NULL,UsageLimit INT,Status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',CHECK(DiscountType IN ('PERCENT','FIXED')),CHECK(DiscountValue>0),CHECK(MinimumOrderValue>=0),CHECK(ValidTo>=ValidFrom),CHECK(UsageLimit IS NULL OR UsageLimit>=0));
CREATE TABLE ORDERS(OrderID INT AUTO_INCREMENT PRIMARY KEY,CustomerID INT NOT NULL,AddressID INT NOT NULL,CouponID INT,OrderTime TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,Status VARCHAR(20) NOT NULL DEFAULT 'PENDING',Subtotal DECIMAL(10,2) NOT NULL,ShippingFee DECIMAL(10,2) NOT NULL DEFAULT 0,DiscountAmount DECIMAL(10,2) NOT NULL DEFAULT 0,TaxAmount DECIMAL(10,2) NOT NULL DEFAULT 0,TotalAmount DECIMAL(10,2) NOT NULL,CHECK(Subtotal>=0 AND ShippingFee>=0 AND DiscountAmount>=0 AND TaxAmount>=0 AND TotalAmount>=0),FOREIGN KEY(CustomerID) REFERENCES CUSTOMER(CustomerID),FOREIGN KEY(AddressID) REFERENCES CUSTOMER_ADDRESS(AddressID),FOREIGN KEY(CouponID) REFERENCES COUPON(CouponID) ON DELETE SET NULL);
CREATE TABLE ORDER_ITEM(OrderID INT NOT NULL,LineNo INT NOT NULL,ProductID INT NOT NULL,Quantity INT NOT NULL,UnitPriceAtOrder DECIMAL(10,2) NOT NULL,LineDiscount DECIMAL(10,2) NOT NULL DEFAULT 0,LineTotal DECIMAL(10,2) NOT NULL,PRIMARY KEY(OrderID,LineNo),CHECK(LineNo>0 AND Quantity>0 AND UnitPriceAtOrder>=0 AND LineDiscount>=0 AND LineTotal>=0),FOREIGN KEY(OrderID) REFERENCES ORDERS(OrderID) ON DELETE CASCADE,FOREIGN KEY(ProductID) REFERENCES PRODUCT(ProductID));
CREATE TABLE PAYMENT(PaymentID INT AUTO_INCREMENT PRIMARY KEY,OrderID INT NOT NULL UNIQUE,PaymentMethod VARCHAR(50) NOT NULL,Amount DECIMAL(10,2) NOT NULL,TransactionReference VARCHAR(100) NOT NULL UNIQUE,PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'PENDING',PaidAt TIMESTAMP NULL,CHECK(Amount>0),FOREIGN KEY(OrderID) REFERENCES ORDERS(OrderID));
CREATE TABLE SHIPMENT(ShipmentID INT AUTO_INCREMENT PRIMARY KEY,OrderID INT NOT NULL UNIQUE,CarrierName VARCHAR(100) NOT NULL,TrackingNumber VARCHAR(100) NOT NULL UNIQUE,ShippedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,DeliveredAt TIMESTAMP NULL,ShipmentStatus VARCHAR(20) NOT NULL DEFAULT 'CREATED',FOREIGN KEY(OrderID) REFERENCES ORDERS(OrderID));
CREATE TABLE REVIEW(ReviewID INT AUTO_INCREMENT PRIMARY KEY,CustomerID INT NOT NULL,OrderID INT NOT NULL,LineNo INT NOT NULL,Rating INT NOT NULL,Comment TEXT,CreatedAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,UNIQUE(OrderID,LineNo),CHECK(Rating BETWEEN 1 AND 5),FOREIGN KEY(CustomerID) REFERENCES CUSTOMER(CustomerID),FOREIGN KEY(OrderID,LineNo) REFERENCES ORDER_ITEM(OrderID,LineNo));
-- Sample data
INSERT INTO CUSTOMER(Name,Email,Phone,RegistrationDate) VALUES('Aarav Sharma','aarav@example.com','9876500001','2025-01-10'),('Meera Singh','meera@example.com','9876500002','2025-02-12');
INSERT INTO CUSTOMER_ADDRESS(CustomerID,HouseOrFlat,Street,Locality,City,State,PostalCode,IsDefault) VALUES(1,'A-12','College Road','Sector 5','Chandigarh','Chandigarh','160001',TRUE),(2,'B-8','Market Street','Sector 9','Chandigarh','Chandigarh','160009',TRUE);
INSERT INTO SELLER(SellerName,Phone,Email,BusinessName,RegistrationDate) VALUES('TechKart','9811100001','seller@techkart.example','TechKart Retail','2025-01-01');
INSERT INTO PRODUCT_CATEGORY(CategoryName,Description,DisplayOrder) VALUES('Electronics','Electronic devices',1),('Books','Printed books',2);
INSERT INTO PRODUCT(SellerID,CategoryID,ProductName,Description,Price,Brand,StockQuantity) VALUES(1,1,'Wireless Mouse','2.4 GHz mouse',799,'Logi',40),(1,2,'DBMS Fundamentals','Database textbook',599,'Academic Press',25);
INSERT INTO CART(CustomerID) VALUES(1),(2);
INSERT INTO COUPON(Code,DiscountType,DiscountValue,MinimumOrderValue,ValidFrom,ValidTo,UsageLimit) VALUES('WELCOME10','PERCENT',10,500,'2025-01-01','2025-12-31',100);
INSERT INTO ORDERS(CustomerID,AddressID,CouponID,Status,Subtotal,ShippingFee,DiscountAmount,TaxAmount,TotalAmount) VALUES(1,1,1,'PAID',799,50,79.90,38.45,807.55),(2,2,NULL,'PENDING',599,40,0,29.95,668.95);
INSERT INTO ORDER_ITEM VALUES(1,1,1,1,799,79.90,719.10),(2,1,2,1,599,0,599);
INSERT INTO PAYMENT(OrderID,PaymentMethod,Amount,TransactionReference,PaymentStatus,PaidAt) VALUES(1,'UPI',807.55,'TXN-10001','SUCCESS',CURRENT_TIMESTAMP),(2,'COD',668.95,'TXN-10002','PENDING',NULL);
INSERT INTO SHIPMENT(OrderID,CarrierName,TrackingNumber,ShipmentStatus) VALUES(1,'BlueDart','BD-10001','IN_TRANSIT');
INSERT INTO REVIEW(CustomerID,OrderID,LineNo,Rating,Comment) VALUES(1,1,1,5,'Good quality and fast delivery');

SELECT c.Name,o.OrderID,o.Status,o.TotalAmount FROM CUSTOMER c JOIN ORDERS o ON o.CustomerID=c.CustomerID;
SELECT o.OrderID,p.ProductName,oi.Quantity,oi.UnitPriceAtOrder,oi.LineTotal FROM ORDERS o JOIN ORDER_ITEM oi ON oi.OrderID=o.OrderID JOIN PRODUCT p ON p.ProductID=oi.ProductID;

USE ecommerce_marketplace;
SHOW TABLES;
USE ecommerce_marketplace;
UPDATE COUPON
   SET ValidTo = '2030-12-31'
 WHERE Code = 'WELCOME10'
   AND ValidTo < CURRENT_DATE();
DROP FUNCTION IF EXISTS fn_order_expected_total;
DROP FUNCTION IF EXISTS fn_customer_paid_total;
DELIMITER $$
CREATE FUNCTION fn_order_expected_total(p_order_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2) DEFAULT NULL;

    IF p_order_id IS NULL THEN
        RETURN NULL;
    END IF;

    BEGIN
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_total = NULL;

        SELECT ROUND(
                   Subtotal + ShippingFee - DiscountAmount + TaxAmount,
                   2
               )
          INTO v_total
          FROM ORDERS
         WHERE OrderID = p_order_id;
    END;

    RETURN v_total;
END$$

CREATE FUNCTION fn_customer_paid_total(p_customer_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_paid_total DECIMAL(12,2) DEFAULT 0.00;

    IF p_customer_id IS NULL THEN
        RETURN 0.00;
    END IF;

    SELECT COALESCE(SUM(TotalAmount), 0.00)
      INTO v_paid_total
      FROM ORDERS
     WHERE CustomerID = p_customer_id
       AND Status = 'PAID';

    RETURN v_paid_total;
END$$

DELIMITER ;


DROP TRIGGER IF EXISTS trg_order_item_calculate_line_total;
DROP TRIGGER IF EXISTS trg_review_validate_customer;

DELIMITER $$

CREATE TRIGGER trg_order_item_calculate_line_total
BEFORE INSERT ON ORDER_ITEM
FOR EACH ROW
BEGIN
    DECLARE v_gross DECIMAL(12,2);

    IF NEW.Quantity IS NULL OR NEW.Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Order item quantity must be greater than zero';
    END IF;

    IF NEW.UnitPriceAtOrder IS NULL OR NEW.UnitPriceAtOrder < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unit price cannot be negative';
    END IF;

    IF NEW.LineDiscount IS NULL OR NEW.LineDiscount < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Line discount cannot be negative';
    END IF;

    SET v_gross = NEW.Quantity * NEW.UnitPriceAtOrder;

    IF NEW.LineDiscount > v_gross THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Line discount cannot exceed the gross line amount';
    END IF;

    SET NEW.LineTotal = ROUND(v_gross - NEW.LineDiscount, 2);
END$$

CREATE TRIGGER trg_review_validate_customer
BEFORE INSERT ON REVIEW
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1
          FROM ORDERS
         WHERE OrderID = NEW.OrderID
           AND CustomerID = NEW.CustomerID
           AND Status = 'PAID'
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Review rejected: customer must own a PAID order';
    END IF;
END$$

DELIMITER ;
DROP PROCEDURE IF EXISTS sp_customer_order_report;
DROP PROCEDURE IF EXISTS sp_coupon_usage_report;

DELIMITER $$

CREATE PROCEDURE sp_customer_order_report(IN p_customer_id INT)
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_order_id INT;
    DECLARE v_order_status VARCHAR(20);
    DECLARE v_stored_total DECIMAL(10,2);
    DECLARE v_expected_total DECIMAL(10,2);

    DECLARE cur_customer_orders CURSOR FOR
        SELECT OrderID, Status, TotalAmount
          FROM ORDERS
         WHERE CustomerID = p_customer_id
         ORDER BY OrderID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_customer_order_report;
        RESIGNAL;
    END;

    IF p_customer_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'CustomerID cannot be NULL';
    END IF;

    IF NOT EXISTS (
        SELECT 1
          FROM CUSTOMER
         WHERE CustomerID = p_customer_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_customer_order_report;

    CREATE TEMPORARY TABLE tmp_customer_order_report (
        OrderID INT,
        OrderStatus VARCHAR(20),
        StoredTotal DECIMAL(10,2),
        ExpectedTotal DECIMAL(10,2),
        DifferenceAmount DECIMAL(10,2)
    );

    OPEN cur_customer_orders;

    customer_loop: LOOP
        FETCH cur_customer_orders
         INTO v_order_id, v_order_status, v_stored_total;

        IF v_done THEN
            LEAVE customer_loop;
        END IF;

        SET v_expected_total = fn_order_expected_total(v_order_id);

        INSERT INTO tmp_customer_order_report
        VALUES (
            v_order_id,
            v_order_status,
            v_stored_total,
            v_expected_total,
            ROUND(v_stored_total - v_expected_total, 2)
        );
    END LOOP;

    CLOSE cur_customer_orders;

    SELECT *
      FROM tmp_customer_order_report
     ORDER BY OrderID;

    DROP TEMPORARY TABLE IF EXISTS tmp_customer_order_report;
END$$

CREATE PROCEDURE sp_coupon_usage_report(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_coupon_id INT;
    DECLARE v_coupon_code VARCHAR(50);
    DECLARE v_usage_limit INT;
    DECLARE v_valid_from DATE;
    DECLARE v_valid_to DATE;
    DECLARE v_order_count INT DEFAULT 0;
    DECLARE v_discount_total DECIMAL(12,2) DEFAULT 0.00;

    DECLARE cur_coupon_list CURSOR FOR
        SELECT CouponID, Code, UsageLimit, ValidFrom, ValidTo
          FROM COUPON
         ORDER BY Code;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_coupon_usage_report;
        RESIGNAL;
    END;

    IF p_start_date IS NULL OR p_end_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Start date and end date are required';
    END IF;

    IF p_start_date > p_end_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'Start date cannot be later than end date';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_coupon_usage_report;

    CREATE TEMPORARY TABLE tmp_coupon_usage_report (
        CouponID INT,
        CouponCode VARCHAR(50),
        UsageLimit INT,
        ValidFrom DATE,
        ValidTo DATE,
        OrdersUsingCoupon INT,
        TotalDiscountGiven DECIMAL(12,2)
    );

    OPEN cur_coupon_list;

    coupon_loop: LOOP
        FETCH cur_coupon_list
         INTO v_coupon_id, v_coupon_code, v_usage_limit,
              v_valid_from, v_valid_to;

        IF v_done THEN
            LEAVE coupon_loop;
        END IF;

        SELECT COUNT(*),
               COALESCE(SUM(DiscountAmount), 0.00)
          INTO v_order_count, v_discount_total
          FROM ORDERS
         WHERE CouponID = v_coupon_id
           AND OrderTime >= p_start_date
           AND OrderTime < DATE_ADD(p_end_date, INTERVAL 1 DAY);

        INSERT INTO tmp_coupon_usage_report
        VALUES (
            v_coupon_id,
            v_coupon_code,
            v_usage_limit,
            v_valid_from,
            v_valid_to,
            v_order_count,
            v_discount_total
        );
    END LOOP;

    CLOSE cur_coupon_list;

    SELECT *
      FROM tmp_coupon_usage_report
     ORDER BY CouponCode;

    DROP TEMPORARY TABLE IF EXISTS tmp_coupon_usage_report;
END$$

DELIMITER ;


SELECT fn_order_expected_total(1) AS ExpectedOrderTotal;

SELECT fn_customer_paid_total(1) AS CustomerPaidTotal;

CALL sp_customer_order_report(1);

CALL sp_coupon_usage_report(
    DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY),
    CURRENT_DATE()
);

SHOW TRIGGERS FROM ecommerce_marketplace;

SHOW PROCEDURE STATUS
 WHERE Db = 'ecommerce_marketplace'
   AND Name IN (
       'sp_customer_order_report',
       'sp_coupon_usage_report'
   );

SHOW FUNCTION STATUS
 WHERE Db = 'ecommerce_marketplace'
   AND Name IN (
       'fn_order_expected_total',
       'fn_customer_paid_total'
   );

show tables;
