use bookDB;
-- tables
create table bookcopies(
    copy_id int primary key,
    book_id int,
    available_status bit,
    foreign key (book_id) references books(book_id)
);

create table users(
    user_id int primary key,
    user_name varchar(50)
);

-- borrowing table
create table borrowing(
    borrow_id int identity(1,1) primary key,
    member_id int,
    copy_id int,
    borrow_date datetime,
    return_date datetime,
    foreign key (member_id) references users(user_id),
    foreign key (copy_id) references bookcopies(copy_id)
);


-- checkout book
go
create procedure checkout_book
    @member_id int,
    @copy_id int
as
begin
    insert into borrowing(member_id, copy_id, borrow_date)
    values(@member_id, @copy_id, getdate());

    update bookcopies
    set available_status = 0
    where copy_id = @copy_id;
end;

-- return book
go
create procedure return_book
    @member_id int,
    @copy_id int
as
begin
    update borrowing
    set return_date = getdate()
    where member_id = @member_id and copy_id = @copy_id
    and return_date is null;

    update bookcopies
    set available_status = 1
    where copy_id = @copy_id;
end;


-- count books by author
go
create function count_books_by_author(@author_id int)
returns int
as
begin
    declare @total int;

    select @total = count(*)
    from books
    where book_id= @author_id;

    return @total;
end;

select * from sales;
select * from books;
-- overdue books
go
create function get_overdue_books()
returns table
as
return
(
    select *
    from borrowing
    where return_date is null
    and datediff(day, borrow_date, getdate()) > 7
);