#!/bin/sh
# 2011: WebNotes + ERPNext as CGI scripts under Apache, on CentOS 6.
# Runs as root inside the CentOS 6 root filesystem, once, at build time.
set -e

PORT=${MUSEUM_PORT:-9011}
FRAPPE=d9404210e4
ERPNEXT=c1e6e4c752
WWW=/var/www/webnotes
STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine

# 1. CentOS 6 is end of life: point yum at the archive.
cat > /etc/yum.repos.d/CentOS-Base.repo <<REPO
[base]
name=CentOS-6.10 - Base (vault)
baseurl=http://vault.centos.org/6.10/os/x86_64/
gpgcheck=0
[updates]
name=CentOS-6.10 - Updates (vault)
baseurl=http://vault.centos.org/6.10/updates/x86_64/
gpgcheck=0
REPO

yum -y install httpd mysql-server MySQL-python python-simplejson pytz python-dateutil

# 2. The code: the first commits of WebNotes and ERPNext, 8 June 2011.
rm -rf $WWW
mkdir -p $WWW/modules
curl -sSL https://codeload.github.com/frappe/frappe/tar.gz/$FRAPPE | tar xz -C $WWW --strip-components=1
curl -sSL https://codeload.github.com/frappe/erpnext/tar.gz/$ERPNEXT | tar xz -C $WWW/modules --strip-components=1
mkdir -p $WWW/logs $WWW/user_files
chown -R apache:apache $WWW

# 3. Apache: one port, run index.cgi for every page.
sed -i "s/^Listen .*/Listen 127.0.0.1:$PORT/" /etc/httpd/conf/httpd.conf
sed -i "s|^DocumentRoot .*|DocumentRoot \"$WWW\"|" /etc/httpd/conf/httpd.conf
rm -f /etc/httpd/conf.d/welcome.conf
cat > /etc/httpd/conf.d/webnotes.conf <<CONF
ServerName localhost
<Directory $WWW>
    Options +ExecCGI
    AddHandler cgi-script .cgi
    DirectoryIndex index.cgi
    AllowOverride None
</Directory>
CONF

# 4. MySQL: data in the state folder, no network, socket only.
cat > /etc/my.cnf <<CNF
[mysqld]
datadir=$STATE/mysql
socket=/var/lib/mysql/mysql.sock
skip-networking
user=mysql

[mysqld_safe]
log-error=$STATE/mysqld.log
pid-file=$STATE/mysqld.pid
CNF

# 5. defs.py: which database to use.
cat > $WWW/cgi-bin/webnotes/defs.py <<DEFS
default_db_name = 'erpnext'
db_password = 'erpnext'
mysql_path = ''
files_path = '$WWW/user_files'
modules_path = '$WWW/modules'
developer_mode = 0
user_timezone = 'Asia/Calcutta'
mail_server = None
mail_login = None
mail_password = None
mail_port = None
use_ssl = None
batch_emails = 0
log_file_name = 'logs/error_log.txt'
debug_log_dbs = []
log_level = 'logging.INFO'
log_file_size = 5000
log_file_backup_count = 5
DEFS

# 6. A fresh database from ERPNext's master.sql.gz.
#    These are the steps of the period installer (install.py), done by hand.
#    install.py also re-imports the Core module after the restore; master.sql
#    already contains Core, and the re-import fails on linked records.
rm -rf $STATE $PRISTINE
mkdir -p $STATE /var/lib/mysql
chown mysql:mysql $STATE /var/lib/mysql
mysql_install_db --user=mysql --datadir=$STATE/mysql
mysqld_safe &
while [ ! -S /var/lib/mysql/mysql.sock ]; do sleep 1; done

mysql -u root -e "CREATE DATABASE erpnext"
mysql -u root -e "GRANT ALL ON erpnext.* TO 'erpnext'@'localhost' IDENTIFIED BY 'erpnext'"
gunzip -c $WWW/modules/master.sql.gz | mysql -u root erpnext
mysql -u root erpnext -e "DROP TABLE IF EXISTS __DocTypeCache"
mysql -u root erpnext -e "CREATE TABLE __DocTypeCache (name VARCHAR(120), modified DATETIME, content TEXT, server_code_compiled TEXT)"
mysql -u root erpnext -e "UPDATE tabProfile SET password = PASSWORD('admin') WHERE name = 'Administrator'"

# 7. The shop every year opens on: Chronos Trading Co. (seed/2011.sql,
#    copied to /museum/seed.sql by the runner).
mysql -u root erpnext < /museum/seed.sql

mysqladmin -u root shutdown
while [ -S /var/lib/mysql/mysql.sock ]; do sleep 1; done

# 8. Keep a clean copy. Reset is: replace state with pristine.
cp -a $STATE $PRISTINE
