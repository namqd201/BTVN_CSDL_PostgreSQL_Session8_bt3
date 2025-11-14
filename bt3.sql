CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    job_level INT,
    salary NUMERIC
);

-- Dữ liệu mẫu để kiểm tra
INSERT INTO employees (emp_name, job_level, salary) VALUES
('Nguyen Van A', 1, 5000000),
('Le Thi B', 2, 7500000),
('Tran Van C', 3, 10000000),
('Pham Van D', 1, 6000000);

-- TẠO FUNCTION (Sử dụng FUNCTION để trả về giá trị thông qua OUT parameter)
CREATE OR REPLACE FUNCTION adjust_salary(
    p_emp_id INT,
    OUT p_new_salary NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    v_level INT;
    v_current_salary NUMERIC;
    v_percent_increase NUMERIC;
BEGIN
    -- Lấy thông tin hiện tại của nhân viên
    SELECT job_level, salary
    INTO v_level, v_current_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    -- Kiểm tra nhân viên tồn tại
    IF v_level IS NULL THEN
        RAISE EXCEPTION 'Lỗi: Không tìm thấy nhân viên có emp_id = %', p_emp_id;
    END IF;

    -- Xác định tỷ lệ tăng lương dựa trên job_level
    CASE v_level
        WHEN 1 THEN v_percent_increase := 0.05; -- Tăng 5%
        WHEN 2 THEN v_percent_increase := 0.10; -- Tăng 10%
        WHEN 3 THEN v_percent_increase := 0.15; -- Tăng 15%
        ELSE v_percent_increase := 0.00;        -- Mức lương không đổi nếu level không xác định
    END CASE;

    -- Cập nhật lương mới
    p_new_salary := v_current_salary * (1 + v_percent_increase);

    UPDATE employees
    SET salary = p_new_salary
    WHERE emp_id = p_emp_id;
    
    -- Trả về lương mới qua tham số OUT (chức năng của RETURN NEXT hoặc chỉ cần có OUT)
    RETURN p_new_salary;
    
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Lỗi hệ thống khi cập nhật lương cho emp_id %: %', p_emp_id, SQLERRM;
END;
$$;

SELECT * FROM employees WHERE emp_id = 3;

-- 2. Thực thi FUNCTION để cập nhật lương cho emp_id = 3
SELECT adjust_salary(3);

-- 3. Kiểm tra lại lương mới
SELECT * FROM employees WHERE emp_id = 3;

-- 4. Thử thực thi với nhân viên khác (emp_id = 1, Level 1)
SELECT adjust_salary(1);
SELECT * FROM employees WHERE emp_id = 1;