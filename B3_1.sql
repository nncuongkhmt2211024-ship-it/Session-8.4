CREATE TABLE products (
      id SERIAL PRIMARY KEY,
      name VARCHAR(100),
      price NUMERIC,
      discount_percent INT
);
INSERT INTO products (name, price, discount_percent)
VALUES
    ('Laptop Dell Inspiron', 15000000, 10),
    ('Chuột không dây Logitech', 350000, 5),
    ('Bàn phím cơ DareU', 800000, 15),
    ('Màn hình LG 24 inch', 3000000, 0),
    ('Tai nghe Bluetooth Sony', 1200000, 20);

CREATE OR REPLACE PROCEDURE calculate_discount(
    p_id INT,
    OUT p_final_price NUMERIC
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_price NUMERIC;
    v_discount INT;
BEGIN
    -- 1a. Lấy giá (price) và phần trăm giảm giá (discount_percent) của sản phẩm
    SELECT price, discount_percent
    INTO v_price, v_discount
    FROM products
    WHERE id = p_id;

    -- Kiểm tra phòng hờ nếu nhập sai id không có trong bảng
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy sản phẩm với id = %', p_id;
    END IF;

    -- 1c. Nếu phần trăm giảm giá > 50, thì giới hạn chỉ còn 50%
    IF v_discount > 50 THEN
        v_discount := 50;
    END IF;

    -- 1b. Tính giá sau giảm (Chia 100.0 để đảm bảo không bị lỗi chia số nguyên trong SQL)
    p_final_price := v_price - (v_price * v_discount / 100.0);

    -- 2. Cập nhật lại cột price trong bảng products thành giá sau giảm
    UPDATE products
    SET price = p_final_price
    WHERE id = p_id;
END;
$$;

DO $$
    DECLARE
        p_final_price NUMERIC;
    BEGIN
        -- Gọi procedure cho sản phẩm có id = 2, gán kết quả vào biến
        CALL calculate_discount(2, p_final_price);

        -- In giá cuối cùng ra màn hình
        RAISE NOTICE 'Giá sau khi giảm của sản phẩm là: %', p_final_price;
END $$;