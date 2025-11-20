/*
    Viết transaction quản lý 1 giao dịch chuyển tiền:
        - Kiểm tra tính đúng đắn của các tài khoản gửi và nhận
        - Kiểm tra số dư tài khoản gửi có lớn hơn số tiền gửi
        - Trừ tiên tài khoản gửi
        - Tạo 1 giao dịch chuyển tiền
        - Cộng tiền tài khoản nhận
*/

create table accounts
(
    acc_id      serial primary key,
    acc_no      varchar(50)  not null unique,
    acc_name    varchar(100) not null,
    acc_balance float        not null,
    acc_status  boolean
);
create table transactions
(
    trans_id       serial primary key,
    acc_id_sender  int   not null,
    foreign key (acc_id_sender) references accounts (acc_id),
    acc_id_recieve int   not null,
    foreign key (acc_id_recieve) references accounts (acc_id),
    trans_amount   float not null,
    trans_created  date default (current_date)
);
insert into accounts(acc_no, acc_name, acc_balance, acc_status)
values ('123456', 'Nguyễn Văn A', 100000, true),
       ('987654', 'Nguyễn Văn B', 40000, false);
-- Viết procedure thực hiện chuyển tiền
create or replace procedure funds_transfer(acc_no_sender varchar(50), acc_no_recieve varchar(50), amount float)
    language plpgsql as
$$
declare
    cnt_acc_no     int;
    balance        float;
    acc_id_sender  int;
    acc_id_recieve int;
begin

    -- Bắt 1 transaction
    begin
        -- Kiểm tra số tài khoản gửi và nhận có chính xác
        select count(acc.acc_no)
        into cnt_acc_no
        from accounts acc
        where acc.acc_no in (acc_no_sender, acc_no_recieve)
          and acc_status;
        if cnt_acc_no != 2 then
            raise exception 'Tài khoản không chính xác';
        end if;
        select acc.acc_balance into balance from accounts acc where acc.acc_no like acc_no_sender;
        if balance < amount then
            raise exception 'Số dư không đủ';
        end if;
        update accounts
        set acc_balance = acc_balance - amount
        where acc_no like acc_no_sender;
        select acc_id into acc_id_sender from accounts where acc_no like acc_no_sender;
        select acc_id into acc_id_recieve from accounts where acc_no like acc_no_recieve;
        insert into transactions(acc_id_sender, acc_id_recieve, trans_amount)
        values (acc_id_sender, acc_id_recieve, amount);
        update accounts
        set acc_balance = acc_balance + amount
        where acc_no like acc_no_recieve;
    Exception
        when others then
            ROLLBACK;
            Raise;
    end; -- kết thúc khối lệnh của transaction
end; -- kết thúc procedure
$$;
select *
from accounts;
call funds_transfer('123456', '987654', 30000.00);

BEGIN; -- start transaction
do
$$
    BEGIN
        update accounts
        set acc_balance = acc_balance - 30000
        where acc_no = '123456';
        update accounts
        set acc_balance = acc_balance + 30000
        where acc_no = '987654';
        COMMIT;
    exception
        when others then
            ROLLBACK;
            raise;
    END;
$$ language plpgsql;

/*
    Viết 1 procedure tạo mới 1 hóa đơn thực hiện các công việc:
    - Thêm 1 bản ghi vào orders
    - Trừ số lượng sản phẩm trong bảng product
    - Cần quản lý transaction, nếu số lượng sản phẩm trong orders lớn hơn
    số lượng trong product thì thực hiện rollback
*/

