-- 用户管理信息系统 建表脚本（H2 MODE=MySQL，SQL 方言与课程第3章 MySQL 项目一致）
-- 字段：username(PK) / password / age / sex / phone / email / create_time / update_time
drop table if exists userinfo;

create table userinfo (
    username     varchar(50)  not null primary key,
    password     varchar(100) not null,
    age          int,
    sex          varchar(10),
    phone        varchar(20),
    email        varchar(50),
    create_time  datetime default current_timestamp,
    update_time  datetime default current_timestamp
);
