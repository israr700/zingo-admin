# Zingo Admin — Operations console (Flutter UI/UX demo) — Developed by Israr

Admin app for the Zingo food delivery system, UI/UX only (backend not connected).
Animated splash (orbiting module icons, growing chart), secure login + SSO,
6-digit 2-step verification, unique MORPH CAPSULE bottom bar (active tab grows
into a lime pill with a sliding glow spark + badges), overview dashboard (live
system banner, KPI cards, revenue line chart vs previous period, order status
donut, quick actions, live fleet map, live orders, top restaurants, surge
control), orders (live new orders arrive, search, status filters, CSV export,
order detail: timeline, accept, assign nearest rider, picked up, delivered,
cancel, refund sheet, moving map, contacts, bill + commission), fleet (live map
with heat zones, zone demand, riders list + filters, rider detail with block /
unblock, rider applications with document preview + approve / reject),
partners (restaurant join requests, restaurants, restaurant detail with open
switch + commission slider, add restaurant, customers + detail, block, credit),
more (promotions + new coupon, finance + payouts release, broadcast push with
live preview, support tickets + reply macros + resolve, reports, zones & fees
with surge / maintenance mode, admin team, audit log, notifications, global
search, about, sign out).

## UPDATE to v1.1 (Termux) — new fonts, real map, fixed scooter, smooth transitions
    cd ~ && rm -rf ~/.za && mkdir -p ~/.za && unzip -o "$(ls -t ~/storage/downloads/Zingo_Admin*.zip | head -1)" -d ~/.za && mkdir -p ~/zingo-admin && cd ~/zingo-admin && rm -rf lib assets tools .github pubspec.yaml && cp -r ~/.za/zingo_admin/. . && git config --global http.postBuffer 524288000 && ( [ -d .git ] || ( git init -b main && gh repo create zingo-admin --public --source=. ) ) ; git add -A && git commit -m "v1.1 international redesign" && git push -u origin main

Then build + download:
    cd ~/zingo-admin && sleep 8; R=$(gh run list -L 1 --json databaseId -q '.[0].databaseId') && gh run watch $R --exit-status && rm -rf ~/storage/downloads/zingo_admin_apk && gh run download $R -n app-apk -D ~/storage/downloads/zingo_admin_apk

## First time (Termux)
    cd ~ && rm -rf ~/zingo-admin ~/.za && mkdir -p ~/.za
    Z=$(ls -t ~/storage/downloads/Zingo_Admin*.zip | head -1) && unzip -o "$Z" -d ~/.za
    cp -r ~/.za/zingo_admin ~/zingo-admin && cd ~/zingo-admin
    git init -b main && git add -A && git commit -m "Zingo admin v1"
    gh repo create zingo-admin --public --source=. --push

## Build + download APK
    cd ~/zingo-admin && sleep 8; R=$(gh run list -L 1 --json databaseId -q '.[0].databaseId') && gh run watch $R --exit-status && rm -rf ~/storage/downloads/zingo_admin_apk && gh run download $R -n app-apk -D ~/storage/downloads/zingo_admin_apk

APK: Download/zingo_admin_apk/app-release.apk

## If the build fails (error lines)
    cd ~/zingo-admin && gh run view $(gh run list -L 1 --json databaseId -q '.[0].databaseId') --log-failed | grep -i "error" | head -30
