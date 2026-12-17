#!/usr/bin/env bash

set -e

. temp/secrets.sh
. scripts/tools.sh
. scripts/mirror.sh

mirror::resolve

tools::install::helmfile
tools::install::helm
tools::install::kind

helmfile sync --track-mode kubedog --track-failed-logs
