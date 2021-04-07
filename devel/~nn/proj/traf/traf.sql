
CREATE TABLE protocols (
       protocol_id          int NOT NULL,
       name                 varchar(20) NULL
)


CREATE UNIQUE CLUSTERED INDEX XPKprotocols ON protocols
(
       protocol_id                    ASC
)


CREATE TABLE traffic (
       trafic_id            int NOT NULL,
       date                 datetime NULL,
       user_id              int NOT NULL,
       protocol_id          int NOT NULL,
       size                 int NULL
)


CREATE UNIQUE CLUSTERED INDEX XPKtraffic ON traffic
(
       trafic_id                      ASC,
       user_id                        ASC,
       protocol_id                    ASC
)


CREATE INDEX XIF1traffic ON traffic
(
       user_id                        ASC
)


CREATE INDEX XIF2traffic ON traffic
(
       protocol_id                    ASC
)


CREATE TABLE users (
       user_id              int NOT NULL,
       name                 varchar(20) NULL
)


CREATE UNIQUE CLUSTERED INDEX XPKusers ON users
(
       user_id                        ASC
)

ALTER TABLE traffic
       ADD FOREIGN KEY (protocol_id)
                             REFERENCES protocols  (protocol_id)
                             ON DELETE NO ACTION
                             ON UPDATE NO ACTION

ALTER TABLE traffic
       ADD FOREIGN KEY (user_id)
                             REFERENCES users  (user_id)
                             ON DELETE NO ACTION
                             ON UPDATE NO ACTION

create trigger tD_protocols on protocols for DELETE as
/* ERwin Builtin Wed Sep 28 12:34:01 2005 */
/* DELETE trigger on protocols */
begin
  declare  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
    /* protocols R/3 traffic ON PARENT DELETE NO ACTION */
    /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="protocols"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/3", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="protocol_id" */
    if exists (
      select * from deleted,traffic
      where
        /*  %JoinFKPK(traffic,deleted," = "," and") */
        traffic.protocol_id = deleted.protocol_id
    )
    begin
      select @errno  = 30001,
             @errmsg = 'Cannot DELETE protocols because traffic exists.'
      goto error
    end


    /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
    return
error:
    raiserror @errno @errmsg
    rollback transaction
end

create trigger tU_protocols on protocols for UPDATE as
/* ERwin Builtin Wed Sep 28 12:34:01 2005 */
/* UPDATE trigger on protocols */
begin
  declare  @numrows int,
           @nullcnt int,
           @validcnt int,
           @insprotocol_id int,
           @errno   int,
           @errmsg  varchar(255)

  select @numrows = @@rowcount
  /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
  /* protocols R/3 traffic ON PARENT UPDATE NO ACTION */
  /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="protocols"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/3", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="protocol_id" */
  if
    /* %ParentPK(" or",update) */
    update(protocol_id)
  begin
    if exists (
      select * from deleted,traffic
      where
        /*  %JoinFKPK(traffic,deleted," = "," and") */
        traffic.protocol_id = deleted.protocol_id
    )
    begin
      select @errno  = 30005,
             @errmsg = 'Cannot UPDATE protocols because traffic exists.'
      goto error
    end
  end


  /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
  return
error:
    raiserror @errno @errmsg
    rollback transaction
end

create trigger tD_traffic on traffic for DELETE as
/* ERwin Builtin Wed Sep 28 12:34:01 2005 */
/* DELETE trigger on traffic */
begin
  declare  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
    /* protocols R/3 traffic ON CHILD DELETE NO ACTION */
    /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="protocols"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/3", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="protocol_id" */
    if exists (select * from deleted,protocols
      where
        /* %JoinFKPK(deleted,protocols," = "," and") */
        deleted.protocol_id = protocols.protocol_id and
        not exists (
          select * from traffic
          where
            /* %JoinFKPK(traffic,protocols," = "," and") */
            traffic.protocol_id = protocols.protocol_id
        )
    )
    begin
      select @errno  = 30010,
             @errmsg = 'Cannot DELETE last traffic because protocols exists.'
      goto error
    end

    /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
    /* users R/2 traffic ON CHILD DELETE NO ACTION */
    /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="users"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/2", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_2", FK_COLUMNS="user_id" */
    if exists (select * from deleted,users
      where
        /* %JoinFKPK(deleted,users," = "," and") */
        deleted.user_id = users.user_id and
        not exists (
          select * from traffic
          where
            /* %JoinFKPK(traffic,users," = "," and") */
            traffic.user_id = users.user_id
        )
    )
    begin
      select @errno  = 30010,
             @errmsg = 'Cannot DELETE last traffic because users exists.'
      goto error
    end


    /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
    return
