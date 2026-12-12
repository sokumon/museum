#!/bin/sh
# 2012: ERPNext on wnframework, still CGI scripts under Apache, on CentOS 6.
# New since 2011: the lib/ + app/ layout, a built public/ folder, memcached.
# Runs as root inside the CentOS 6 root filesystem, once, at build time.
set -e

PORT=${MUSEUM_PORT:-9012}
FRAPPE=00b25a6e4
ERPNEXT=6072a682b
SITE=/var/www/erpnext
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

# Some Python libraries 2012 imports are only in EPEL; its archive still serves EL6.
cat > /etc/yum.repos.d/epel-archive.repo <<REPO
[epel]
name=EPEL 6 (archive)
baseurl=https://archives.fedoraproject.org/pub/archive/epel/6/x86_64/
gpgcheck=0
REPO

yum -y install httpd mysql-server MySQL-python python-simplejson pytz python-dateutil \
    memcached python-memcached \
    python-jinja2 python-markdown2 python-requests python-chardet python-feedparser python-imaging
# Not installed: pygeoip (optional, wrapped in a try in sessions.py) and
# termcolor (only for wnf.py --replace, a developer command).

# 2. The code: wnframework in lib/, ERPNext in app/, as the 2012 README sets it up.
rm -rf $SITE
mkdir -p $SITE/lib $SITE/app
curl -sSL https://codeload.github.com/frappe/frappe/tar.gz/$FRAPPE | tar xz -C $SITE/lib --strip-components=1
curl -sSL https://codeload.github.com/frappe/erpnext/tar.gz/$ERPNEXT | tar xz -C $SITE/app --strip-components=1

# 3. conf.py: lib/conf/conf.py is the template.
cp $SITE/lib/conf/conf.py $SITE/conf.py
sed -i "s/^db_name = .*/db_name = 'erpnext'/" $SITE/conf.py
sed -i "s/^db_password = .*/db_password = 'erpnext'/" $SITE/conf.py

# 4. The public/ folder Apache serves (symlinks into lib/ and app/).
cd $SITE
python -c "import sys; sys.path += ['lib']; from webnotes.install_lib import setup_public_folder; setup_public_folder.make()"
mkdir -p $SITE/logs

# 5. Apache, after lib/conf/apache.conf, pointed at public/ on our port.
#    The sample's rewrite rules expect the site in a sub-folder; at the web
#    root they send js/ and css/ to web.py. Same intent, written for the root:
#    files that exist are served, any other page name goes to web.py.
sed -i "s/^Listen .*/Listen 127.0.0.1:$PORT/" /etc/httpd/conf/httpd.conf
sed -i "s|^DocumentRoot .*|DocumentRoot \"$SITE/public\"|" /etc/httpd/conf/httpd.conf
rm -f /etc/httpd/conf.d/welcome.conf
cat > /etc/httpd/conf.d/erpnext.conf <<CONF
ServerName localhost
AddHandler cgi-script .cgi .xml .py
<Directory "$SITE/public">
    Options -Indexes +FollowSymLinks +ExecCGI
    DirectoryIndex web.py
    RewriteEngine on
    RewriteCond %{REQUEST_FILENAME} !-f
    RewriteCond %{REQUEST_FILENAME} !-d
    RewriteRule ^([^/]*)$ web.py?page=\$1 [L]
    AllowOverride all
    Order Allow,Deny
    Allow from all
</Directory>
CONF

# 6. MySQL: data in the state folder, no network, socket only.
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

# 7. A fresh database from ERPNext's master.sql.gz, with the 2012 installer.
#    (wnf.py --install asks for the MySQL root password on a terminal;
#    this calls the same Installer with the password given.)
rm -rf $STATE $PRISTINE
mkdir -p $STATE /var/lib/mysql
chown mysql:mysql $STATE /var/lib/mysql
mysql_install_db --user=mysql --datadir=$STATE/mysql
mysqld_safe &
while [ ! -S /var/lib/mysql/mysql.sock ]; do sleep 1; done
mysqladmin -u root password root

gunzip -c $SITE/app/master.sql.gz > /tmp/master.sql
cd $SITE
python -c "import sys; sys.path += ['.', 'lib', 'app']; from webnotes.install_lib.install import Installer; Installer('root', 'root').import_from_db('erpnext', source_path='/tmp/master.sql', verbose=1)"
rm /tmp/master.sql

# master.sql is older than the code (no tabProfile.email_signature, for one),
# so do what the 2012 README's update step does: run the pending patches and
# sync every table with the code's DocType definitions.
python lib/wnf.py --patch_sync

# 8. The shop every year opens on: Chronos Trading Co. (seed/2012.sql,
#    copied to /museum/seed.sql by the runner).
mysql -u root -proot erpnext < /museum/seed.sql

# 9. Bundle JS and CSS, and render the website pages. This reads the
#    database, so it comes after the install.
cd $SITE
python lib/wnf.py --build
chown -R apache:apache $SITE

mysqladmin -u root -proot shutdown
while [ -S /var/lib/mysql/mysql.sock ]; do sleep 1; done

# 10. Keep a clean copy. Reset is: replace state with pristine.
cp -a $STATE $PRISTINE
