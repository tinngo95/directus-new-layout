$env:NODE_ENV = 'development'
$env:SERVE_APP = 'true'

cd api
node "D:\Long\directus-long\directus\node_modules\.pnpm\tsx@4.20.6\node_modules\tsx\dist\cli.mjs" src/start.ts