error:
    raiserror @errno @errmsg
    rollback transaction
end

create trigger tU_traffic on traffic for UPDATE as
/* ERwin Builtin Wed Sep 28 12:34:01 2005 */
/* UPDATE trigger on traffic */
begin
  declare  @numrows int,
           @nullcnt int,
           @validcnt int,
           @instrafic_id int, 
           @insuser_id int, 
           @insprotocol_id int,
           @errno   int,
           @errmsg  varchar(255)

  select @numrows = @@rowcount
  /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
  /* protocols R/3 traffic ON CHILD UPDATE NO ACTION */
  /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="protocols"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/3", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="protocol_id" */
  if
    /* %ChildFK(" or",update) */
    update(protocol_id)
  begin
    select @nullcnt = 0
    select @validcnt = count(*)
      from inserted,protocols
        where
          /* %JoinFKPK(inserted,protocols) */
          inserted.protocol_id = protocols.protocol_id
    /* %NotnullFK(inserted," is null","select @nullcnt = count(*) from inserted where"," and") */
    
    if @validcnt + @nullcnt != @numrows
    begin
      select @errno  = 30007,
             @errmsg = 'Cannot UPDATE traffic because protocols does not exist.'
      goto error
    end
  end

  /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
  /* users R/2 traffic ON CHILD UPDATE NO ACTION */
  /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="users"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/2", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_2", FK_COLUMNS="user_id" */
  if
    /* %ChildFK(" or",update) */
    update(user_id)
  begin
    select @nullcnt = 0
    select @validcnt = count(*)
      from inserted,users
        where
          /* %JoinFKPK(inserted,users) */
          inserted.user_id = users.user_id
    /* %NotnullFK(inserted," is null","select @nullcnt = count(*) from inserted where"," and") */
    
    if @validcnt + @nullcnt != @numrows
    begin
      select @errno  = 30007,
             @errmsg = 'Cannot UPDATE traffic because users does not exist.'
      goto error
    end
  end


  /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
  return
error:
    raiserror @errno @errmsg
    rollback transaction
end

create trigger tD_users on users for DELETE as
/* ERwin Builtin Wed Sep 28 12:34:01 2005 */
/* DELETE trigger on users */
begin
  declare  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
    /* users R/2 traffic ON PARENT DELETE NO ACTION */
    /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="users"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/2", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_2", FK_COLUMNS="user_id" */
    if exists (
      select * from deleted,traffic
      where
        /*  %JoinFKPK(traffic,deleted," = "," and") */
        traffic.user_id = deleted.user_id
    )
    begin
      select @errno  = 30001,
             @errmsg = 'Cannot DELETE users because traffic exists.'
      goto error
    end


    /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
    return
error:
    raiserror @errno @errmsg
    rollback transaction
end

create trigger tU_users on users for UPDATE as
/* ERwin Builtin Wed Sep 28 12:34:01 2005 */
/* UPDATE trigger on users */
begin
  declare  @numrows int,
           @nullcnt int,
           @validcnt int,
           @insuser_id int,
           @errno   int,
           @errmsg  varchar(255)

  select @numrows = @@rowcount
  /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
  /* users R/2 traffic ON PARENT UPDATE NO ACTION */
  /* ERWIN_RELATION:PARENT_OWNER="", PARENT_TABLE="users"
    CHILD_OWNER="", CHILD_TABLE="traffic"
    P2C_VERB_PHRASE="R/2", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_2", FK_COLUMNS="user_id" */
  if
    /* %ParentPK(" or",update) */
    update(user_id)
  begin
    if exists (
      select * from deleted,traffic
      where
        /*  %JoinFKPK(traffic,deleted," = "," and") */
        traffic.user_id = deleted.user_id
    )
    begin
      select @errno  = 30005,
             @errmsg = 'Cannot UPDATE users because traffic exists.'
      goto error
    end
  end


  /* ERwin Builtin Wed Sep 28 12:34:01 2005 */
  return
error:
    raiserror @errno @errmsg
    rollback transaction
end
