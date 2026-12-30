#!/usr/bin/env bash
set -eu
node_modules/.bin/esbuild web.jsx --bundle --minify --loader:.css=text --loader:.png=dataurl --legal-comments=inline --outfile=assets/app.js
cat node_modules/{react,react-dom,scheduler,lucide-react}/LICENSE >assets/Web-LICENSE.txt
