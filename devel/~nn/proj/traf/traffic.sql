/****** Object:  Database TRAFFIC    Script Date: 28.09.2005 12:42:00 ******/
CREATE DATABASE [TRAFFIC]  ON (NAME = N'TRAFFIC_Data', FILENAME = N'e:\var\db\MSSQL\data\TRAFFIC_Data.MDF' , SIZE = 1, FILEGROWTH = 10%) LOG ON (NAME = N'TRAFFIC_Log', FILENAME = N'e:\var\db\MSSQL\data\TRAFFIC_Log.LDF' , SIZE = 1, FILEGROWTH = 10%)
 COLLATE Cyrillic_General_CI_AS
GO

exec sp_dboption N'TRAFFIC', N'autoclose', N'false'
GO

exec sp_dboption N'TRAFFIC', N'bulkcopy', N'false'
GO

exec sp_dboption N'TRAFFIC', N'trunc. log', N'false'
GO

exec sp_dboption N'TRAFFIC', N'torn page detection', N'true'
GO

exec sp_dboption N'TRAFFIC', N'read only', N'false'
GO

exec sp_dboption N'TRAFFIC', N'dbo use', N'false'
GO

exec sp_dboption N'TRAFFIC', N'single', N'false'
GO

exec sp_dboption N'TRAFFIC', N'autoshrink', N'false'
GO

exec sp_dboption N'TRAFFIC', N'ANSI null default', N'false'
GO

exec sp_dboption N'TRAFFIC', N'recursive triggers', N'false'
GO

exec sp_dboption N'TRAFFIC', N'ANSI nulls', N'false'
GO

exec sp_dboption N'TRAFFIC', N'concat null yields null', N'false'
GO

exec sp_dboption N'TRAFFIC', N'cursor close on commit', N'false'
GO

exec sp_dboption N'TRAFFIC', N'default to local cursor', N'false'
GO

exec sp_dboption N'TRAFFIC', N'quoted identifier', N'false'
GO

exec sp_dboption N'TRAFFIC', N'ANSI warnings', N'false'
GO

exec sp_dboption N'TRAFFIC', N'auto create statistics', N'true'
GO

exec sp_dboption N'TRAFFIC', N'auto update statistics', N'true'
GO

use [TRAFFIC]
GO

/****** Object:  Table [dbo].[protocols]    Script Date: 28.09.2005 12:42:01 ******/
CREATE TABLE [dbo].[protocols] (
	[protocol_id] [int] NOT NULL ,
	[name] [varchar] (20) COLLATE Cyrillic_General_CI_AS NULL 
) ON [PRIMARY]
GO

/****** Object:  Table [dbo].[users]    Script Date: 28.09.2005 12:42:01 ******/
CREATE TABLE [dbo].[users] (
	[user_id] [int] NOT NULL ,
	[name] [varchar] (20) COLLATE Cyrillic_General_CI_AS NULL 
) ON [PRIMARY]
GO

/****** Object:  Table [dbo].[traffic]    Script Date: 28.09.2005 12:42:02 ******/
CREATE TABLE [dbo].[traffic] (
	[trafic_id] [int] NOT NULL ,
	[date] [datetime] NULL ,
	[user_id] [int] NOT NULL ,
	[protocol_id] [int] NOT NULL ,
	[size] [int] NULL 
) ON [PRIMARY]
GO

 CREATE  UNIQUE  CLUSTERED  INDEX [XPKprotocols] ON [dbo].[protocols]([protocol_id]) ON [PRIMARY]
GO

 CREATE  UNIQUE  CLUSTERED  INDEX [XPKusers] ON [dbo].[users]([user_id]) ON [PRIMARY]
GO

 CREATE  UNIQUE  CLUSTERED  INDEX [XPKtraffic] ON [dbo].[traffic]([trafic_id], [user_id], [protocol_id]) ON [PRIMARY]
GO

 CREATE  INDEX [XIF1traffic] ON [dbo].[traffic]([user_id]) ON [PRIMARY]
GO

 CREATE  INDEX [XIF2traffic] ON [dbo].[traffic]([protocol_id]) ON [PRIMARY]
GO

ALTER TABLE [dbo].[traffic] ADD 
	 FOREIGN KEY 
	(
		[protocol_id]
	) REFERENCES [dbo].[protocols] (
		[protocol_id]
	),
	 FOREIGN KEY 
	(
		[user_id]
	) REFERENCES [dbo].[users] (
		[user_id]
	)
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/****** Object:  Trigger dbo.tD_protocols    Script Date: 28.09.2005 12:42:02 ******/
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
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/****** Object:  Trigger dbo.tU_protocols    Script Date: 28.09.2005 12:42:02 ******/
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
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/****** Object:  Trigger dbo.tD_users    Script Date: 28.09.2005 12:42:02 ******/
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
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/****** Object:  Trigger dbo.tU_users    Script Date: 28.09.2005 12:42:02 ******/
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
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/****** Object:  Trigger dbo.tD_traffic    Script Date: 28.09.2005 12:42:02 ******/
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
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO

/****** Object:  Trigger dbo.tU_traffic    Script Date: 28.09.2005 12:42:02 ******/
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
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

