#!/bin/sh
# The bar's stay button. Turns the 2 hour idle step off or on.
# Lock and screen-off keep their own timers.
set -eu

enabled=$(noctalia msg config-get idle.behavior.hibernate.enabled)
if [ "$enabled" = true ]; then
  noctalia msg config-set idle.behavior.hibernate.enabled false
  noctalia msg config-set widget.stay.glyph '"bed-off"'
  noctalia msg config-set widget.stay.tooltip '"Hibernate is off"'
  noctalia msg osd-show bed-off "Hibernate is off"
else
  noctalia msg config-set idle.behavior.hibernate.enabled true
  noctalia msg config-set widget.stay.glyph '"bed"'
  noctalia msg config-set widget.stay.tooltip '"Hibernates after 2 hours"'
  noctalia msg osd-show bed "Hibernates after 2 hours"
fi
