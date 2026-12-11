#!/bin/sh
# Put Ubuntu's own mutter packages back. Run with: sudo sh rollback.sh
V=50.1-0ubuntu2.6
apt-get install --allow-downgrades -y \
  libmutter-18-0=$V mutter-common=$V mutter-common-bin=$V gir1.2-mutter-18=$V &&
echo "Done. Restart the computer with: sudo reboot"
