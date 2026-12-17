#!/bin/sh
# Validate quality_scale.yaml with hassfest's rules for core integrations.
#
# hassfest skips quality_scale.yaml for custom integrations, so the
# integration is copied into the Home Assistant source tree of the hassfest
# image, where every rule and its code checks apply.
set -eu
manifest=$(ls custom_components/*/manifest.json)
domain=$(basename "$(dirname "$manifest")")
exec docker run --rm \
    -v "$PWD/custom_components/$domain:/integration:ro" \
    --entrypoint sh ghcr.io/home-assistant/hassfest:latest -c "
        cd /usr/src/homeassistant &&
        cp -r /integration homeassistant/components/$domain &&
        echo 'homeassistant.components.$domain.*' > .strict-typing &&
        python3 -m script.hassfest --action validate -p quality_scale \
            --integration-path homeassistant/components/$domain"
