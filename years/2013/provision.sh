#!/bin/sh
# 2013: ERPNext v3 on wnframework, now a WSGI app (Werkzeug) served by
# gunicorn. CGI is gone. Python 2.7 is required, cron runs the scheduler.
# Runs as root inside the CentOS 6 root filesystem, once, at build time.
set -e

PORT=${MUSEUM_PORT:-9013}
FRAPPE=v3.4.2
ERPNEXT=v3.4.3
SITE=/var/www/erpnext
STATE=/var/lib/museum/state
PRISTINE=/var/lib/museum/pristine

# 1. CentOS 6 is end of life: point yum at the archive. The installer
#    needs Python 2.7, which CentOS 6 had through Software Collections.
cat > /etc/yum.repos.d/CentOS-Base.repo <<REPO
[base]
name=CentOS-6.10 - Base (vault)
baseurl=http://vault.centos.org/6.10/os/x86_64/
gpgcheck=0
[updates]
name=CentOS-6.10 - Updates (vault)
baseurl=http://vault.centos.org/6.10/updates/x86_64/
gpgcheck=0
[scl-rh]
name=CentOS-6.10 - Software Collections (vault)
baseurl=https://vault.centos.org/6.10/sclo/x86_64/rh/
gpgcheck=0
REPO

# What install_erpnext.py installs with yum, plus Python 2.7.
yum -y install python27-python python27-python-devel python27-python-setuptools python27-MySQL-python \
    gcc mysql mysql-server mysql-devel memcached cronie patch
. /opt/rh/python27/enable

# 2. pip, then the installer's Python modules, pinned to 2013 (requirements.txt).
curl -sSL https://bootstrap.pypa.io/pip/2.7/get-pip.py | python
pip install -r /museum/requirements.txt

# 3. The code: wnframework in lib/, ERPNext in app/, as install_erpnext.py
#    lays them out, plus the folders it makes.
rm -rf $SITE
mkdir -p $SITE/lib $SITE/app $SITE/public/files $SITE/public/backups $SITE/logs
curl -sSL https://codeload.github.com/frappe/frappe/tar.gz/$FRAPPE | tar xz -C $SITE/lib --strip-components=1
curl -sSL https://codeload.github.com/frappe/erpnext/tar.gz/$ERPNEXT | tar xz -C $SITE/app --strip-components=1

# Labelled fixes to the period code, each explained at the top of its file.
for p in /museum/patches/*.patch; do
    patch -p1 -d $SITE/lib < $p
done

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

rm -rf $STATE $PRISTINE
mkdir -p $STATE /var/lib/mysql
chown mysql:mysql $STATE /var/lib/mysql
mysql_install_db --user=mysql --datadir=$STATE/mysql
mysqld_safe &
while [ ! -S /var/lib/mysql/mysql.sock ]; do sleep 1; done
mysqladmin -u root password root

# 5. Install, as install_erpnext.py does: wnf.install writes conf.py,
#    builds the database from the code, and bundles the JS and CSS.
memcached -d -u memcached -l 127.0.0.1 -p 9113 -m 64
cd $SITE
python -c "import sys; sys.path = ['.', 'lib', 'app'] + sys.path; import wnf; wnf.install('erpnext', root_password='root')"

# 6. The shop every year opens on: Chronos Trading Co. (seed/2013.py,
#    copied to /museum/seed.py by the runner). It runs 2013's setup wizard
#    and saves documents with 2013's own code.
python /museum/seed.py

# 7. The scheduler, as install_erpnext.py sets it up: cron every 3 minutes.
cat > /etc/cron.d/erpnext <<CRON
*/3 * * * * root cd $SITE && /opt/rh/python27/root/usr/bin/python lib/wnf.py --run_scheduler >> $SITE/logs/scheduler.log 2>&1
CRON

mysqladmin -u root -proot shutdown
while [ -S /var/lib/mysql/mysql.sock ]; do sleep 1; done
pkill -f "memcached .*-p 9113" || true   # only this year's: years share a process table

# 8. Keep a clean copy. Reset is: replace state with pristine.
cp -a $STATE $PRISTINE
