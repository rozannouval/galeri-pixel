(()=>{var gc=Object.create;var Cs=Object.defineProperty;var Lc=Object.getOwnPropertyDescriptor;var xc=Object.getOwnPropertyNames;var Ic=Object.getPrototypeOf,Cc=Object.prototype.hasOwnProperty;var Fa=(e,a)=>()=>(a||e((a={exports:{}}).exports,a),a.exports);var yc=(e,a,t,r)=>{if(a&&typeof a=="object"||typeof a=="function")for(let o of xc(a))!Cc.call(e,o)&&o!==t&&Cs(e,o,{get:()=>a[o],enumerable:!(r=Lc(a,o))||r.enumerable});return e};var co=(e,a,t)=>(t=e!=null?gc(Ic(e)):{},yc(a||!e||!e.__esModule?Cs(t,"default",{value:e,enumerable:!0}):t,e));var Ts=Fa(E=>{"use strict";/**
 * @license React
 * react.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */var Ut=Symbol.for("react.element"),vc=Symbol.for("react.portal"),Sc=Symbol.for("react.fragment"),wc=Symbol.for("react.strict_mode"),kc=Symbol.for("react.profiler"),Pc=Symbol.for("react.provider"),Mc=Symbol.for("react.context"),Ac=Symbol.for("react.forward_ref"),Dc=Symbol.for("react.suspense"),Fc=Symbol.for("react.memo"),Bc=Symbol.for("react.lazy"),ys=Symbol.iterator;function Tc(e){return e===null||typeof e!="object"?null:(e=ys&&e[ys]||e["@@iterator"],typeof e=="function"?e:null)}var ws={isMounted:function(){return!1},enqueueForceUpdate:function(){},enqueueReplaceState:function(){},enqueueSetState:function(){}},ks=Object.assign,Ps={};function Qa(e,a,t){this.props=e,this.context=a,this.refs=Ps,this.updater=t||ws}Qa.prototype.isReactComponent={};Qa.prototype.setState=function(e,a){if(typeof e!="object"&&typeof e!="function"&&e!=null)throw Error("setState(...): takes an object of state variables to update or a function which returns an object of state variables.");this.updater.enqueueSetState(this,e,a,"setState")};Qa.prototype.forceUpdate=function(e){this.updater.enqueueForceUpdate(this,e,"forceUpdate")};function Ms(){}Ms.prototype=Qa.prototype;function Gl(e,a,t){this.props=e,this.context=a,this.refs=Ps,this.updater=t||ws}var bl=Gl.prototype=new Ms;bl.constructor=Gl;ks(bl,Qa.prototype);bl.isPureReactComponent=!0;var vs=Array.isArray,As=Object.prototype.hasOwnProperty,jl={current:null},Ds={key:!0,ref:!0,__self:!0,__source:!0};function Fs(e,a,t){var r,o={},l=null,u=null;if(a!=null)for(r in a.ref!==void 0&&(u=a.ref),a.key!==void 0&&(l=""+a.key),a)As.call(a,r)&&!Ds.hasOwnProperty(r)&&(o[r]=a[r]);var n=arguments.length-2;if(n===1)o.children=t;else if(1<n){for(var s=Array(n),f=0;f<n;f++)s[f]=arguments[f+2];o.children=s}if(e&&e.defaultProps)for(r in n=e.defaultProps,n)o[r]===void 0&&(o[r]=n[r]);return{$$typeof:Ut,type:e,key:l,ref:u,props:o,_owner:jl.current}}function Ec(e,a){return{$$typeof:Ut,type:e.type,key:a,ref:e.ref,props:e.props,_owner:e._owner}}function Xl(e){return typeof e=="object"&&e!==null&&e.$$typeof===Ut}function Rc(e){var a={"=":"=0",":":"=2"};return"$"+e.replace(/[=:]/g,function(t){return a[t]})}var Ss=/\/+/g;function Wl(e,a){return typeof e=="object"&&e!==null&&e.key!=null?Rc(""+e.key):a.toString(36)}function mo(e,a,t,r,o){var l=typeof e;(l==="undefined"||l==="boolean")&&(e=null);var u=!1;if(e===null)u=!0;else switch(l){case"string":case"number":u=!0;break;case"object":switch(e.$$typeof){case Ut:case vc:u=!0}}if(u)return u=e,o=o(u),e=r===""?"."+Wl(u,0):r,vs(o)?(t="",e!=null&&(t=e.replace(Ss,"$&/")+"/"),mo(o,a,t,"",function(f){return f})):o!=null&&(Xl(o)&&(o=Ec(o,t+(!o.key||u&&u.key===o.key?"":(""+o.key).replace(Ss,"$&/")+"/")+e)),a.push(o)),1;if(u=0,r=r===""?".":r+":",vs(e))for(var n=0;n<e.length;n++){l=e[n];var s=r+Wl(l,n);u+=mo(l,a,t,s,o)}else if(s=Tc(e),typeof s=="function")for(e=s.call(e),n=0;!(l=e.next()).done;)l=l.value,s=r+Wl(l,n++),u+=mo(l,a,t,s,o);else if(l==="object")throw a=String(e),Error("Objects are not valid as a React child (found: "+(a==="[object Object]"?"object with keys {"+Object.keys(e).join(", ")+"}":a)+"). If you meant to render a collection of children, use an array instead.");return u}function po(e,a,t){if(e==null)return e;var r=[],o=0;return mo(e,r,"","",function(l){return a.call(t,l,o++)}),r}function Oc(e){if(e._status===-1){var a=e._result;a=a(),a.then(function(t){(e._status===0||e._status===-1)&&(e._status=1,e._result=t)},function(t){(e._status===0||e._status===-1)&&(e._status=2,e._result=t)}),e._status===-1&&(e._status=0,e._result=a)}if(e._status===1)return e._result.default;throw e._result}var ie={current:null},ho={transition:null},Uc={ReactCurrentDispatcher:ie,ReactCurrentBatchConfig:ho,ReactCurrentOwner:jl};function Bs(){throw Error("act(...) is not supported in production builds of React.")}E.Children={map:po,forEach:function(e,a,t){po(e,function(){a.apply(this,arguments)},t)},count:function(e){var a=0;return po(e,function(){a++}),a},toArray:function(e){return po(e,function(a){return a})||[]},only:function(e){if(!Xl(e))throw Error("React.Children.only expected to receive a single React element child.");return e}};E.Component=Qa;E.Fragment=Sc;E.Profiler=kc;E.PureComponent=Gl;E.StrictMode=wc;E.Suspense=Dc;E.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED=Uc;E.act=Bs;E.cloneElement=function(e,a,t){if(e==null)throw Error("React.cloneElement(...): The argument must be a React element, but you passed "+e+".");var r=ks({},e.props),o=e.key,l=e.ref,u=e._owner;if(a!=null){if(a.ref!==void 0&&(l=a.ref,u=jl.current),a.key!==void 0&&(o=""+a.key),e.type&&e.type.defaultProps)var n=e.type.defaultProps;for(s in a)As.call(a,s)&&!Ds.hasOwnProperty(s)&&(r[s]=a[s]===void 0&&n!==void 0?n[s]:a[s])}var s=arguments.length-2;if(s===1)r.children=t;else if(1<s){n=Array(s);for(var f=0;f<s;f++)n[f]=arguments[f+2];r.children=n}return{$$typeof:Ut,type:e.type,key:o,ref:l,props:r,_owner:u}};E.createContext=function(e){return e={$$typeof:Mc,_currentValue:e,_currentValue2:e,_threadCount:0,Provider:null,Consumer:null,_defaultValue:null,_globalName:null},e.Provider={$$typeof:Pc,_context:e},e.Consumer=e};E.createElement=Fs;E.createFactory=function(e){var a=Fs.bind(null,e);return a.type=e,a};E.createRef=function(){return{current:null}};E.forwardRef=function(e){return{$$typeof:Ac,render:e}};E.isValidElement=Xl;E.lazy=function(e){return{$$typeof:Bc,_payload:{_status:-1,_result:e},_init:Oc}};E.memo=function(e,a){return{$$typeof:Fc,type:e,compare:a===void 0?null:a}};E.startTransition=function(e){var a=ho.transition;ho.transition={};try{e()}finally{ho.transition=a}};E.unstable_act=Bs;E.useCallback=function(e,a){return ie.current.useCallback(e,a)};E.useContext=function(e){return ie.current.useContext(e)};E.useDebugValue=function(){};E.useDeferredValue=function(e){return ie.current.useDeferredValue(e)};E.useEffect=function(e,a){return ie.current.useEffect(e,a)};E.useId=function(){return ie.current.useId()};E.useImperativeHandle=function(e,a,t){return ie.current.useImperativeHandle(e,a,t)};E.useInsertionEffect=function(e,a){return ie.current.useInsertionEffect(e,a)};E.useLayoutEffect=function(e,a){return ie.current.useLayoutEffect(e,a)};E.useMemo=function(e,a){return ie.current.useMemo(e,a)};E.useReducer=function(e,a,t){return ie.current.useReducer(e,a,t)};E.useRef=function(e){return ie.current.useRef(e)};E.useState=function(e){return ie.current.useState(e)};E.useSyncExternalStore=function(e,a,t){return ie.current.useSyncExternalStore(e,a,t)};E.useTransition=function(){return ie.current.useTransition()};E.version="18.3.1"});var zt=Fa((bm,Es)=>{"use strict";Es.exports=Ts()});var Ws=Fa(q=>{"use strict";/**
 * @license React
 * scheduler.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */function Zl(e,a){var t=e.length;e.push(a);e:for(;0<t;){var r=t-1>>>1,o=e[r];if(0<go(o,a))e[r]=a,e[t]=o,t=r;else break e}}function Oe(e){return e.length===0?null:e[0]}function xo(e){if(e.length===0)return null;var a=e[0],t=e.pop();if(t!==a){e[0]=t;e:for(var r=0,o=e.length,l=o>>>1;r<l;){var u=2*(r+1)-1,n=e[u],s=u+1,f=e[s];if(0>go(n,t))s<o&&0>go(f,n)?(e[r]=f,e[s]=t,r=s):(e[r]=n,e[u]=t,r=u);else if(s<o&&0>go(f,t))e[r]=f,e[s]=t,r=s;else break e}}return a}function go(e,a){var t=e.sortIndex-a.sortIndex;return t!==0?t:e.id-a.id}typeof performance=="object"&&typeof performance.now=="function"?(Rs=performance,q.unstable_now=function(){return Rs.now()}):(Kl=Date,Os=Kl.now(),q.unstable_now=function(){return Kl.now()-Os});var Rs,Kl,Os,We=[],sa=[],zc=1,Me=null,le=3,Io=!1,Ba=!1,Ht=!1,qs=typeof setTimeout=="function"?setTimeout:null,Hs=typeof clearTimeout=="function"?clearTimeout:null,Us=typeof setImmediate<"u"?setImmediate:null;typeof navigator<"u"&&navigator.scheduling!==void 0&&navigator.scheduling.isInputPending!==void 0&&navigator.scheduling.isInputPending.bind(navigator.scheduling);function Yl(e){for(var a=Oe(sa);a!==null;){if(a.callback===null)xo(sa);else if(a.startTime<=e)xo(sa),a.sortIndex=a.expirationTime,Zl(We,a);else break;a=Oe(sa)}}function Jl(e){if(Ht=!1,Yl(e),!Ba)if(Oe(We)!==null)Ba=!0,au(eu);else{var a=Oe(sa);a!==null&&tu(Jl,a.startTime-e)}}function eu(e,a){Ba=!1,Ht&&(Ht=!1,Hs(Nt),Nt=-1),Io=!0;var t=le;try{for(Yl(a),Me=Oe(We);Me!==null&&(!(Me.expirationTime>a)||e&&!Vs());){var r=Me.callback;if(typeof r=="function"){Me.callback=null,le=Me.priorityLevel;var o=r(Me.expirationTime<=a);a=q.unstable_now(),typeof o=="function"?Me.callback=o:Me===Oe(We)&&xo(We),Yl(a)}else xo(We);Me=Oe(We)}if(Me!==null)var l=!0;else{var u=Oe(sa);u!==null&&tu(Jl,u.startTime-a),l=!1}return l}finally{Me=null,le=t,Io=!1}}var Co=!1,Lo=null,Nt=-1,Ns=5,_s=-1;function Vs(){return!(q.unstable_now()-_s<Ns)}function Ql(){if(Lo!==null){var e=q.unstable_now();_s=e;var a=!0;try{a=Lo(!0,e)}finally{a?qt():(Co=!1,Lo=null)}}else Co=!1}var qt;typeof Us=="function"?qt=function(){Us(Ql)}:typeof MessageChannel<"u"?($l=new MessageChannel,zs=$l.port2,$l.port1.onmessage=Ql,qt=function(){zs.postMessage(null)}):qt=function(){qs(Ql,0)};var $l,zs;function au(e){Lo=e,Co||(Co=!0,qt())}function tu(e,a){Nt=qs(function(){e(q.unstable_now())},a)}q.unstable_IdlePriority=5;q.unstable_ImmediatePriority=1;q.unstable_LowPriority=4;q.unstable_NormalPriority=3;q.unstable_Profiling=null;q.unstable_UserBlockingPriority=2;q.unstable_cancelCallback=function(e){e.callback=null};q.unstable_continueExecution=function(){Ba||Io||(Ba=!0,au(eu))};q.unstable_forceFrameRate=function(e){0>e||125<e?console.error("forceFrameRate takes a positive int between 0 and 125, forcing frame rates higher than 125 fps is not supported"):Ns=0<e?Math.floor(1e3/e):5};q.unstable_getCurrentPriorityLevel=function(){return le};q.unstable_getFirstCallbackNode=function(){return Oe(We)};q.unstable_next=function(e){switch(le){case 1:case 2:case 3:var a=3;break;default:a=le}var t=le;le=a;try{return e()}finally{le=t}};q.unstable_pauseExecution=function(){};q.unstable_requestPaint=function(){};q.unstable_runWithPriority=function(e,a){switch(e){case 1:case 2:case 3:case 4:case 5:break;default:e=3}var t=le;le=e;try{return a()}finally{le=t}};q.unstable_scheduleCallback=function(e,a,t){var r=q.unstable_now();switch(typeof t=="object"&&t!==null?(t=t.delay,t=typeof t=="number"&&0<t?r+t:r):t=r,e){case 1:var o=-1;break;case 2:o=250;break;case 5:o=1073741823;break;case 4:o=1e4;break;default:o=5e3}return o=t+o,e={id:zc++,callback:a,priorityLevel:e,startTime:t,expirationTime:o,sortIndex:-1},t>r?(e.sortIndex=t,Zl(sa,e),Oe(We)===null&&e===Oe(sa)&&(Ht?(Hs(Nt),Nt=-1):Ht=!0,tu(Jl,t-r))):(e.sortIndex=o,Zl(We,e),Ba||Io||(Ba=!0,au(eu))),e};q.unstable_shouldYield=Vs;q.unstable_wrapCallback=function(e){var a=le;return function(){var t=le;le=a;try{return e.apply(this,arguments)}finally{le=t}}}});var bs=Fa((Xm,Gs)=>{"use strict";Gs.exports=Ws()});var $f=Fa(we=>{"use strict";/**
 * @license React
 * react-dom.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */var qc=zt(),ve=bs();function I(e){for(var a="https://reactjs.org/docs/error-decoder.html?invariant="+e,t=1;t<arguments.length;t++)a+="&args[]="+encodeURIComponent(arguments[t]);return"Minified React error #"+e+"; visit "+a+" for the full message or use the non-minified dev environment for full errors and additional helpful warnings."}var Yd=new Set,sr={};function Ga(e,a){gt(e,a),gt(e+"Capture",a)}function gt(e,a){for(sr[e]=a,e=0;e<a.length;e++)Yd.add(a[e])}var ea=!(typeof window>"u"||typeof window.document>"u"||typeof window.document.createElement>"u"),ku=Object.prototype.hasOwnProperty,Hc=/^[:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD][:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD\-.0-9\u00B7\u0300-\u036F\u203F-\u2040]*$/,js={},Xs={};function Nc(e){return ku.call(Xs,e)?!0:ku.call(js,e)?!1:Hc.test(e)?Xs[e]=!0:(js[e]=!0,!1)}function _c(e,a,t,r){if(t!==null&&t.type===0)return!1;switch(typeof a){case"function":case"symbol":return!0;case"boolean":return r?!1:t!==null?!t.acceptsBooleans:(e=e.toLowerCase().slice(0,5),e!=="data-"&&e!=="aria-");default:return!1}}function Vc(e,a,t,r){if(a===null||typeof a>"u"||_c(e,a,t,r))return!0;if(r)return!1;if(t!==null)switch(t.type){case 3:return!a;case 4:return a===!1;case 5:return isNaN(a);case 6:return isNaN(a)||1>a}return!1}function pe(e,a,t,r,o,l,u){this.acceptsBooleans=a===2||a===3||a===4,this.attributeName=r,this.attributeNamespace=o,this.mustUseProperty=t,this.propertyName=e,this.type=a,this.sanitizeURL=l,this.removeEmptyString=u}var oe={};"children dangerouslySetInnerHTML defaultValue defaultChecked innerHTML suppressContentEditableWarning suppressHydrationWarning style".split(" ").forEach(function(e){oe[e]=new pe(e,0,!1,e,null,!1,!1)});[["acceptCharset","accept-charset"],["className","class"],["htmlFor","for"],["httpEquiv","http-equiv"]].forEach(function(e){var a=e[0];oe[a]=new pe(a,1,!1,e[1],null,!1,!1)});["contentEditable","draggable","spellCheck","value"].forEach(function(e){oe[e]=new pe(e,2,!1,e.toLowerCase(),null,!1,!1)});["autoReverse","externalResourcesRequired","focusable","preserveAlpha"].forEach(function(e){oe[e]=new pe(e,2,!1,e,null,!1,!1)});"allowFullScreen async autoFocus autoPlay controls default defer disabled disablePictureInPicture disableRemotePlayback formNoValidate hidden loop noModule noValidate open playsInline readOnly required reversed scoped seamless itemScope".split(" ").forEach(function(e){oe[e]=new pe(e,3,!1,e.toLowerCase(),null,!1,!1)});["checked","multiple","muted","selected"].forEach(function(e){oe[e]=new pe(e,3,!0,e,null,!1,!1)});["capture","download"].forEach(function(e){oe[e]=new pe(e,4,!1,e,null,!1,!1)});["cols","rows","size","span"].forEach(function(e){oe[e]=new pe(e,6,!1,e,null,!1,!1)});["rowSpan","start"].forEach(function(e){oe[e]=new pe(e,5,!1,e.toLowerCase(),null,!1,!1)});var xn=/[\-:]([a-z])/g;function In(e){return e[1].toUpperCase()}"accent-height alignment-baseline arabic-form baseline-shift cap-height clip-path clip-rule color-interpolation color-interpolation-filters color-profile color-rendering dominant-baseline enable-background fill-opacity fill-rule flood-color flood-opacity font-family font-size font-size-adjust font-stretch font-style font-variant font-weight glyph-name glyph-orientation-horizontal glyph-orientation-vertical horiz-adv-x horiz-origin-x image-rendering letter-spacing lighting-color marker-end marker-mid marker-start overline-position overline-thickness paint-order panose-1 pointer-events rendering-intent shape-rendering stop-color stop-opacity strikethrough-position strikethrough-thickness stroke-dasharray stroke-dashoffset stroke-linecap stroke-linejoin stroke-miterlimit stroke-opacity stroke-width text-anchor text-decoration text-rendering underline-position underline-thickness unicode-bidi unicode-range units-per-em v-alphabetic v-hanging v-ideographic v-mathematical vector-effect vert-adv-y vert-origin-x vert-origin-y word-spacing writing-mode xmlns:xlink x-height".split(" ").forEach(function(e){var a=e.replace(xn,In);oe[a]=new pe(a,1,!1,e,null,!1,!1)});"xlink:actuate xlink:arcrole xlink:role xlink:show xlink:title xlink:type".split(" ").forEach(function(e){var a=e.replace(xn,In);oe[a]=new pe(a,1,!1,e,"http://www.w3.org/1999/xlink",!1,!1)});["xml:base","xml:lang","xml:space"].forEach(function(e){var a=e.replace(xn,In);oe[a]=new pe(a,1,!1,e,"http://www.w3.org/XML/1998/namespace",!1,!1)});["tabIndex","crossOrigin"].forEach(function(e){oe[e]=new pe(e,1,!1,e.toLowerCase(),null,!1,!1)});oe.xlinkHref=new pe("xlinkHref",1,!1,"xlink:href","http://www.w3.org/1999/xlink",!0,!1);["src","href","action","formAction"].forEach(function(e){oe[e]=new pe(e,1,!1,e.toLowerCase(),null,!0,!0)});function Cn(e,a,t,r){var o=oe.hasOwnProperty(a)?oe[a]:null;(o!==null?o.type!==0:r||!(2<a.length)||a[0]!=="o"&&a[0]!=="O"||a[1]!=="n"&&a[1]!=="N")&&(Vc(a,t,o,r)&&(t=null),r||o===null?Nc(a)&&(t===null?e.removeAttribute(a):e.setAttribute(a,""+t)):o.mustUseProperty?e[o.propertyName]=t===null?o.type===3?!1:"":t:(a=o.attributeName,r=o.attributeNamespace,t===null?e.removeAttribute(a):(o=o.type,t=o===3||o===4&&t===!0?"":""+t,r?e.setAttributeNS(r,a,t):e.setAttribute(a,t))))}var oa=qc.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED,yo=Symbol.for("react.element"),Ya=Symbol.for("react.portal"),Ja=Symbol.for("react.fragment"),yn=Symbol.for("react.strict_mode"),Pu=Symbol.for("react.profiler"),Jd=Symbol.for("react.provider"),ei=Symbol.for("react.context"),vn=Symbol.for("react.forward_ref"),Mu=Symbol.for("react.suspense"),Au=Symbol.for("react.suspense_list"),Sn=Symbol.for("react.memo"),ia=Symbol.for("react.lazy");Symbol.for("react.scope");Symbol.for("react.debug_trace_mode");var ai=Symbol.for("react.offscreen");Symbol.for("react.legacy_hidden");Symbol.for("react.cache");Symbol.for("react.tracing_marker");var Ks=Symbol.iterator;function _t(e){return e===null||typeof e!="object"?null:(e=Ks&&e[Ks]||e["@@iterator"],typeof e=="function"?e:null)}var b=Object.assign,ru;function Qt(e){if(ru===void 0)try{throw Error()}catch(t){var a=t.stack.trim().match(/\n( *(at )?)/);ru=a&&a[1]||""}return`
`+ru+e}var ou=!1;function lu(e,a){if(!e||ou)return"";ou=!0;var t=Error.prepareStackTrace;Error.prepareStackTrace=void 0;try{if(a)if(a=function(){throw Error()},Object.defineProperty(a.prototype,"props",{set:function(){throw Error()}}),typeof Reflect=="object"&&Reflect.construct){try{Reflect.construct(a,[])}catch(f){var r=f}Reflect.construct(e,[],a)}else{try{a.call()}catch(f){r=f}e.call(a.prototype)}else{try{throw Error()}catch(f){r=f}e()}}catch(f){if(f&&r&&typeof f.stack=="string"){for(var o=f.stack.split(`
`),l=r.stack.split(`
`),u=o.length-1,n=l.length-1;1<=u&&0<=n&&o[u]!==l[n];)n--;for(;1<=u&&0<=n;u--,n--)if(o[u]!==l[n]){if(u!==1||n!==1)do if(u--,n--,0>n||o[u]!==l[n]){var s=`
`+o[u].replace(" at new "," at ");return e.displayName&&s.includes("<anonymous>")&&(s=s.replace("<anonymous>",e.displayName)),s}while(1<=u&&0<=n);break}}}finally{ou=!1,Error.prepareStackTrace=t}return(e=e?e.displayName||e.name:"")?Qt(e):""}function Wc(e){switch(e.tag){case 5:return Qt(e.type);case 16:return Qt("Lazy");case 13:return Qt("Suspense");case 19:return Qt("SuspenseList");case 0:case 2:case 15:return e=lu(e.type,!1),e;case 11:return e=lu(e.type.render,!1),e;case 1:return e=lu(e.type,!0),e;default:return""}}function Du(e){if(e==null)return null;if(typeof e=="function")return e.displayName||e.name||null;if(typeof e=="string")return e;switch(e){case Ja:return"Fragment";case Ya:return"Portal";case Pu:return"Profiler";case yn:return"StrictMode";case Mu:return"Suspense";case Au:return"SuspenseList"}if(typeof e=="object")switch(e.$$typeof){case ei:return(e.displayName||"Context")+".Consumer";case Jd:return(e._context.displayName||"Context")+".Provider";case vn:var a=e.render;return e=e.displayName,e||(e=a.displayName||a.name||"",e=e!==""?"ForwardRef("+e+")":"ForwardRef"),e;case Sn:return a=e.displayName||null,a!==null?a:Du(e.type)||"Memo";case ia:a=e._payload,e=e._init;try{return Du(e(a))}catch{}}return null}function Gc(e){var a=e.type;switch(e.tag){case 24:return"Cache";case 9:return(a.displayName||"Context")+".Consumer";case 10:return(a._context.displayName||"Context")+".Provider";case 18:return"DehydratedFragment";case 11:return e=a.render,e=e.displayName||e.name||"",a.displayName||(e!==""?"ForwardRef("+e+")":"ForwardRef");case 7:return"Fragment";case 5:return a;case 4:return"Portal";case 3:return"Root";case 6:return"Text";case 16:return Du(a);case 8:return a===yn?"StrictMode":"Mode";case 22:return"Offscreen";case 12:return"Profiler";case 21:return"Scope";case 13:return"Suspense";case 19:return"SuspenseList";case 25:return"TracingMarker";case 1:case 0:case 17:case 2:case 14:case 15:if(typeof a=="function")return a.displayName||a.name||null;if(typeof a=="string")return a}return null}function wa(e){switch(typeof e){case"boolean":case"number":case"string":case"undefined":return e;case"object":return e;default:return""}}function ti(e){var a=e.type;return(e=e.nodeName)&&e.toLowerCase()==="input"&&(a==="checkbox"||a==="radio")}function bc(e){var a=ti(e)?"checked":"value",t=Object.getOwnPropertyDescriptor(e.constructor.prototype,a),r=""+e[a];if(!e.hasOwnProperty(a)&&typeof t<"u"&&typeof t.get=="function"&&typeof t.set=="function"){var o=t.get,l=t.set;return Object.defineProperty(e,a,{configurable:!0,get:function(){return o.call(this)},set:function(u){r=""+u,l.call(this,u)}}),Object.defineProperty(e,a,{enumerable:t.enumerable}),{getValue:function(){return r},setValue:function(u){r=""+u},stopTracking:function(){e._valueTracker=null,delete e[a]}}}}function vo(e){e._valueTracker||(e._valueTracker=bc(e))}function ri(e){if(!e)return!1;var a=e._valueTracker;if(!a)return!0;var t=a.getValue(),r="";return e&&(r=ti(e)?e.checked?"true":"false":e.value),e=r,e!==t?(a.setValue(e),!0):!1}function $o(e){if(e=e||(typeof document<"u"?document:void 0),typeof e>"u")return null;try{return e.activeElement||e.body}catch{return e.body}}function Fu(e,a){var t=a.checked;return b({},a,{defaultChecked:void 0,defaultValue:void 0,value:void 0,checked:t??e._wrapperState.initialChecked})}function Qs(e,a){var t=a.defaultValue==null?"":a.defaultValue,r=a.checked!=null?a.checked:a.defaultChecked;t=wa(a.value!=null?a.value:t),e._wrapperState={initialChecked:r,initialValue:t,controlled:a.type==="checkbox"||a.type==="radio"?a.checked!=null:a.value!=null}}function oi(e,a){a=a.checked,a!=null&&Cn(e,"checked",a,!1)}function Bu(e,a){oi(e,a);var t=wa(a.value),r=a.type;if(t!=null)r==="number"?(t===0&&e.value===""||e.value!=t)&&(e.value=""+t):e.value!==""+t&&(e.value=""+t);else if(r==="submit"||r==="reset"){e.removeAttribute("value");return}a.hasOwnProperty("value")?Tu(e,a.type,t):a.hasOwnProperty("defaultValue")&&Tu(e,a.type,wa(a.defaultValue)),a.checked==null&&a.defaultChecked!=null&&(e.defaultChecked=!!a.defaultChecked)}function $s(e,a,t){if(a.hasOwnProperty("value")||a.hasOwnProperty("defaultValue")){var r=a.type;if(!(r!=="submit"&&r!=="reset"||a.value!==void 0&&a.value!==null))return;a=""+e._wrapperState.initialValue,t||a===e.value||(e.value=a),e.defaultValue=a}t=e.name,t!==""&&(e.name=""),e.defaultChecked=!!e._wrapperState.initialChecked,t!==""&&(e.name=t)}function Tu(e,a,t){(a!=="number"||$o(e.ownerDocument)!==e)&&(t==null?e.defaultValue=""+e._wrapperState.initialValue:e.defaultValue!==""+t&&(e.defaultValue=""+t))}var $t=Array.isArray;function it(e,a,t,r){if(e=e.options,a){a={};for(var o=0;o<t.length;o++)a["$"+t[o]]=!0;for(t=0;t<e.length;t++)o=a.hasOwnProperty("$"+e[t].value),e[t].selected!==o&&(e[t].selected=o),o&&r&&(e[t].defaultSelected=!0)}else{for(t=""+wa(t),a=null,o=0;o<e.length;o++){if(e[o].value===t){e[o].selected=!0,r&&(e[o].defaultSelected=!0);return}a!==null||e[o].disabled||(a=e[o])}a!==null&&(a.selected=!0)}}function Eu(e,a){if(a.dangerouslySetInnerHTML!=null)throw Error(I(91));return b({},a,{value:void 0,defaultValue:void 0,children:""+e._wrapperState.initialValue})}function Zs(e,a){var t=a.value;if(t==null){if(t=a.children,a=a.defaultValue,t!=null){if(a!=null)throw Error(I(92));if($t(t)){if(1<t.length)throw Error(I(93));t=t[0]}a=t}a==null&&(a=""),t=a}e._wrapperState={initialValue:wa(t)}}function li(e,a){var t=wa(a.value),r=wa(a.defaultValue);t!=null&&(t=""+t,t!==e.value&&(e.value=t),a.defaultValue==null&&e.defaultValue!==t&&(e.defaultValue=t)),r!=null&&(e.defaultValue=""+r)}function Ys(e){var a=e.textContent;a===e._wrapperState.initialValue&&a!==""&&a!==null&&(e.value=a)}function ui(e){switch(e){case"svg":return"http://www.w3.org/2000/svg";case"math":return"http://www.w3.org/1998/Math/MathML";default:return"http://www.w3.org/1999/xhtml"}}function Ru(e,a){return e==null||e==="http://www.w3.org/1999/xhtml"?ui(a):e==="http://www.w3.org/2000/svg"&&a==="foreignObject"?"http://www.w3.org/1999/xhtml":e}var So,ni=(function(e){return typeof MSApp<"u"&&MSApp.execUnsafeLocalFunction?function(a,t,r,o){MSApp.execUnsafeLocalFunction(function(){return e(a,t,r,o)})}:e})(function(e,a){if(e.namespaceURI!=="http://www.w3.org/2000/svg"||"innerHTML"in e)e.innerHTML=a;else{for(So=So||document.createElement("div"),So.innerHTML="<svg>"+a.valueOf().toString()+"</svg>",a=So.firstChild;e.firstChild;)e.removeChild(e.firstChild);for(;a.firstChild;)e.appendChild(a.firstChild)}});function dr(e,a){if(a){var t=e.firstChild;if(t&&t===e.lastChild&&t.nodeType===3){t.nodeValue=a;return}}e.textContent=a}var Jt={animationIterationCount:!0,aspectRatio:!0,borderImageOutset:!0,borderImageSlice:!0,borderImageWidth:!0,boxFlex:!0,boxFlexGroup:!0,boxOrdinalGroup:!0,columnCount:!0,columns:!0,flex:!0,flexGrow:!0,flexPositive:!0,flexShrink:!0,flexNegative:!0,flexOrder:!0,gridArea:!0,gridRow:!0,gridRowEnd:!0,gridRowSpan:!0,gridRowStart:!0,gridColumn:!0,gridColumnEnd:!0,gridColumnSpan:!0,gridColumnStart:!0,fontWeight:!0,lineClamp:!0,lineHeight:!0,opacity:!0,order:!0,orphans:!0,tabSize:!0,widows:!0,zIndex:!0,zoom:!0,fillOpacity:!0,floodOpacity:!0,stopOpacity:!0,strokeDasharray:!0,strokeDashoffset:!0,strokeMiterlimit:!0,strokeOpacity:!0,strokeWidth:!0},jc=["Webkit","ms","Moz","O"];Object.keys(Jt).forEach(function(e){jc.forEach(function(a){a=a+e.charAt(0).toUpperCase()+e.substring(1),Jt[a]=Jt[e]})});function si(e,a,t){return a==null||typeof a=="boolean"||a===""?"":t||typeof a!="number"||a===0||Jt.hasOwnProperty(e)&&Jt[e]?(""+a).trim():a+"px"}function di(e,a){e=e.style;for(var t in a)if(a.hasOwnProperty(t)){var r=t.indexOf("--")===0,o=si(t,a[t],r);t==="float"&&(t="cssFloat"),r?e.setProperty(t,o):e[t]=o}}var Xc=b({menuitem:!0},{area:!0,base:!0,br:!0,col:!0,embed:!0,hr:!0,img:!0,input:!0,keygen:!0,link:!0,meta:!0,param:!0,source:!0,track:!0,wbr:!0});function Ou(e,a){if(a){if(Xc[e]&&(a.children!=null||a.dangerouslySetInnerHTML!=null))throw Error(I(137,e));if(a.dangerouslySetInnerHTML!=null){if(a.children!=null)throw Error(I(60));if(typeof a.dangerouslySetInnerHTML!="object"||!("__html"in a.dangerouslySetInnerHTML))throw Error(I(61))}if(a.style!=null&&typeof a.style!="object")throw Error(I(62))}}function Uu(e,a){if(e.indexOf("-")===-1)return typeof a.is=="string";switch(e){case"annotation-xml":case"color-profile":case"font-face":case"font-face-src":case"font-face-uri":case"font-face-format":case"font-face-name":case"missing-glyph":return!1;default:return!0}}var zu=null;function wn(e){return e=e.target||e.srcElement||window,e.correspondingUseElement&&(e=e.correspondingUseElement),e.nodeType===3?e.parentNode:e}var qu=null,ft=null,ct=null;function Js(e){if(e=Mr(e)){if(typeof qu!="function")throw Error(I(280));var a=e.stateNode;a&&(a=wl(a),qu(e.stateNode,e.type,a))}}function ii(e){ft?ct?ct.push(e):ct=[e]:ft=e}function fi(){if(ft){var e=ft,a=ct;if(ct=ft=null,Js(e),a)for(e=0;e<a.length;e++)Js(a[e])}}function ci(e,a){return e(a)}function pi(){}var uu=!1;function mi(e,a,t){if(uu)return e(a,t);uu=!0;try{return ci(e,a,t)}finally{uu=!1,(ft!==null||ct!==null)&&(pi(),fi())}}function ir(e,a){var t=e.stateNode;if(t===null)return null;var r=wl(t);if(r===null)return null;t=r[a];e:switch(a){case"onClick":case"onClickCapture":case"onDoubleClick":case"onDoubleClickCapture":case"onMouseDown":case"onMouseDownCapture":case"onMouseMove":case"onMouseMoveCapture":case"onMouseUp":case"onMouseUpCapture":case"onMouseEnter":(r=!r.disabled)||(e=e.type,r=!(e==="button"||e==="input"||e==="select"||e==="textarea")),e=!r;break e;default:e=!1}if(e)return null;if(t&&typeof t!="function")throw Error(I(231,a,typeof t));return t}var Hu=!1;if(ea)try{$a={},Object.defineProperty($a,"passive",{get:function(){Hu=!0}}),window.addEventListener("test",$a,$a),window.removeEventListener("test",$a,$a)}catch{Hu=!1}var $a;function Kc(e,a,t,r,o,l,u,n,s){var f=Array.prototype.slice.call(arguments,3);try{a.apply(t,f)}catch(h){this.onError(h)}}var er=!1,Zo=null,Yo=!1,Nu=null,Qc={onError:function(e){er=!0,Zo=e}};function $c(e,a,t,r,o,l,u,n,s){er=!1,Zo=null,Kc.apply(Qc,arguments)}function Zc(e,a,t,r,o,l,u,n,s){if($c.apply(this,arguments),er){if(er){var f=Zo;er=!1,Zo=null}else throw Error(I(198));Yo||(Yo=!0,Nu=f)}}function ba(e){var a=e,t=e;if(e.alternate)for(;a.return;)a=a.return;else{e=a;do a=e,(a.flags&4098)!==0&&(t=a.return),e=a.return;while(e)}return a.tag===3?t:null}function hi(e){if(e.tag===13){var a=e.memoizedState;if(a===null&&(e=e.alternate,e!==null&&(a=e.memoizedState)),a!==null)return a.dehydrated}return null}function ed(e){if(ba(e)!==e)throw Error(I(188))}function Yc(e){var a=e.alternate;if(!a){if(a=ba(e),a===null)throw Error(I(188));return a!==e?null:e}for(var t=e,r=a;;){var o=t.return;if(o===null)break;var l=o.alternate;if(l===null){if(r=o.return,r!==null){t=r;continue}break}if(o.child===l.child){for(l=o.child;l;){if(l===t)return ed(o),e;if(l===r)return ed(o),a;l=l.sibling}throw Error(I(188))}if(t.return!==r.return)t=o,r=l;else{for(var u=!1,n=o.child;n;){if(n===t){u=!0,t=o,r=l;break}if(n===r){u=!0,r=o,t=l;break}n=n.sibling}if(!u){for(n=l.child;n;){if(n===t){u=!0,t=l,r=o;break}if(n===r){u=!0,r=l,t=o;break}n=n.sibling}if(!u)throw Error(I(189))}}if(t.alternate!==r)throw Error(I(190))}if(t.tag!==3)throw Error(I(188));return t.stateNode.current===t?e:a}function gi(e){return e=Yc(e),e!==null?Li(e):null}function Li(e){if(e.tag===5||e.tag===6)return e;for(e=e.child;e!==null;){var a=Li(e);if(a!==null)return a;e=e.sibling}return null}var xi=ve.unstable_scheduleCallback,ad=ve.unstable_cancelCallback,Jc=ve.unstable_shouldYield,ep=ve.unstable_requestPaint,$=ve.unstable_now,ap=ve.unstable_getCurrentPriorityLevel,kn=ve.unstable_ImmediatePriority,Ii=ve.unstable_UserBlockingPriority,Jo=ve.unstable_NormalPriority,tp=ve.unstable_LowPriority,Ci=ve.unstable_IdlePriority,Cl=null,Xe=null;function rp(e){if(Xe&&typeof Xe.onCommitFiberRoot=="function")try{Xe.onCommitFiberRoot(Cl,e,void 0,(e.current.flags&128)===128)}catch{}}var Ne=Math.clz32?Math.clz32:up,op=Math.log,lp=Math.LN2;function up(e){return e>>>=0,e===0?32:31-(op(e)/lp|0)|0}var wo=64,ko=4194304;function Zt(e){switch(e&-e){case 1:return 1;case 2:return 2;case 4:return 4;case 8:return 8;case 16:return 16;case 32:return 32;case 64:case 128:case 256:case 512:case 1024:case 2048:case 4096:case 8192:case 16384:case 32768:case 65536:case 131072:case 262144:case 524288:case 1048576:case 2097152:return e&4194240;case 4194304:case 8388608:case 16777216:case 33554432:case 67108864:return e&130023424;case 134217728:return 134217728;case 268435456:return 268435456;case 536870912:return 536870912;case 1073741824:return 1073741824;default:return e}}function el(e,a){var t=e.pendingLanes;if(t===0)return 0;var r=0,o=e.suspendedLanes,l=e.pingedLanes,u=t&268435455;if(u!==0){var n=u&~o;n!==0?r=Zt(n):(l&=u,l!==0&&(r=Zt(l)))}else u=t&~o,u!==0?r=Zt(u):l!==0&&(r=Zt(l));if(r===0)return 0;if(a!==0&&a!==r&&(a&o)===0&&(o=r&-r,l=a&-a,o>=l||o===16&&(l&4194240)!==0))return a;if((r&4)!==0&&(r|=t&16),a=e.entangledLanes,a!==0)for(e=e.entanglements,a&=r;0<a;)t=31-Ne(a),o=1<<t,r|=e[t],a&=~o;return r}function np(e,a){switch(e){case 1:case 2:case 4:return a+250;case 8:case 16:case 32:case 64:case 128:case 256:case 512:case 1024:case 2048:case 4096:case 8192:case 16384:case 32768:case 65536:case 131072:case 262144:case 524288:case 1048576:case 2097152:return a+5e3;case 4194304:case 8388608:case 16777216:case 33554432:case 67108864:return-1;case 134217728:case 268435456:case 536870912:case 1073741824:return-1;default:return-1}}function sp(e,a){for(var t=e.suspendedLanes,r=e.pingedLanes,o=e.expirationTimes,l=e.pendingLanes;0<l;){var u=31-Ne(l),n=1<<u,s=o[u];s===-1?((n&t)===0||(n&r)!==0)&&(o[u]=np(n,a)):s<=a&&(e.expiredLanes|=n),l&=~n}}function _u(e){return e=e.pendingLanes&-1073741825,e!==0?e:e&1073741824?1073741824:0}function yi(){var e=wo;return wo<<=1,(wo&4194240)===0&&(wo=64),e}function nu(e){for(var a=[],t=0;31>t;t++)a.push(e);return a}function kr(e,a,t){e.pendingLanes|=a,a!==536870912&&(e.suspendedLanes=0,e.pingedLanes=0),e=e.eventTimes,a=31-Ne(a),e[a]=t}function dp(e,a){var t=e.pendingLanes&~a;e.pendingLanes=a,e.suspendedLanes=0,e.pingedLanes=0,e.expiredLanes&=a,e.mutableReadLanes&=a,e.entangledLanes&=a,a=e.entanglements;var r=e.eventTimes;for(e=e.expirationTimes;0<t;){var o=31-Ne(t),l=1<<o;a[o]=0,r[o]=-1,e[o]=-1,t&=~l}}function Pn(e,a){var t=e.entangledLanes|=a;for(e=e.entanglements;t;){var r=31-Ne(t),o=1<<r;o&a|e[r]&a&&(e[r]|=a),t&=~o}}var z=0;function vi(e){return e&=-e,1<e?4<e?(e&268435455)!==0?16:536870912:4:1}var Si,Mn,wi,ki,Pi,Vu=!1,Po=[],ga=null,La=null,xa=null,fr=new Map,cr=new Map,ca=[],ip="mousedown mouseup touchcancel touchend touchstart auxclick dblclick pointercancel pointerdown pointerup dragend dragstart drop compositionend compositionstart keydown keypress keyup input textInput copy cut paste click change contextmenu reset submit".split(" ");function td(e,a){switch(e){case"focusin":case"focusout":ga=null;break;case"dragenter":case"dragleave":La=null;break;case"mouseover":case"mouseout":xa=null;break;case"pointerover":case"pointerout":fr.delete(a.pointerId);break;case"gotpointercapture":case"lostpointercapture":cr.delete(a.pointerId)}}function Vt(e,a,t,r,o,l){return e===null||e.nativeEvent!==l?(e={blockedOn:a,domEventName:t,eventSystemFlags:r,nativeEvent:l,targetContainers:[o]},a!==null&&(a=Mr(a),a!==null&&Mn(a)),e):(e.eventSystemFlags|=r,a=e.targetContainers,o!==null&&a.indexOf(o)===-1&&a.push(o),e)}function fp(e,a,t,r,o){switch(a){case"focusin":return ga=Vt(ga,e,a,t,r,o),!0;case"dragenter":return La=Vt(La,e,a,t,r,o),!0;case"mouseover":return xa=Vt(xa,e,a,t,r,o),!0;case"pointerover":var l=o.pointerId;return fr.set(l,Vt(fr.get(l)||null,e,a,t,r,o)),!0;case"gotpointercapture":return l=o.pointerId,cr.set(l,Vt(cr.get(l)||null,e,a,t,r,o)),!0}return!1}function Mi(e){var a=Ra(e.target);if(a!==null){var t=ba(a);if(t!==null){if(a=t.tag,a===13){if(a=hi(t),a!==null){e.blockedOn=a,Pi(e.priority,function(){wi(t)});return}}else if(a===3&&t.stateNode.current.memoizedState.isDehydrated){e.blockedOn=t.tag===3?t.stateNode.containerInfo:null;return}}}e.blockedOn=null}function No(e){if(e.blockedOn!==null)return!1;for(var a=e.targetContainers;0<a.length;){var t=Wu(e.domEventName,e.eventSystemFlags,a[0],e.nativeEvent);if(t===null){t=e.nativeEvent;var r=new t.constructor(t.type,t);zu=r,t.target.dispatchEvent(r),zu=null}else return a=Mr(t),a!==null&&Mn(a),e.blockedOn=t,!1;a.shift()}return!0}function rd(e,a,t){No(e)&&t.delete(a)}function cp(){Vu=!1,ga!==null&&No(ga)&&(ga=null),La!==null&&No(La)&&(La=null),xa!==null&&No(xa)&&(xa=null),fr.forEach(rd),cr.forEach(rd)}function Wt(e,a){e.blockedOn===a&&(e.blockedOn=null,Vu||(Vu=!0,ve.unstable_scheduleCallback(ve.unstable_NormalPriority,cp)))}function pr(e){function a(o){return Wt(o,e)}if(0<Po.length){Wt(Po[0],e);for(var t=1;t<Po.length;t++){var r=Po[t];r.blockedOn===e&&(r.blockedOn=null)}}for(ga!==null&&Wt(ga,e),La!==null&&Wt(La,e),xa!==null&&Wt(xa,e),fr.forEach(a),cr.forEach(a),t=0;t<ca.length;t++)r=ca[t],r.blockedOn===e&&(r.blockedOn=null);for(;0<ca.length&&(t=ca[0],t.blockedOn===null);)Mi(t),t.blockedOn===null&&ca.shift()}var pt=oa.ReactCurrentBatchConfig,al=!0;function pp(e,a,t,r){var o=z,l=pt.transition;pt.transition=null;try{z=1,An(e,a,t,r)}finally{z=o,pt.transition=l}}function mp(e,a,t,r){var o=z,l=pt.transition;pt.transition=null;try{z=4,An(e,a,t,r)}finally{z=o,pt.transition=l}}function An(e,a,t,r){if(al){var o=Wu(e,a,t,r);if(o===null)mu(e,a,r,tl,t),td(e,r);else if(fp(o,e,a,t,r))r.stopPropagation();else if(td(e,r),a&4&&-1<ip.indexOf(e)){for(;o!==null;){var l=Mr(o);if(l!==null&&Si(l),l=Wu(e,a,t,r),l===null&&mu(e,a,r,tl,t),l===o)break;o=l}o!==null&&r.stopPropagation()}else mu(e,a,r,null,t)}}var tl=null;function Wu(e,a,t,r){if(tl=null,e=wn(r),e=Ra(e),e!==null)if(a=ba(e),a===null)e=null;else if(t=a.tag,t===13){if(e=hi(a),e!==null)return e;e=null}else if(t===3){if(a.stateNode.current.memoizedState.isDehydrated)return a.tag===3?a.stateNode.containerInfo:null;e=null}else a!==e&&(e=null);return tl=e,null}function Ai(e){switch(e){case"cancel":case"click":case"close":case"contextmenu":case"copy":case"cut":case"auxclick":case"dblclick":case"dragend":case"dragstart":case"drop":case"focusin":case"focusout":case"input":case"invalid":case"keydown":case"keypress":case"keyup":case"mousedown":case"mouseup":case"paste":case"pause":case"play":case"pointercancel":case"pointerdown":case"pointerup":case"ratechange":case"reset":case"resize":case"seeked":case"submit":case"touchcancel":case"touchend":case"touchstart":case"volumechange":case"change":case"selectionchange":case"textInput":case"compositionstart":case"compositionend":case"compositionupdate":case"beforeblur":case"afterblur":case"beforeinput":case"blur":case"fullscreenchange":case"focus":case"hashchange":case"popstate":case"select":case"selectstart":return 1;case"drag":case"dragenter":case"dragexit":case"dragleave":case"dragover":case"mousemove":case"mouseout":case"mouseover":case"pointermove":case"pointerout":case"pointerover":case"scroll":case"toggle":case"touchmove":case"wheel":case"mouseenter":case"mouseleave":case"pointerenter":case"pointerleave":return 4;case"message":switch(ap()){case kn:return 1;case Ii:return 4;case Jo:case tp:return 16;case Ci:return 536870912;default:return 16}default:return 16}}var ma=null,Dn=null,_o=null;function Di(){if(_o)return _o;var e,a=Dn,t=a.length,r,o="value"in ma?ma.value:ma.textContent,l=o.length;for(e=0;e<t&&a[e]===o[e];e++);var u=t-e;for(r=1;r<=u&&a[t-r]===o[l-r];r++);return _o=o.slice(e,1<r?1-r:void 0)}function Vo(e){var a=e.keyCode;return"charCode"in e?(e=e.charCode,e===0&&a===13&&(e=13)):e=a,e===10&&(e=13),32<=e||e===13?e:0}function Mo(){return!0}function od(){return!1}function Se(e){function a(t,r,o,l,u){this._reactName=t,this._targetInst=o,this.type=r,this.nativeEvent=l,this.target=u,this.currentTarget=null;for(var n in e)e.hasOwnProperty(n)&&(t=e[n],this[n]=t?t(l):l[n]);return this.isDefaultPrevented=(l.defaultPrevented!=null?l.defaultPrevented:l.returnValue===!1)?Mo:od,this.isPropagationStopped=od,this}return b(a.prototype,{preventDefault:function(){this.defaultPrevented=!0;var t=this.nativeEvent;t&&(t.preventDefault?t.preventDefault():typeof t.returnValue!="unknown"&&(t.returnValue=!1),this.isDefaultPrevented=Mo)},stopPropagation:function(){var t=this.nativeEvent;t&&(t.stopPropagation?t.stopPropagation():typeof t.cancelBubble!="unknown"&&(t.cancelBubble=!0),this.isPropagationStopped=Mo)},persist:function(){},isPersistent:Mo}),a}var St={eventPhase:0,bubbles:0,cancelable:0,timeStamp:function(e){return e.timeStamp||Date.now()},defaultPrevented:0,isTrusted:0},Fn=Se(St),Pr=b({},St,{view:0,detail:0}),hp=Se(Pr),su,du,Gt,yl=b({},Pr,{screenX:0,screenY:0,clientX:0,clientY:0,pageX:0,pageY:0,ctrlKey:0,shiftKey:0,altKey:0,metaKey:0,getModifierState:Bn,button:0,buttons:0,relatedTarget:function(e){return e.relatedTarget===void 0?e.fromElement===e.srcElement?e.toElement:e.fromElement:e.relatedTarget},movementX:function(e){return"movementX"in e?e.movementX:(e!==Gt&&(Gt&&e.type==="mousemove"?(su=e.screenX-Gt.screenX,du=e.screenY-Gt.screenY):du=su=0,Gt=e),su)},movementY:function(e){return"movementY"in e?e.movementY:du}}),ld=Se(yl),gp=b({},yl,{dataTransfer:0}),Lp=Se(gp),xp=b({},Pr,{relatedTarget:0}),iu=Se(xp),Ip=b({},St,{animationName:0,elapsedTime:0,pseudoElement:0}),Cp=Se(Ip),yp=b({},St,{clipboardData:function(e){return"clipboardData"in e?e.clipboardData:window.clipboardData}}),vp=Se(yp),Sp=b({},St,{data:0}),ud=Se(Sp),wp={Esc:"Escape",Spacebar:" ",Left:"ArrowLeft",Up:"ArrowUp",Right:"ArrowRight",Down:"ArrowDown",Del:"Delete",Win:"OS",Menu:"ContextMenu",Apps:"ContextMenu",Scroll:"ScrollLock",MozPrintableKey:"Unidentified"},kp={8:"Backspace",9:"Tab",12:"Clear",13:"Enter",16:"Shift",17:"Control",18:"Alt",19:"Pause",20:"CapsLock",27:"Escape",32:" ",33:"PageUp",34:"PageDown",35:"End",36:"Home",37:"ArrowLeft",38:"ArrowUp",39:"ArrowRight",40:"ArrowDown",45:"Insert",46:"Delete",112:"F1",113:"F2",114:"F3",115:"F4",116:"F5",117:"F6",118:"F7",119:"F8",120:"F9",121:"F10",122:"F11",123:"F12",144:"NumLock",145:"ScrollLock",224:"Meta"},Pp={Alt:"altKey",Control:"ctrlKey",Meta:"metaKey",Shift:"shiftKey"};function Mp(e){var a=this.nativeEvent;return a.getModifierState?a.getModifierState(e):(e=Pp[e])?!!a[e]:!1}function Bn(){return Mp}var Ap=b({},Pr,{key:function(e){if(e.key){var a=wp[e.key]||e.key;if(a!=="Unidentified")return a}return e.type==="keypress"?(e=Vo(e),e===13?"Enter":String.fromCharCode(e)):e.type==="keydown"||e.type==="keyup"?kp[e.keyCode]||"Unidentified":""},code:0,location:0,ctrlKey:0,shiftKey:0,altKey:0,metaKey:0,repeat:0,locale:0,getModifierState:Bn,charCode:function(e){return e.type==="keypress"?Vo(e):0},keyCode:function(e){return e.type==="keydown"||e.type==="keyup"?e.keyCode:0},which:function(e){return e.type==="keypress"?Vo(e):e.type==="keydown"||e.type==="keyup"?e.keyCode:0}}),Dp=Se(Ap),Fp=b({},yl,{pointerId:0,width:0,height:0,pressure:0,tangentialPressure:0,tiltX:0,tiltY:0,twist:0,pointerType:0,isPrimary:0}),nd=Se(Fp),Bp=b({},Pr,{touches:0,targetTouches:0,changedTouches:0,altKey:0,metaKey:0,ctrlKey:0,shiftKey:0,getModifierState:Bn}),Tp=Se(Bp),Ep=b({},St,{propertyName:0,elapsedTime:0,pseudoElement:0}),Rp=Se(Ep),Op=b({},yl,{deltaX:function(e){return"deltaX"in e?e.deltaX:"wheelDeltaX"in e?-e.wheelDeltaX:0},deltaY:function(e){return"deltaY"in e?e.deltaY:"wheelDeltaY"in e?-e.wheelDeltaY:"wheelDelta"in e?-e.wheelDelta:0},deltaZ:0,deltaMode:0}),Up=Se(Op),zp=[9,13,27,32],Tn=ea&&"CompositionEvent"in window,ar=null;ea&&"documentMode"in document&&(ar=document.documentMode);var qp=ea&&"TextEvent"in window&&!ar,Fi=ea&&(!Tn||ar&&8<ar&&11>=ar),sd=" ",dd=!1;function Bi(e,a){switch(e){case"keyup":return zp.indexOf(a.keyCode)!==-1;case"keydown":return a.keyCode!==229;case"keypress":case"mousedown":case"focusout":return!0;default:return!1}}function Ti(e){return e=e.detail,typeof e=="object"&&"data"in e?e.data:null}var et=!1;function Hp(e,a){switch(e){case"compositionend":return Ti(a);case"keypress":return a.which!==32?null:(dd=!0,sd);case"textInput":return e=a.data,e===sd&&dd?null:e;default:return null}}function Np(e,a){if(et)return e==="compositionend"||!Tn&&Bi(e,a)?(e=Di(),_o=Dn=ma=null,et=!1,e):null;switch(e){case"paste":return null;case"keypress":if(!(a.ctrlKey||a.altKey||a.metaKey)||a.ctrlKey&&a.altKey){if(a.char&&1<a.char.length)return a.char;if(a.which)return String.fromCharCode(a.which)}return null;case"compositionend":return Fi&&a.locale!=="ko"?null:a.data;default:return null}}var _p={color:!0,date:!0,datetime:!0,"datetime-local":!0,email:!0,month:!0,number:!0,password:!0,range:!0,search:!0,tel:!0,text:!0,time:!0,url:!0,week:!0};function id(e){var a=e&&e.nodeName&&e.nodeName.toLowerCase();return a==="input"?!!_p[e.type]:a==="textarea"}function Ei(e,a,t,r){ii(r),a=rl(a,"onChange"),0<a.length&&(t=new Fn("onChange","change",null,t,r),e.push({event:t,listeners:a}))}var tr=null,mr=null;function Vp(e){Gi(e,0)}function vl(e){var a=rt(e);if(ri(a))return e}function Wp(e,a){if(e==="change")return a}var Ri=!1;ea&&(ea?(Do="oninput"in document,Do||(fu=document.createElement("div"),fu.setAttribute("oninput","return;"),Do=typeof fu.oninput=="function"),Ao=Do):Ao=!1,Ri=Ao&&(!document.documentMode||9<document.documentMode));var Ao,Do,fu;function fd(){tr&&(tr.detachEvent("onpropertychange",Oi),mr=tr=null)}function Oi(e){if(e.propertyName==="value"&&vl(mr)){var a=[];Ei(a,mr,e,wn(e)),mi(Vp,a)}}function Gp(e,a,t){e==="focusin"?(fd(),tr=a,mr=t,tr.attachEvent("onpropertychange",Oi)):e==="focusout"&&fd()}function bp(e){if(e==="selectionchange"||e==="keyup"||e==="keydown")return vl(mr)}function jp(e,a){if(e==="click")return vl(a)}function Xp(e,a){if(e==="input"||e==="change")return vl(a)}function Kp(e,a){return e===a&&(e!==0||1/e===1/a)||e!==e&&a!==a}var Ve=typeof Object.is=="function"?Object.is:Kp;function hr(e,a){if(Ve(e,a))return!0;if(typeof e!="object"||e===null||typeof a!="object"||a===null)return!1;var t=Object.keys(e),r=Object.keys(a);if(t.length!==r.length)return!1;for(r=0;r<t.length;r++){var o=t[r];if(!ku.call(a,o)||!Ve(e[o],a[o]))return!1}return!0}function cd(e){for(;e&&e.firstChild;)e=e.firstChild;return e}function pd(e,a){var t=cd(e);e=0;for(var r;t;){if(t.nodeType===3){if(r=e+t.textContent.length,e<=a&&r>=a)return{node:t,offset:a-e};e=r}e:{for(;t;){if(t.nextSibling){t=t.nextSibling;break e}t=t.parentNode}t=void 0}t=cd(t)}}function Ui(e,a){return e&&a?e===a?!0:e&&e.nodeType===3?!1:a&&a.nodeType===3?Ui(e,a.parentNode):"contains"in e?e.contains(a):e.compareDocumentPosition?!!(e.compareDocumentPosition(a)&16):!1:!1}function zi(){for(var e=window,a=$o();a instanceof e.HTMLIFrameElement;){try{var t=typeof a.contentWindow.location.href=="string"}catch{t=!1}if(t)e=a.contentWindow;else break;a=$o(e.document)}return a}function En(e){var a=e&&e.nodeName&&e.nodeName.toLowerCase();return a&&(a==="input"&&(e.type==="text"||e.type==="search"||e.type==="tel"||e.type==="url"||e.type==="password")||a==="textarea"||e.contentEditable==="true")}function Qp(e){var a=zi(),t=e.focusedElem,r=e.selectionRange;if(a!==t&&t&&t.ownerDocument&&Ui(t.ownerDocument.documentElement,t)){if(r!==null&&En(t)){if(a=r.start,e=r.end,e===void 0&&(e=a),"selectionStart"in t)t.selectionStart=a,t.selectionEnd=Math.min(e,t.value.length);else if(e=(a=t.ownerDocument||document)&&a.defaultView||window,e.getSelection){e=e.getSelection();var o=t.textContent.length,l=Math.min(r.start,o);r=r.end===void 0?l:Math.min(r.end,o),!e.extend&&l>r&&(o=r,r=l,l=o),o=pd(t,l);var u=pd(t,r);o&&u&&(e.rangeCount!==1||e.anchorNode!==o.node||e.anchorOffset!==o.offset||e.focusNode!==u.node||e.focusOffset!==u.offset)&&(a=a.createRange(),a.setStart(o.node,o.offset),e.removeAllRanges(),l>r?(e.addRange(a),e.extend(u.node,u.offset)):(a.setEnd(u.node,u.offset),e.addRange(a)))}}for(a=[],e=t;e=e.parentNode;)e.nodeType===1&&a.push({element:e,left:e.scrollLeft,top:e.scrollTop});for(typeof t.focus=="function"&&t.focus(),t=0;t<a.length;t++)e=a[t],e.element.scrollLeft=e.left,e.element.scrollTop=e.top}}var $p=ea&&"documentMode"in document&&11>=document.documentMode,at=null,Gu=null,rr=null,bu=!1;function md(e,a,t){var r=t.window===t?t.document:t.nodeType===9?t:t.ownerDocument;bu||at==null||at!==$o(r)||(r=at,"selectionStart"in r&&En(r)?r={start:r.selectionStart,end:r.selectionEnd}:(r=(r.ownerDocument&&r.ownerDocument.defaultView||window).getSelection(),r={anchorNode:r.anchorNode,anchorOffset:r.anchorOffset,focusNode:r.focusNode,focusOffset:r.focusOffset}),rr&&hr(rr,r)||(rr=r,r=rl(Gu,"onSelect"),0<r.length&&(a=new Fn("onSelect","select",null,a,t),e.push({event:a,listeners:r}),a.target=at)))}function Fo(e,a){var t={};return t[e.toLowerCase()]=a.toLowerCase(),t["Webkit"+e]="webkit"+a,t["Moz"+e]="moz"+a,t}var tt={animationend:Fo("Animation","AnimationEnd"),animationiteration:Fo("Animation","AnimationIteration"),animationstart:Fo("Animation","AnimationStart"),transitionend:Fo("Transition","TransitionEnd")},cu={},qi={};ea&&(qi=document.createElement("div").style,"AnimationEvent"in window||(delete tt.animationend.animation,delete tt.animationiteration.animation,delete tt.animationstart.animation),"TransitionEvent"in window||delete tt.transitionend.transition);function Sl(e){if(cu[e])return cu[e];if(!tt[e])return e;var a=tt[e],t;for(t in a)if(a.hasOwnProperty(t)&&t in qi)return cu[e]=a[t];return e}var Hi=Sl("animationend"),Ni=Sl("animationiteration"),_i=Sl("animationstart"),Vi=Sl("transitionend"),Wi=new Map,hd="abort auxClick cancel canPlay canPlayThrough click close contextMenu copy cut drag dragEnd dragEnter dragExit dragLeave dragOver dragStart drop durationChange emptied encrypted ended error gotPointerCapture input invalid keyDown keyPress keyUp load loadedData loadedMetadata loadStart lostPointerCapture mouseDown mouseMove mouseOut mouseOver mouseUp paste pause play playing pointerCancel pointerDown pointerMove pointerOut pointerOver pointerUp progress rateChange reset resize seeked seeking stalled submit suspend timeUpdate touchCancel touchEnd touchStart volumeChange scroll toggle touchMove waiting wheel".split(" ");function Pa(e,a){Wi.set(e,a),Ga(a,[e])}for(Bo=0;Bo<hd.length;Bo++)To=hd[Bo],gd=To.toLowerCase(),Ld=To[0].toUpperCase()+To.slice(1),Pa(gd,"on"+Ld);var To,gd,Ld,Bo;Pa(Hi,"onAnimationEnd");Pa(Ni,"onAnimationIteration");Pa(_i,"onAnimationStart");Pa("dblclick","onDoubleClick");Pa("focusin","onFocus");Pa("focusout","onBlur");Pa(Vi,"onTransitionEnd");gt("onMouseEnter",["mouseout","mouseover"]);gt("onMouseLeave",["mouseout","mouseover"]);gt("onPointerEnter",["pointerout","pointerover"]);gt("onPointerLeave",["pointerout","pointerover"]);Ga("onChange","change click focusin focusout input keydown keyup selectionchange".split(" "));Ga("onSelect","focusout contextmenu dragend focusin keydown keyup mousedown mouseup selectionchange".split(" "));Ga("onBeforeInput",["compositionend","keypress","textInput","paste"]);Ga("onCompositionEnd","compositionend focusout keydown keypress keyup mousedown".split(" "));Ga("onCompositionStart","compositionstart focusout keydown keypress keyup mousedown".split(" "));Ga("onCompositionUpdate","compositionupdate focusout keydown keypress keyup mousedown".split(" "));var Yt="abort canplay canplaythrough durationchange emptied encrypted ended error loadeddata loadedmetadata loadstart pause play playing progress ratechange resize seeked seeking stalled suspend timeupdate volumechange waiting".split(" "),Zp=new Set("cancel close invalid load scroll toggle".split(" ").concat(Yt));function xd(e,a,t){var r=e.type||"unknown-event";e.currentTarget=t,Zc(r,a,void 0,e),e.currentTarget=null}function Gi(e,a){a=(a&4)!==0;for(var t=0;t<e.length;t++){var r=e[t],o=r.event;r=r.listeners;e:{var l=void 0;if(a)for(var u=r.length-1;0<=u;u--){var n=r[u],s=n.instance,f=n.currentTarget;if(n=n.listener,s!==l&&o.isPropagationStopped())break e;xd(o,n,f),l=s}else for(u=0;u<r.length;u++){if(n=r[u],s=n.instance,f=n.currentTarget,n=n.listener,s!==l&&o.isPropagationStopped())break e;xd(o,n,f),l=s}}}if(Yo)throw e=Nu,Yo=!1,Nu=null,e}function N(e,a){var t=a[$u];t===void 0&&(t=a[$u]=new Set);var r=e+"__bubble";t.has(r)||(bi(a,e,2,!1),t.add(r))}function pu(e,a,t){var r=0;a&&(r|=4),bi(t,e,r,a)}var Eo="_reactListening"+Math.random().toString(36).slice(2);function gr(e){if(!e[Eo]){e[Eo]=!0,Yd.forEach(function(t){t!=="selectionchange"&&(Zp.has(t)||pu(t,!1,e),pu(t,!0,e))});var a=e.nodeType===9?e:e.ownerDocument;a===null||a[Eo]||(a[Eo]=!0,pu("selectionchange",!1,a))}}function bi(e,a,t,r){switch(Ai(a)){case 1:var o=pp;break;case 4:o=mp;break;default:o=An}t=o.bind(null,a,t,e),o=void 0,!Hu||a!=="touchstart"&&a!=="touchmove"&&a!=="wheel"||(o=!0),r?o!==void 0?e.addEventListener(a,t,{capture:!0,passive:o}):e.addEventListener(a,t,!0):o!==void 0?e.addEventListener(a,t,{passive:o}):e.addEventListener(a,t,!1)}function mu(e,a,t,r,o){var l=r;if((a&1)===0&&(a&2)===0&&r!==null)e:for(;;){if(r===null)return;var u=r.tag;if(u===3||u===4){var n=r.stateNode.containerInfo;if(n===o||n.nodeType===8&&n.parentNode===o)break;if(u===4)for(u=r.return;u!==null;){var s=u.tag;if((s===3||s===4)&&(s=u.stateNode.containerInfo,s===o||s.nodeType===8&&s.parentNode===o))return;u=u.return}for(;n!==null;){if(u=Ra(n),u===null)return;if(s=u.tag,s===5||s===6){r=l=u;continue e}n=n.parentNode}}r=r.return}mi(function(){var f=l,h=wn(t),L=[];e:{var g=Wi.get(e);if(g!==void 0){var v=Fn,y=e;switch(e){case"keypress":if(Vo(t)===0)break e;case"keydown":case"keyup":v=Dp;break;case"focusin":y="focus",v=iu;break;case"focusout":y="blur",v=iu;break;case"beforeblur":case"afterblur":v=iu;break;case"click":if(t.button===2)break e;case"auxclick":case"dblclick":case"mousedown":case"mousemove":case"mouseup":case"mouseout":case"mouseover":case"contextmenu":v=ld;break;case"drag":case"dragend":case"dragenter":case"dragexit":case"dragleave":case"dragover":case"dragstart":case"drop":v=Lp;break;case"touchcancel":case"touchend":case"touchmove":case"touchstart":v=Tp;break;case Hi:case Ni:case _i:v=Cp;break;case Vi:v=Rp;break;case"scroll":v=hp;break;case"wheel":v=Up;break;case"copy":case"cut":case"paste":v=vp;break;case"gotpointercapture":case"lostpointercapture":case"pointercancel":case"pointerdown":case"pointermove":case"pointerout":case"pointerover":case"pointerup":v=nd}var S=(a&4)!==0,O=!S&&e==="scroll",c=S?g!==null?g+"Capture":null:g;S=[];for(var d=f,p;d!==null;){p=d;var x=p.stateNode;if(p.tag===5&&x!==null&&(p=x,c!==null&&(x=ir(d,c),x!=null&&S.push(Lr(d,x,p)))),O)break;d=d.return}0<S.length&&(g=new v(g,y,null,t,h),L.push({event:g,listeners:S}))}}if((a&7)===0){e:{if(g=e==="mouseover"||e==="pointerover",v=e==="mouseout"||e==="pointerout",g&&t!==zu&&(y=t.relatedTarget||t.fromElement)&&(Ra(y)||y[aa]))break e;if((v||g)&&(g=h.window===h?h:(g=h.ownerDocument)?g.defaultView||g.parentWindow:window,v?(y=t.relatedTarget||t.toElement,v=f,y=y?Ra(y):null,y!==null&&(O=ba(y),y!==O||y.tag!==5&&y.tag!==6)&&(y=null)):(v=null,y=f),v!==y)){if(S=ld,x="onMouseLeave",c="onMouseEnter",d="mouse",(e==="pointerout"||e==="pointerover")&&(S=nd,x="onPointerLeave",c="onPointerEnter",d="pointer"),O=v==null?g:rt(v),p=y==null?g:rt(y),g=new S(x,d+"leave",v,t,h),g.target=O,g.relatedTarget=p,x=null,Ra(h)===f&&(S=new S(c,d+"enter",y,t,h),S.target=p,S.relatedTarget=O,x=S),O=x,v&&y)a:{for(S=v,c=y,d=0,p=S;p;p=Za(p))d++;for(p=0,x=c;x;x=Za(x))p++;for(;0<d-p;)S=Za(S),d--;for(;0<p-d;)c=Za(c),p--;for(;d--;){if(S===c||c!==null&&S===c.alternate)break a;S=Za(S),c=Za(c)}S=null}else S=null;v!==null&&Id(L,g,v,S,!1),y!==null&&O!==null&&Id(L,O,y,S,!0)}}e:{if(g=f?rt(f):window,v=g.nodeName&&g.nodeName.toLowerCase(),v==="select"||v==="input"&&g.type==="file")var k=Wp;else if(id(g))if(Ri)k=Xp;else{k=bp;var D=Gp}else(v=g.nodeName)&&v.toLowerCase()==="input"&&(g.type==="checkbox"||g.type==="radio")&&(k=jp);if(k&&(k=k(e,f))){Ei(L,k,t,h);break e}D&&D(e,g,f),e==="focusout"&&(D=g._wrapperState)&&D.controlled&&g.type==="number"&&Tu(g,"number",g.value)}switch(D=f?rt(f):window,e){case"focusin":(id(D)||D.contentEditable==="true")&&(at=D,Gu=f,rr=null);break;case"focusout":rr=Gu=at=null;break;case"mousedown":bu=!0;break;case"contextmenu":case"mouseup":case"dragend":bu=!1,md(L,t,h);break;case"selectionchange":if($p)break;case"keydown":case"keyup":md(L,t,h)}var F;if(Tn)e:{switch(e){case"compositionstart":var M="onCompositionStart";break e;case"compositionend":M="onCompositionEnd";break e;case"compositionupdate":M="onCompositionUpdate";break e}M=void 0}else et?Bi(e,t)&&(M="onCompositionEnd"):e==="keydown"&&t.keyCode===229&&(M="onCompositionStart");M&&(Fi&&t.locale!=="ko"&&(et||M!=="onCompositionStart"?M==="onCompositionEnd"&&et&&(F=Di()):(ma=h,Dn="value"in ma?ma.value:ma.textContent,et=!0)),D=rl(f,M),0<D.length&&(M=new ud(M,e,null,t,h),L.push({event:M,listeners:D}),F?M.data=F:(F=Ti(t),F!==null&&(M.data=F)))),(F=qp?Hp(e,t):Np(e,t))&&(f=rl(f,"onBeforeInput"),0<f.length&&(h=new ud("onBeforeInput","beforeinput",null,t,h),L.push({event:h,listeners:f}),h.data=F))}Gi(L,a)})}function Lr(e,a,t){return{instance:e,listener:a,currentTarget:t}}function rl(e,a){for(var t=a+"Capture",r=[];e!==null;){var o=e,l=o.stateNode;o.tag===5&&l!==null&&(o=l,l=ir(e,t),l!=null&&r.unshift(Lr(e,l,o)),l=ir(e,a),l!=null&&r.push(Lr(e,l,o))),e=e.return}return r}function Za(e){if(e===null)return null;do e=e.return;while(e&&e.tag!==5);return e||null}function Id(e,a,t,r,o){for(var l=a._reactName,u=[];t!==null&&t!==r;){var n=t,s=n.alternate,f=n.stateNode;if(s!==null&&s===r)break;n.tag===5&&f!==null&&(n=f,o?(s=ir(t,l),s!=null&&u.unshift(Lr(t,s,n))):o||(s=ir(t,l),s!=null&&u.push(Lr(t,s,n)))),t=t.return}u.length!==0&&e.push({event:a,listeners:u})}var Yp=/\r\n?/g,Jp=/\u0000|\uFFFD/g;function Cd(e){return(typeof e=="string"?e:""+e).replace(Yp,`
`).replace(Jp,"")}function Ro(e,a,t){if(a=Cd(a),Cd(e)!==a&&t)throw Error(I(425))}function ol(){}var ju=null,Xu=null;function Ku(e,a){return e==="textarea"||e==="noscript"||typeof a.children=="string"||typeof a.children=="number"||typeof a.dangerouslySetInnerHTML=="object"&&a.dangerouslySetInnerHTML!==null&&a.dangerouslySetInnerHTML.__html!=null}var Qu=typeof setTimeout=="function"?setTimeout:void 0,em=typeof clearTimeout=="function"?clearTimeout:void 0,yd=typeof Promise=="function"?Promise:void 0,am=typeof queueMicrotask=="function"?queueMicrotask:typeof yd<"u"?function(e){return yd.resolve(null).then(e).catch(tm)}:Qu;function tm(e){setTimeout(function(){throw e})}function hu(e,a){var t=a,r=0;do{var o=t.nextSibling;if(e.removeChild(t),o&&o.nodeType===8)if(t=o.data,t==="/$"){if(r===0){e.removeChild(o),pr(a);return}r--}else t!=="$"&&t!=="$?"&&t!=="$!"||r++;t=o}while(t);pr(a)}function Ia(e){for(;e!=null;e=e.nextSibling){var a=e.nodeType;if(a===1||a===3)break;if(a===8){if(a=e.data,a==="$"||a==="$!"||a==="$?")break;if(a==="/$")return null}}return e}function vd(e){e=e.previousSibling;for(var a=0;e;){if(e.nodeType===8){var t=e.data;if(t==="$"||t==="$!"||t==="$?"){if(a===0)return e;a--}else t==="/$"&&a++}e=e.previousSibling}return null}var wt=Math.random().toString(36).slice(2),je="__reactFiber$"+wt,xr="__reactProps$"+wt,aa="__reactContainer$"+wt,$u="__reactEvents$"+wt,rm="__reactListeners$"+wt,om="__reactHandles$"+wt;function Ra(e){var a=e[je];if(a)return a;for(var t=e.parentNode;t;){if(a=t[aa]||t[je]){if(t=a.alternate,a.child!==null||t!==null&&t.child!==null)for(e=vd(e);e!==null;){if(t=e[je])return t;e=vd(e)}return a}e=t,t=e.parentNode}return null}function Mr(e){return e=e[je]||e[aa],!e||e.tag!==5&&e.tag!==6&&e.tag!==13&&e.tag!==3?null:e}function rt(e){if(e.tag===5||e.tag===6)return e.stateNode;throw Error(I(33))}function wl(e){return e[xr]||null}var Zu=[],ot=-1;function Ma(e){return{current:e}}function _(e){0>ot||(e.current=Zu[ot],Zu[ot]=null,ot--)}function H(e,a){ot++,Zu[ot]=e.current,e.current=a}var ka={},de=Ma(ka),ge=Ma(!1),Ha=ka;function Lt(e,a){var t=e.type.contextTypes;if(!t)return ka;var r=e.stateNode;if(r&&r.__reactInternalMemoizedUnmaskedChildContext===a)return r.__reactInternalMemoizedMaskedChildContext;var o={},l;for(l in t)o[l]=a[l];return r&&(e=e.stateNode,e.__reactInternalMemoizedUnmaskedChildContext=a,e.__reactInternalMemoizedMaskedChildContext=o),o}function Le(e){return e=e.childContextTypes,e!=null}function ll(){_(ge),_(de)}function Sd(e,a,t){if(de.current!==ka)throw Error(I(168));H(de,a),H(ge,t)}function ji(e,a,t){var r=e.stateNode;if(a=a.childContextTypes,typeof r.getChildContext!="function")return t;r=r.getChildContext();for(var o in r)if(!(o in a))throw Error(I(108,Gc(e)||"Unknown",o));return b({},t,r)}function ul(e){return e=(e=e.stateNode)&&e.__reactInternalMemoizedMergedChildContext||ka,Ha=de.current,H(de,e),H(ge,ge.current),!0}function wd(e,a,t){var r=e.stateNode;if(!r)throw Error(I(169));t?(e=ji(e,a,Ha),r.__reactInternalMemoizedMergedChildContext=e,_(ge),_(de),H(de,e)):_(ge),H(ge,t)}var $e=null,kl=!1,gu=!1;function Xi(e){$e===null?$e=[e]:$e.push(e)}function lm(e){kl=!0,Xi(e)}function Aa(){if(!gu&&$e!==null){gu=!0;var e=0,a=z;try{var t=$e;for(z=1;e<t.length;e++){var r=t[e];do r=r(!0);while(r!==null)}$e=null,kl=!1}catch(o){throw $e!==null&&($e=$e.slice(e+1)),xi(kn,Aa),o}finally{z=a,gu=!1}}return null}var lt=[],ut=0,nl=null,sl=0,Ae=[],De=0,Na=null,Ze=1,Ye="";function Ta(e,a){lt[ut++]=sl,lt[ut++]=nl,nl=e,sl=a}function Ki(e,a,t){Ae[De++]=Ze,Ae[De++]=Ye,Ae[De++]=Na,Na=e;var r=Ze;e=Ye;var o=32-Ne(r)-1;r&=~(1<<o),t+=1;var l=32-Ne(a)+o;if(30<l){var u=o-o%5;l=(r&(1<<u)-1).toString(32),r>>=u,o-=u,Ze=1<<32-Ne(a)+o|t<<o|r,Ye=l+e}else Ze=1<<l|t<<o|r,Ye=e}function Rn(e){e.return!==null&&(Ta(e,1),Ki(e,1,0))}function On(e){for(;e===nl;)nl=lt[--ut],lt[ut]=null,sl=lt[--ut],lt[ut]=null;for(;e===Na;)Na=Ae[--De],Ae[De]=null,Ye=Ae[--De],Ae[De]=null,Ze=Ae[--De],Ae[De]=null}var ye=null,Ce=null,V=!1,He=null;function Qi(e,a){var t=Fe(5,null,null,0);t.elementType="DELETED",t.stateNode=a,t.return=e,a=e.deletions,a===null?(e.deletions=[t],e.flags|=16):a.push(t)}function kd(e,a){switch(e.tag){case 5:var t=e.type;return a=a.nodeType!==1||t.toLowerCase()!==a.nodeName.toLowerCase()?null:a,a!==null?(e.stateNode=a,ye=e,Ce=Ia(a.firstChild),!0):!1;case 6:return a=e.pendingProps===""||a.nodeType!==3?null:a,a!==null?(e.stateNode=a,ye=e,Ce=null,!0):!1;case 13:return a=a.nodeType!==8?null:a,a!==null?(t=Na!==null?{id:Ze,overflow:Ye}:null,e.memoizedState={dehydrated:a,treeContext:t,retryLane:1073741824},t=Fe(18,null,null,0),t.stateNode=a,t.return=e,e.child=t,ye=e,Ce=null,!0):!1;default:return!1}}function Yu(e){return(e.mode&1)!==0&&(e.flags&128)===0}function Ju(e){if(V){var a=Ce;if(a){var t=a;if(!kd(e,a)){if(Yu(e))throw Error(I(418));a=Ia(t.nextSibling);var r=ye;a&&kd(e,a)?Qi(r,t):(e.flags=e.flags&-4097|2,V=!1,ye=e)}}else{if(Yu(e))throw Error(I(418));e.flags=e.flags&-4097|2,V=!1,ye=e}}}function Pd(e){for(e=e.return;e!==null&&e.tag!==5&&e.tag!==3&&e.tag!==13;)e=e.return;ye=e}function Oo(e){if(e!==ye)return!1;if(!V)return Pd(e),V=!0,!1;var a;if((a=e.tag!==3)&&!(a=e.tag!==5)&&(a=e.type,a=a!=="head"&&a!=="body"&&!Ku(e.type,e.memoizedProps)),a&&(a=Ce)){if(Yu(e))throw $i(),Error(I(418));for(;a;)Qi(e,a),a=Ia(a.nextSibling)}if(Pd(e),e.tag===13){if(e=e.memoizedState,e=e!==null?e.dehydrated:null,!e)throw Error(I(317));e:{for(e=e.nextSibling,a=0;e;){if(e.nodeType===8){var t=e.data;if(t==="/$"){if(a===0){Ce=Ia(e.nextSibling);break e}a--}else t!=="$"&&t!=="$!"&&t!=="$?"||a++}e=e.nextSibling}Ce=null}}else Ce=ye?Ia(e.stateNode.nextSibling):null;return!0}function $i(){for(var e=Ce;e;)e=Ia(e.nextSibling)}function xt(){Ce=ye=null,V=!1}function Un(e){He===null?He=[e]:He.push(e)}var um=oa.ReactCurrentBatchConfig;function bt(e,a,t){if(e=t.ref,e!==null&&typeof e!="function"&&typeof e!="object"){if(t._owner){if(t=t._owner,t){if(t.tag!==1)throw Error(I(309));var r=t.stateNode}if(!r)throw Error(I(147,e));var o=r,l=""+e;return a!==null&&a.ref!==null&&typeof a.ref=="function"&&a.ref._stringRef===l?a.ref:(a=function(u){var n=o.refs;u===null?delete n[l]:n[l]=u},a._stringRef=l,a)}if(typeof e!="string")throw Error(I(284));if(!t._owner)throw Error(I(290,e))}return e}function Uo(e,a){throw e=Object.prototype.toString.call(a),Error(I(31,e==="[object Object]"?"object with keys {"+Object.keys(a).join(", ")+"}":e))}function Md(e){var a=e._init;return a(e._payload)}function Zi(e){function a(c,d){if(e){var p=c.deletions;p===null?(c.deletions=[d],c.flags|=16):p.push(d)}}function t(c,d){if(!e)return null;for(;d!==null;)a(c,d),d=d.sibling;return null}function r(c,d){for(c=new Map;d!==null;)d.key!==null?c.set(d.key,d):c.set(d.index,d),d=d.sibling;return c}function o(c,d){return c=Sa(c,d),c.index=0,c.sibling=null,c}function l(c,d,p){return c.index=p,e?(p=c.alternate,p!==null?(p=p.index,p<d?(c.flags|=2,d):p):(c.flags|=2,d)):(c.flags|=1048576,d)}function u(c){return e&&c.alternate===null&&(c.flags|=2),c}function n(c,d,p,x){return d===null||d.tag!==6?(d=Su(p,c.mode,x),d.return=c,d):(d=o(d,p),d.return=c,d)}function s(c,d,p,x){var k=p.type;return k===Ja?h(c,d,p.props.children,x,p.key):d!==null&&(d.elementType===k||typeof k=="object"&&k!==null&&k.$$typeof===ia&&Md(k)===d.type)?(x=o(d,p.props),x.ref=bt(c,d,p),x.return=c,x):(x=Qo(p.type,p.key,p.props,null,c.mode,x),x.ref=bt(c,d,p),x.return=c,x)}function f(c,d,p,x){return d===null||d.tag!==4||d.stateNode.containerInfo!==p.containerInfo||d.stateNode.implementation!==p.implementation?(d=wu(p,c.mode,x),d.return=c,d):(d=o(d,p.children||[]),d.return=c,d)}function h(c,d,p,x,k){return d===null||d.tag!==7?(d=qa(p,c.mode,x,k),d.return=c,d):(d=o(d,p),d.return=c,d)}function L(c,d,p){if(typeof d=="string"&&d!==""||typeof d=="number")return d=Su(""+d,c.mode,p),d.return=c,d;if(typeof d=="object"&&d!==null){switch(d.$$typeof){case yo:return p=Qo(d.type,d.key,d.props,null,c.mode,p),p.ref=bt(c,null,d),p.return=c,p;case Ya:return d=wu(d,c.mode,p),d.return=c,d;case ia:var x=d._init;return L(c,x(d._payload),p)}if($t(d)||_t(d))return d=qa(d,c.mode,p,null),d.return=c,d;Uo(c,d)}return null}function g(c,d,p,x){var k=d!==null?d.key:null;if(typeof p=="string"&&p!==""||typeof p=="number")return k!==null?null:n(c,d,""+p,x);if(typeof p=="object"&&p!==null){switch(p.$$typeof){case yo:return p.key===k?s(c,d,p,x):null;case Ya:return p.key===k?f(c,d,p,x):null;case ia:return k=p._init,g(c,d,k(p._payload),x)}if($t(p)||_t(p))return k!==null?null:h(c,d,p,x,null);Uo(c,p)}return null}function v(c,d,p,x,k){if(typeof x=="string"&&x!==""||typeof x=="number")return c=c.get(p)||null,n(d,c,""+x,k);if(typeof x=="object"&&x!==null){switch(x.$$typeof){case yo:return c=c.get(x.key===null?p:x.key)||null,s(d,c,x,k);case Ya:return c=c.get(x.key===null?p:x.key)||null,f(d,c,x,k);case ia:var D=x._init;return v(c,d,p,D(x._payload),k)}if($t(x)||_t(x))return c=c.get(p)||null,h(d,c,x,k,null);Uo(d,x)}return null}function y(c,d,p,x){for(var k=null,D=null,F=d,M=d=0,U=null;F!==null&&M<p.length;M++){F.index>M?(U=F,F=null):U=F.sibling;var B=g(c,F,p[M],x);if(B===null){F===null&&(F=U);break}e&&F&&B.alternate===null&&a(c,F),d=l(B,d,M),D===null?k=B:D.sibling=B,D=B,F=U}if(M===p.length)return t(c,F),V&&Ta(c,M),k;if(F===null){for(;M<p.length;M++)F=L(c,p[M],x),F!==null&&(d=l(F,d,M),D===null?k=F:D.sibling=F,D=F);return V&&Ta(c,M),k}for(F=r(c,F);M<p.length;M++)U=v(F,c,M,p[M],x),U!==null&&(e&&U.alternate!==null&&F.delete(U.key===null?M:U.key),d=l(U,d,M),D===null?k=U:D.sibling=U,D=U);return e&&F.forEach(function(ke){return a(c,ke)}),V&&Ta(c,M),k}function S(c,d,p,x){var k=_t(p);if(typeof k!="function")throw Error(I(150));if(p=k.call(p),p==null)throw Error(I(151));for(var D=k=null,F=d,M=d=0,U=null,B=p.next();F!==null&&!B.done;M++,B=p.next()){F.index>M?(U=F,F=null):U=F.sibling;var ke=g(c,F,B.value,x);if(ke===null){F===null&&(F=U);break}e&&F&&ke.alternate===null&&a(c,F),d=l(ke,d,M),D===null?k=ke:D.sibling=ke,D=ke,F=U}if(B.done)return t(c,F),V&&Ta(c,M),k;if(F===null){for(;!B.done;M++,B=p.next())B=L(c,B.value,x),B!==null&&(d=l(B,d,M),D===null?k=B:D.sibling=B,D=B);return V&&Ta(c,M),k}for(F=r(c,F);!B.done;M++,B=p.next())B=v(F,c,M,B.value,x),B!==null&&(e&&B.alternate!==null&&F.delete(B.key===null?M:B.key),d=l(B,d,M),D===null?k=B:D.sibling=B,D=B);return e&&F.forEach(function(Yr){return a(c,Yr)}),V&&Ta(c,M),k}function O(c,d,p,x){if(typeof p=="object"&&p!==null&&p.type===Ja&&p.key===null&&(p=p.props.children),typeof p=="object"&&p!==null){switch(p.$$typeof){case yo:e:{for(var k=p.key,D=d;D!==null;){if(D.key===k){if(k=p.type,k===Ja){if(D.tag===7){t(c,D.sibling),d=o(D,p.props.children),d.return=c,c=d;break e}}else if(D.elementType===k||typeof k=="object"&&k!==null&&k.$$typeof===ia&&Md(k)===D.type){t(c,D.sibling),d=o(D,p.props),d.ref=bt(c,D,p),d.return=c,c=d;break e}t(c,D);break}else a(c,D);D=D.sibling}p.type===Ja?(d=qa(p.props.children,c.mode,x,p.key),d.return=c,c=d):(x=Qo(p.type,p.key,p.props,null,c.mode,x),x.ref=bt(c,d,p),x.return=c,c=x)}return u(c);case Ya:e:{for(D=p.key;d!==null;){if(d.key===D)if(d.tag===4&&d.stateNode.containerInfo===p.containerInfo&&d.stateNode.implementation===p.implementation){t(c,d.sibling),d=o(d,p.children||[]),d.return=c,c=d;break e}else{t(c,d);break}else a(c,d);d=d.sibling}d=wu(p,c.mode,x),d.return=c,c=d}return u(c);case ia:return D=p._init,O(c,d,D(p._payload),x)}if($t(p))return y(c,d,p,x);if(_t(p))return S(c,d,p,x);Uo(c,p)}return typeof p=="string"&&p!==""||typeof p=="number"?(p=""+p,d!==null&&d.tag===6?(t(c,d.sibling),d=o(d,p),d.return=c,c=d):(t(c,d),d=Su(p,c.mode,x),d.return=c,c=d),u(c)):t(c,d)}return O}var It=Zi(!0),Yi=Zi(!1),dl=Ma(null),il=null,nt=null,zn=null;function qn(){zn=nt=il=null}function Hn(e){var a=dl.current;_(dl),e._currentValue=a}function en(e,a,t){for(;e!==null;){var r=e.alternate;if((e.childLanes&a)!==a?(e.childLanes|=a,r!==null&&(r.childLanes|=a)):r!==null&&(r.childLanes&a)!==a&&(r.childLanes|=a),e===t)break;e=e.return}}function mt(e,a){il=e,zn=nt=null,e=e.dependencies,e!==null&&e.firstContext!==null&&((e.lanes&a)!==0&&(he=!0),e.firstContext=null)}function Te(e){var a=e._currentValue;if(zn!==e)if(e={context:e,memoizedValue:a,next:null},nt===null){if(il===null)throw Error(I(308));nt=e,il.dependencies={lanes:0,firstContext:e}}else nt=nt.next=e;return a}var Oa=null;function Nn(e){Oa===null?Oa=[e]:Oa.push(e)}function Ji(e,a,t,r){var o=a.interleaved;return o===null?(t.next=t,Nn(a)):(t.next=o.next,o.next=t),a.interleaved=t,ta(e,r)}function ta(e,a){e.lanes|=a;var t=e.alternate;for(t!==null&&(t.lanes|=a),t=e,e=e.return;e!==null;)e.childLanes|=a,t=e.alternate,t!==null&&(t.childLanes|=a),t=e,e=e.return;return t.tag===3?t.stateNode:null}var fa=!1;function _n(e){e.updateQueue={baseState:e.memoizedState,firstBaseUpdate:null,lastBaseUpdate:null,shared:{pending:null,interleaved:null,lanes:0},effects:null}}function ef(e,a){e=e.updateQueue,a.updateQueue===e&&(a.updateQueue={baseState:e.baseState,firstBaseUpdate:e.firstBaseUpdate,lastBaseUpdate:e.lastBaseUpdate,shared:e.shared,effects:e.effects})}function Je(e,a){return{eventTime:e,lane:a,tag:0,payload:null,callback:null,next:null}}function Ca(e,a,t){var r=e.updateQueue;if(r===null)return null;if(r=r.shared,(R&2)!==0){var o=r.pending;return o===null?a.next=a:(a.next=o.next,o.next=a),r.pending=a,ta(e,t)}return o=r.interleaved,o===null?(a.next=a,Nn(r)):(a.next=o.next,o.next=a),r.interleaved=a,ta(e,t)}function Wo(e,a,t){if(a=a.updateQueue,a!==null&&(a=a.shared,(t&4194240)!==0)){var r=a.lanes;r&=e.pendingLanes,t|=r,a.lanes=t,Pn(e,t)}}function Ad(e,a){var t=e.updateQueue,r=e.alternate;if(r!==null&&(r=r.updateQueue,t===r)){var o=null,l=null;if(t=t.firstBaseUpdate,t!==null){do{var u={eventTime:t.eventTime,lane:t.lane,tag:t.tag,payload:t.payload,callback:t.callback,next:null};l===null?o=l=u:l=l.next=u,t=t.next}while(t!==null);l===null?o=l=a:l=l.next=a}else o=l=a;t={baseState:r.baseState,firstBaseUpdate:o,lastBaseUpdate:l,shared:r.shared,effects:r.effects},e.updateQueue=t;return}e=t.lastBaseUpdate,e===null?t.firstBaseUpdate=a:e.next=a,t.lastBaseUpdate=a}function fl(e,a,t,r){var o=e.updateQueue;fa=!1;var l=o.firstBaseUpdate,u=o.lastBaseUpdate,n=o.shared.pending;if(n!==null){o.shared.pending=null;var s=n,f=s.next;s.next=null,u===null?l=f:u.next=f,u=s;var h=e.alternate;h!==null&&(h=h.updateQueue,n=h.lastBaseUpdate,n!==u&&(n===null?h.firstBaseUpdate=f:n.next=f,h.lastBaseUpdate=s))}if(l!==null){var L=o.baseState;u=0,h=f=s=null,n=l;do{var g=n.lane,v=n.eventTime;if((r&g)===g){h!==null&&(h=h.next={eventTime:v,lane:0,tag:n.tag,payload:n.payload,callback:n.callback,next:null});e:{var y=e,S=n;switch(g=a,v=t,S.tag){case 1:if(y=S.payload,typeof y=="function"){L=y.call(v,L,g);break e}L=y;break e;case 3:y.flags=y.flags&-65537|128;case 0:if(y=S.payload,g=typeof y=="function"?y.call(v,L,g):y,g==null)break e;L=b({},L,g);break e;case 2:fa=!0}}n.callback!==null&&n.lane!==0&&(e.flags|=64,g=o.effects,g===null?o.effects=[n]:g.push(n))}else v={eventTime:v,lane:g,tag:n.tag,payload:n.payload,callback:n.callback,next:null},h===null?(f=h=v,s=L):h=h.next=v,u|=g;if(n=n.next,n===null){if(n=o.shared.pending,n===null)break;g=n,n=g.next,g.next=null,o.lastBaseUpdate=g,o.shared.pending=null}}while(!0);if(h===null&&(s=L),o.baseState=s,o.firstBaseUpdate=f,o.lastBaseUpdate=h,a=o.shared.interleaved,a!==null){o=a;do u|=o.lane,o=o.next;while(o!==a)}else l===null&&(o.shared.lanes=0);Va|=u,e.lanes=u,e.memoizedState=L}}function Dd(e,a,t){if(e=a.effects,a.effects=null,e!==null)for(a=0;a<e.length;a++){var r=e[a],o=r.callback;if(o!==null){if(r.callback=null,r=t,typeof o!="function")throw Error(I(191,o));o.call(r)}}}var Ar={},Ke=Ma(Ar),Ir=Ma(Ar),Cr=Ma(Ar);function Ua(e){if(e===Ar)throw Error(I(174));return e}function Vn(e,a){switch(H(Cr,a),H(Ir,e),H(Ke,Ar),e=a.nodeType,e){case 9:case 11:a=(a=a.documentElement)?a.namespaceURI:Ru(null,"");break;default:e=e===8?a.parentNode:a,a=e.namespaceURI||null,e=e.tagName,a=Ru(a,e)}_(Ke),H(Ke,a)}function Ct(){_(Ke),_(Ir),_(Cr)}function af(e){Ua(Cr.current);var a=Ua(Ke.current),t=Ru(a,e.type);a!==t&&(H(Ir,e),H(Ke,t))}function Wn(e){Ir.current===e&&(_(Ke),_(Ir))}var W=Ma(0);function cl(e){for(var a=e;a!==null;){if(a.tag===13){var t=a.memoizedState;if(t!==null&&(t=t.dehydrated,t===null||t.data==="$?"||t.data==="$!"))return a}else if(a.tag===19&&a.memoizedProps.revealOrder!==void 0){if((a.flags&128)!==0)return a}else if(a.child!==null){a.child.return=a,a=a.child;continue}if(a===e)break;for(;a.sibling===null;){if(a.return===null||a.return===e)return null;a=a.return}a.sibling.return=a.return,a=a.sibling}return null}var Lu=[];function Gn(){for(var e=0;e<Lu.length;e++)Lu[e]._workInProgressVersionPrimary=null;Lu.length=0}var Go=oa.ReactCurrentDispatcher,xu=oa.ReactCurrentBatchConfig,_a=0,G=null,Y=null,ee=null,pl=!1,or=!1,yr=0,nm=0;function ue(){throw Error(I(321))}function bn(e,a){if(a===null)return!1;for(var t=0;t<a.length&&t<e.length;t++)if(!Ve(e[t],a[t]))return!1;return!0}function jn(e,a,t,r,o,l){if(_a=l,G=a,a.memoizedState=null,a.updateQueue=null,a.lanes=0,Go.current=e===null||e.memoizedState===null?fm:cm,e=t(r,o),or){l=0;do{if(or=!1,yr=0,25<=l)throw Error(I(301));l+=1,ee=Y=null,a.updateQueue=null,Go.current=pm,e=t(r,o)}while(or)}if(Go.current=ml,a=Y!==null&&Y.next!==null,_a=0,ee=Y=G=null,pl=!1,a)throw Error(I(300));return e}function Xn(){var e=yr!==0;return yr=0,e}function be(){var e={memoizedState:null,baseState:null,baseQueue:null,queue:null,next:null};return ee===null?G.memoizedState=ee=e:ee=ee.next=e,ee}function Ee(){if(Y===null){var e=G.alternate;e=e!==null?e.memoizedState:null}else e=Y.next;var a=ee===null?G.memoizedState:ee.next;if(a!==null)ee=a,Y=e;else{if(e===null)throw Error(I(310));Y=e,e={memoizedState:Y.memoizedState,baseState:Y.baseState,baseQueue:Y.baseQueue,queue:Y.queue,next:null},ee===null?G.memoizedState=ee=e:ee=ee.next=e}return ee}function vr(e,a){return typeof a=="function"?a(e):a}function Iu(e){var a=Ee(),t=a.queue;if(t===null)throw Error(I(311));t.lastRenderedReducer=e;var r=Y,o=r.baseQueue,l=t.pending;if(l!==null){if(o!==null){var u=o.next;o.next=l.next,l.next=u}r.baseQueue=o=l,t.pending=null}if(o!==null){l=o.next,r=r.baseState;var n=u=null,s=null,f=l;do{var h=f.lane;if((_a&h)===h)s!==null&&(s=s.next={lane:0,action:f.action,hasEagerState:f.hasEagerState,eagerState:f.eagerState,next:null}),r=f.hasEagerState?f.eagerState:e(r,f.action);else{var L={lane:h,action:f.action,hasEagerState:f.hasEagerState,eagerState:f.eagerState,next:null};s===null?(n=s=L,u=r):s=s.next=L,G.lanes|=h,Va|=h}f=f.next}while(f!==null&&f!==l);s===null?u=r:s.next=n,Ve(r,a.memoizedState)||(he=!0),a.memoizedState=r,a.baseState=u,a.baseQueue=s,t.lastRenderedState=r}if(e=t.interleaved,e!==null){o=e;do l=o.lane,G.lanes|=l,Va|=l,o=o.next;while(o!==e)}else o===null&&(t.lanes=0);return[a.memoizedState,t.dispatch]}function Cu(e){var a=Ee(),t=a.queue;if(t===null)throw Error(I(311));t.lastRenderedReducer=e;var r=t.dispatch,o=t.pending,l=a.memoizedState;if(o!==null){t.pending=null;var u=o=o.next;do l=e(l,u.action),u=u.next;while(u!==o);Ve(l,a.memoizedState)||(he=!0),a.memoizedState=l,a.baseQueue===null&&(a.baseState=l),t.lastRenderedState=l}return[l,r]}function tf(){}function rf(e,a){var t=G,r=Ee(),o=a(),l=!Ve(r.memoizedState,o);if(l&&(r.memoizedState=o,he=!0),r=r.queue,Kn(uf.bind(null,t,r,e),[e]),r.getSnapshot!==a||l||ee!==null&&ee.memoizedState.tag&1){if(t.flags|=2048,Sr(9,lf.bind(null,t,r,o,a),void 0,null),ae===null)throw Error(I(349));(_a&30)!==0||of(t,a,o)}return o}function of(e,a,t){e.flags|=16384,e={getSnapshot:a,value:t},a=G.updateQueue,a===null?(a={lastEffect:null,stores:null},G.updateQueue=a,a.stores=[e]):(t=a.stores,t===null?a.stores=[e]:t.push(e))}function lf(e,a,t,r){a.value=t,a.getSnapshot=r,nf(a)&&sf(e)}function uf(e,a,t){return t(function(){nf(a)&&sf(e)})}function nf(e){var a=e.getSnapshot;e=e.value;try{var t=a();return!Ve(e,t)}catch{return!0}}function sf(e){var a=ta(e,1);a!==null&&_e(a,e,1,-1)}function Fd(e){var a=be();return typeof e=="function"&&(e=e()),a.memoizedState=a.baseState=e,e={pending:null,interleaved:null,lanes:0,dispatch:null,lastRenderedReducer:vr,lastRenderedState:e},a.queue=e,e=e.dispatch=im.bind(null,G,e),[a.memoizedState,e]}function Sr(e,a,t,r){return e={tag:e,create:a,destroy:t,deps:r,next:null},a=G.updateQueue,a===null?(a={lastEffect:null,stores:null},G.updateQueue=a,a.lastEffect=e.next=e):(t=a.lastEffect,t===null?a.lastEffect=e.next=e:(r=t.next,t.next=e,e.next=r,a.lastEffect=e)),e}function df(){return Ee().memoizedState}function bo(e,a,t,r){var o=be();G.flags|=e,o.memoizedState=Sr(1|a,t,void 0,r===void 0?null:r)}function Pl(e,a,t,r){var o=Ee();r=r===void 0?null:r;var l=void 0;if(Y!==null){var u=Y.memoizedState;if(l=u.destroy,r!==null&&bn(r,u.deps)){o.memoizedState=Sr(a,t,l,r);return}}G.flags|=e,o.memoizedState=Sr(1|a,t,l,r)}function Bd(e,a){return bo(8390656,8,e,a)}function Kn(e,a){return Pl(2048,8,e,a)}function ff(e,a){return Pl(4,2,e,a)}function cf(e,a){return Pl(4,4,e,a)}function pf(e,a){if(typeof a=="function")return e=e(),a(e),function(){a(null)};if(a!=null)return e=e(),a.current=e,function(){a.current=null}}function mf(e,a,t){return t=t!=null?t.concat([e]):null,Pl(4,4,pf.bind(null,a,e),t)}function Qn(){}function hf(e,a){var t=Ee();a=a===void 0?null:a;var r=t.memoizedState;return r!==null&&a!==null&&bn(a,r[1])?r[0]:(t.memoizedState=[e,a],e)}function gf(e,a){var t=Ee();a=a===void 0?null:a;var r=t.memoizedState;return r!==null&&a!==null&&bn(a,r[1])?r[0]:(e=e(),t.memoizedState=[e,a],e)}function Lf(e,a,t){return(_a&21)===0?(e.baseState&&(e.baseState=!1,he=!0),e.memoizedState=t):(Ve(t,a)||(t=yi(),G.lanes|=t,Va|=t,e.baseState=!0),a)}function sm(e,a){var t=z;z=t!==0&&4>t?t:4,e(!0);var r=xu.transition;xu.transition={};try{e(!1),a()}finally{z=t,xu.transition=r}}function xf(){return Ee().memoizedState}function dm(e,a,t){var r=va(e);if(t={lane:r,action:t,hasEagerState:!1,eagerState:null,next:null},If(e))Cf(a,t);else if(t=Ji(e,a,t,r),t!==null){var o=ce();_e(t,e,r,o),yf(t,a,r)}}function im(e,a,t){var r=va(e),o={lane:r,action:t,hasEagerState:!1,eagerState:null,next:null};if(If(e))Cf(a,o);else{var l=e.alternate;if(e.lanes===0&&(l===null||l.lanes===0)&&(l=a.lastRenderedReducer,l!==null))try{var u=a.lastRenderedState,n=l(u,t);if(o.hasEagerState=!0,o.eagerState=n,Ve(n,u)){var s=a.interleaved;s===null?(o.next=o,Nn(a)):(o.next=s.next,s.next=o),a.interleaved=o;return}}catch{}finally{}t=Ji(e,a,o,r),t!==null&&(o=ce(),_e(t,e,r,o),yf(t,a,r))}}function If(e){var a=e.alternate;return e===G||a!==null&&a===G}function Cf(e,a){or=pl=!0;var t=e.pending;t===null?a.next=a:(a.next=t.next,t.next=a),e.pending=a}function yf(e,a,t){if((t&4194240)!==0){var r=a.lanes;r&=e.pendingLanes,t|=r,a.lanes=t,Pn(e,t)}}var ml={readContext:Te,useCallback:ue,useContext:ue,useEffect:ue,useImperativeHandle:ue,useInsertionEffect:ue,useLayoutEffect:ue,useMemo:ue,useReducer:ue,useRef:ue,useState:ue,useDebugValue:ue,useDeferredValue:ue,useTransition:ue,useMutableSource:ue,useSyncExternalStore:ue,useId:ue,unstable_isNewReconciler:!1},fm={readContext:Te,useCallback:function(e,a){return be().memoizedState=[e,a===void 0?null:a],e},useContext:Te,useEffect:Bd,useImperativeHandle:function(e,a,t){return t=t!=null?t.concat([e]):null,bo(4194308,4,pf.bind(null,a,e),t)},useLayoutEffect:function(e,a){return bo(4194308,4,e,a)},useInsertionEffect:function(e,a){return bo(4,2,e,a)},useMemo:function(e,a){var t=be();return a=a===void 0?null:a,e=e(),t.memoizedState=[e,a],e},useReducer:function(e,a,t){var r=be();return a=t!==void 0?t(a):a,r.memoizedState=r.baseState=a,e={pending:null,interleaved:null,lanes:0,dispatch:null,lastRenderedReducer:e,lastRenderedState:a},r.queue=e,e=e.dispatch=dm.bind(null,G,e),[r.memoizedState,e]},useRef:function(e){var a=be();return e={current:e},a.memoizedState=e},useState:Fd,useDebugValue:Qn,useDeferredValue:function(e){return be().memoizedState=e},useTransition:function(){var e=Fd(!1),a=e[0];return e=sm.bind(null,e[1]),be().memoizedState=e,[a,e]},useMutableSource:function(){},useSyncExternalStore:function(e,a,t){var r=G,o=be();if(V){if(t===void 0)throw Error(I(407));t=t()}else{if(t=a(),ae===null)throw Error(I(349));(_a&30)!==0||of(r,a,t)}o.memoizedState=t;var l={value:t,getSnapshot:a};return o.queue=l,Bd(uf.bind(null,r,l,e),[e]),r.flags|=2048,Sr(9,lf.bind(null,r,l,t,a),void 0,null),t},useId:function(){var e=be(),a=ae.identifierPrefix;if(V){var t=Ye,r=Ze;t=(r&~(1<<32-Ne(r)-1)).toString(32)+t,a=":"+a+"R"+t,t=yr++,0<t&&(a+="H"+t.toString(32)),a+=":"}else t=nm++,a=":"+a+"r"+t.toString(32)+":";return e.memoizedState=a},unstable_isNewReconciler:!1},cm={readContext:Te,useCallback:hf,useContext:Te,useEffect:Kn,useImperativeHandle:mf,useInsertionEffect:ff,useLayoutEffect:cf,useMemo:gf,useReducer:Iu,useRef:df,useState:function(){return Iu(vr)},useDebugValue:Qn,useDeferredValue:function(e){var a=Ee();return Lf(a,Y.memoizedState,e)},useTransition:function(){var e=Iu(vr)[0],a=Ee().memoizedState;return[e,a]},useMutableSource:tf,useSyncExternalStore:rf,useId:xf,unstable_isNewReconciler:!1},pm={readContext:Te,useCallback:hf,useContext:Te,useEffect:Kn,useImperativeHandle:mf,useInsertionEffect:ff,useLayoutEffect:cf,useMemo:gf,useReducer:Cu,useRef:df,useState:function(){return Cu(vr)},useDebugValue:Qn,useDeferredValue:function(e){var a=Ee();return Y===null?a.memoizedState=e:Lf(a,Y.memoizedState,e)},useTransition:function(){var e=Cu(vr)[0],a=Ee().memoizedState;return[e,a]},useMutableSource:tf,useSyncExternalStore:rf,useId:xf,unstable_isNewReconciler:!1};function ze(e,a){if(e&&e.defaultProps){a=b({},a),e=e.defaultProps;for(var t in e)a[t]===void 0&&(a[t]=e[t]);return a}return a}function an(e,a,t,r){a=e.memoizedState,t=t(r,a),t=t==null?a:b({},a,t),e.memoizedState=t,e.lanes===0&&(e.updateQueue.baseState=t)}var Ml={isMounted:function(e){return(e=e._reactInternals)?ba(e)===e:!1},enqueueSetState:function(e,a,t){e=e._reactInternals;var r=ce(),o=va(e),l=Je(r,o);l.payload=a,t!=null&&(l.callback=t),a=Ca(e,l,o),a!==null&&(_e(a,e,o,r),Wo(a,e,o))},enqueueReplaceState:function(e,a,t){e=e._reactInternals;var r=ce(),o=va(e),l=Je(r,o);l.tag=1,l.payload=a,t!=null&&(l.callback=t),a=Ca(e,l,o),a!==null&&(_e(a,e,o,r),Wo(a,e,o))},enqueueForceUpdate:function(e,a){e=e._reactInternals;var t=ce(),r=va(e),o=Je(t,r);o.tag=2,a!=null&&(o.callback=a),a=Ca(e,o,r),a!==null&&(_e(a,e,r,t),Wo(a,e,r))}};function Td(e,a,t,r,o,l,u){return e=e.stateNode,typeof e.shouldComponentUpdate=="function"?e.shouldComponentUpdate(r,l,u):a.prototype&&a.prototype.isPureReactComponent?!hr(t,r)||!hr(o,l):!0}function vf(e,a,t){var r=!1,o=ka,l=a.contextType;return typeof l=="object"&&l!==null?l=Te(l):(o=Le(a)?Ha:de.current,r=a.contextTypes,l=(r=r!=null)?Lt(e,o):ka),a=new a(t,l),e.memoizedState=a.state!==null&&a.state!==void 0?a.state:null,a.updater=Ml,e.stateNode=a,a._reactInternals=e,r&&(e=e.stateNode,e.__reactInternalMemoizedUnmaskedChildContext=o,e.__reactInternalMemoizedMaskedChildContext=l),a}function Ed(e,a,t,r){e=a.state,typeof a.componentWillReceiveProps=="function"&&a.componentWillReceiveProps(t,r),typeof a.UNSAFE_componentWillReceiveProps=="function"&&a.UNSAFE_componentWillReceiveProps(t,r),a.state!==e&&Ml.enqueueReplaceState(a,a.state,null)}function tn(e,a,t,r){var o=e.stateNode;o.props=t,o.state=e.memoizedState,o.refs={},_n(e);var l=a.contextType;typeof l=="object"&&l!==null?o.context=Te(l):(l=Le(a)?Ha:de.current,o.context=Lt(e,l)),o.state=e.memoizedState,l=a.getDerivedStateFromProps,typeof l=="function"&&(an(e,a,l,t),o.state=e.memoizedState),typeof a.getDerivedStateFromProps=="function"||typeof o.getSnapshotBeforeUpdate=="function"||typeof o.UNSAFE_componentWillMount!="function"&&typeof o.componentWillMount!="function"||(a=o.state,typeof o.componentWillMount=="function"&&o.componentWillMount(),typeof o.UNSAFE_componentWillMount=="function"&&o.UNSAFE_componentWillMount(),a!==o.state&&Ml.enqueueReplaceState(o,o.state,null),fl(e,t,o,r),o.state=e.memoizedState),typeof o.componentDidMount=="function"&&(e.flags|=4194308)}function yt(e,a){try{var t="",r=a;do t+=Wc(r),r=r.return;while(r);var o=t}catch(l){o=`
Error generating stack: `+l.message+`
`+l.stack}return{value:e,source:a,stack:o,digest:null}}function yu(e,a,t){return{value:e,source:null,stack:t??null,digest:a??null}}function rn(e,a){try{console.error(a.value)}catch(t){setTimeout(function(){throw t})}}var mm=typeof WeakMap=="function"?WeakMap:Map;function Sf(e,a,t){t=Je(-1,t),t.tag=3,t.payload={element:null};var r=a.value;return t.callback=function(){gl||(gl=!0,mn=r),rn(e,a)},t}function wf(e,a,t){t=Je(-1,t),t.tag=3;var r=e.type.getDerivedStateFromError;if(typeof r=="function"){var o=a.value;t.payload=function(){return r(o)},t.callback=function(){rn(e,a)}}var l=e.stateNode;return l!==null&&typeof l.componentDidCatch=="function"&&(t.callback=function(){rn(e,a),typeof r!="function"&&(ya===null?ya=new Set([this]):ya.add(this));var u=a.stack;this.componentDidCatch(a.value,{componentStack:u!==null?u:""})}),t}function Rd(e,a,t){var r=e.pingCache;if(r===null){r=e.pingCache=new mm;var o=new Set;r.set(a,o)}else o=r.get(a),o===void 0&&(o=new Set,r.set(a,o));o.has(t)||(o.add(t),e=Am.bind(null,e,a,t),a.then(e,e))}function Od(e){do{var a;if((a=e.tag===13)&&(a=e.memoizedState,a=a!==null?a.dehydrated!==null:!0),a)return e;e=e.return}while(e!==null);return null}function Ud(e,a,t,r,o){return(e.mode&1)===0?(e===a?e.flags|=65536:(e.flags|=128,t.flags|=131072,t.flags&=-52805,t.tag===1&&(t.alternate===null?t.tag=17:(a=Je(-1,1),a.tag=2,Ca(t,a,1))),t.lanes|=1),e):(e.flags|=65536,e.lanes=o,e)}var hm=oa.ReactCurrentOwner,he=!1;function fe(e,a,t,r){a.child=e===null?Yi(a,null,t,r):It(a,e.child,t,r)}function zd(e,a,t,r,o){t=t.render;var l=a.ref;return mt(a,o),r=jn(e,a,t,r,l,o),t=Xn(),e!==null&&!he?(a.updateQueue=e.updateQueue,a.flags&=-2053,e.lanes&=~o,ra(e,a,o)):(V&&t&&Rn(a),a.flags|=1,fe(e,a,r,o),a.child)}function qd(e,a,t,r,o){if(e===null){var l=t.type;return typeof l=="function"&&!rs(l)&&l.defaultProps===void 0&&t.compare===null&&t.defaultProps===void 0?(a.tag=15,a.type=l,kf(e,a,l,r,o)):(e=Qo(t.type,null,r,a,a.mode,o),e.ref=a.ref,e.return=a,a.child=e)}if(l=e.child,(e.lanes&o)===0){var u=l.memoizedProps;if(t=t.compare,t=t!==null?t:hr,t(u,r)&&e.ref===a.ref)return ra(e,a,o)}return a.flags|=1,e=Sa(l,r),e.ref=a.ref,e.return=a,a.child=e}function kf(e,a,t,r,o){if(e!==null){var l=e.memoizedProps;if(hr(l,r)&&e.ref===a.ref)if(he=!1,a.pendingProps=r=l,(e.lanes&o)!==0)(e.flags&131072)!==0&&(he=!0);else return a.lanes=e.lanes,ra(e,a,o)}return on(e,a,t,r,o)}function Pf(e,a,t){var r=a.pendingProps,o=r.children,l=e!==null?e.memoizedState:null;if(r.mode==="hidden")if((a.mode&1)===0)a.memoizedState={baseLanes:0,cachePool:null,transitions:null},H(dt,Ie),Ie|=t;else{if((t&1073741824)===0)return e=l!==null?l.baseLanes|t:t,a.lanes=a.childLanes=1073741824,a.memoizedState={baseLanes:e,cachePool:null,transitions:null},a.updateQueue=null,H(dt,Ie),Ie|=e,null;a.memoizedState={baseLanes:0,cachePool:null,transitions:null},r=l!==null?l.baseLanes:t,H(dt,Ie),Ie|=r}else l!==null?(r=l.baseLanes|t,a.memoizedState=null):r=t,H(dt,Ie),Ie|=r;return fe(e,a,o,t),a.child}function Mf(e,a){var t=a.ref;(e===null&&t!==null||e!==null&&e.ref!==t)&&(a.flags|=512,a.flags|=2097152)}function on(e,a,t,r,o){var l=Le(t)?Ha:de.current;return l=Lt(a,l),mt(a,o),t=jn(e,a,t,r,l,o),r=Xn(),e!==null&&!he?(a.updateQueue=e.updateQueue,a.flags&=-2053,e.lanes&=~o,ra(e,a,o)):(V&&r&&Rn(a),a.flags|=1,fe(e,a,t,o),a.child)}function Hd(e,a,t,r,o){if(Le(t)){var l=!0;ul(a)}else l=!1;if(mt(a,o),a.stateNode===null)jo(e,a),vf(a,t,r),tn(a,t,r,o),r=!0;else if(e===null){var u=a.stateNode,n=a.memoizedProps;u.props=n;var s=u.context,f=t.contextType;typeof f=="object"&&f!==null?f=Te(f):(f=Le(t)?Ha:de.current,f=Lt(a,f));var h=t.getDerivedStateFromProps,L=typeof h=="function"||typeof u.getSnapshotBeforeUpdate=="function";L||typeof u.UNSAFE_componentWillReceiveProps!="function"&&typeof u.componentWillReceiveProps!="function"||(n!==r||s!==f)&&Ed(a,u,r,f),fa=!1;var g=a.memoizedState;u.state=g,fl(a,r,u,o),s=a.memoizedState,n!==r||g!==s||ge.current||fa?(typeof h=="function"&&(an(a,t,h,r),s=a.memoizedState),(n=fa||Td(a,t,n,r,g,s,f))?(L||typeof u.UNSAFE_componentWillMount!="function"&&typeof u.componentWillMount!="function"||(typeof u.componentWillMount=="function"&&u.componentWillMount(),typeof u.UNSAFE_componentWillMount=="function"&&u.UNSAFE_componentWillMount()),typeof u.componentDidMount=="function"&&(a.flags|=4194308)):(typeof u.componentDidMount=="function"&&(a.flags|=4194308),a.memoizedProps=r,a.memoizedState=s),u.props=r,u.state=s,u.context=f,r=n):(typeof u.componentDidMount=="function"&&(a.flags|=4194308),r=!1)}else{u=a.stateNode,ef(e,a),n=a.memoizedProps,f=a.type===a.elementType?n:ze(a.type,n),u.props=f,L=a.pendingProps,g=u.context,s=t.contextType,typeof s=="object"&&s!==null?s=Te(s):(s=Le(t)?Ha:de.current,s=Lt(a,s));var v=t.getDerivedStateFromProps;(h=typeof v=="function"||typeof u.getSnapshotBeforeUpdate=="function")||typeof u.UNSAFE_componentWillReceiveProps!="function"&&typeof u.componentWillReceiveProps!="function"||(n!==L||g!==s)&&Ed(a,u,r,s),fa=!1,g=a.memoizedState,u.state=g,fl(a,r,u,o);var y=a.memoizedState;n!==L||g!==y||ge.current||fa?(typeof v=="function"&&(an(a,t,v,r),y=a.memoizedState),(f=fa||Td(a,t,f,r,g,y,s)||!1)?(h||typeof u.UNSAFE_componentWillUpdate!="function"&&typeof u.componentWillUpdate!="function"||(typeof u.componentWillUpdate=="function"&&u.componentWillUpdate(r,y,s),typeof u.UNSAFE_componentWillUpdate=="function"&&u.UNSAFE_componentWillUpdate(r,y,s)),typeof u.componentDidUpdate=="function"&&(a.flags|=4),typeof u.getSnapshotBeforeUpdate=="function"&&(a.flags|=1024)):(typeof u.componentDidUpdate!="function"||n===e.memoizedProps&&g===e.memoizedState||(a.flags|=4),typeof u.getSnapshotBeforeUpdate!="function"||n===e.memoizedProps&&g===e.memoizedState||(a.flags|=1024),a.memoizedProps=r,a.memoizedState=y),u.props=r,u.state=y,u.context=s,r=f):(typeof u.componentDidUpdate!="function"||n===e.memoizedProps&&g===e.memoizedState||(a.flags|=4),typeof u.getSnapshotBeforeUpdate!="function"||n===e.memoizedProps&&g===e.memoizedState||(a.flags|=1024),r=!1)}return ln(e,a,t,r,l,o)}function ln(e,a,t,r,o,l){Mf(e,a);var u=(a.flags&128)!==0;if(!r&&!u)return o&&wd(a,t,!1),ra(e,a,l);r=a.stateNode,hm.current=a;var n=u&&typeof t.getDerivedStateFromError!="function"?null:r.render();return a.flags|=1,e!==null&&u?(a.child=It(a,e.child,null,l),a.child=It(a,null,n,l)):fe(e,a,n,l),a.memoizedState=r.state,o&&wd(a,t,!0),a.child}function Af(e){var a=e.stateNode;a.pendingContext?Sd(e,a.pendingContext,a.pendingContext!==a.context):a.context&&Sd(e,a.context,!1),Vn(e,a.containerInfo)}function Nd(e,a,t,r,o){return xt(),Un(o),a.flags|=256,fe(e,a,t,r),a.child}var un={dehydrated:null,treeContext:null,retryLane:0};function nn(e){return{baseLanes:e,cachePool:null,transitions:null}}function Df(e,a,t){var r=a.pendingProps,o=W.current,l=!1,u=(a.flags&128)!==0,n;if((n=u)||(n=e!==null&&e.memoizedState===null?!1:(o&2)!==0),n?(l=!0,a.flags&=-129):(e===null||e.memoizedState!==null)&&(o|=1),H(W,o&1),e===null)return Ju(a),e=a.memoizedState,e!==null&&(e=e.dehydrated,e!==null)?((a.mode&1)===0?a.lanes=1:e.data==="$!"?a.lanes=8:a.lanes=1073741824,null):(u=r.children,e=r.fallback,l?(r=a.mode,l=a.child,u={mode:"hidden",children:u},(r&1)===0&&l!==null?(l.childLanes=0,l.pendingProps=u):l=Fl(u,r,0,null),e=qa(e,r,t,null),l.return=a,e.return=a,l.sibling=e,a.child=l,a.child.memoizedState=nn(t),a.memoizedState=un,e):$n(a,u));if(o=e.memoizedState,o!==null&&(n=o.dehydrated,n!==null))return gm(e,a,u,r,n,o,t);if(l){l=r.fallback,u=a.mode,o=e.child,n=o.sibling;var s={mode:"hidden",children:r.children};return(u&1)===0&&a.child!==o?(r=a.child,r.childLanes=0,r.pendingProps=s,a.deletions=null):(r=Sa(o,s),r.subtreeFlags=o.subtreeFlags&14680064),n!==null?l=Sa(n,l):(l=qa(l,u,t,null),l.flags|=2),l.return=a,r.return=a,r.sibling=l,a.child=r,r=l,l=a.child,u=e.child.memoizedState,u=u===null?nn(t):{baseLanes:u.baseLanes|t,cachePool:null,transitions:u.transitions},l.memoizedState=u,l.childLanes=e.childLanes&~t,a.memoizedState=un,r}return l=e.child,e=l.sibling,r=Sa(l,{mode:"visible",children:r.children}),(a.mode&1)===0&&(r.lanes=t),r.return=a,r.sibling=null,e!==null&&(t=a.deletions,t===null?(a.deletions=[e],a.flags|=16):t.push(e)),a.child=r,a.memoizedState=null,r}function $n(e,a){return a=Fl({mode:"visible",children:a},e.mode,0,null),a.return=e,e.child=a}function zo(e,a,t,r){return r!==null&&Un(r),It(a,e.child,null,t),e=$n(a,a.pendingProps.children),e.flags|=2,a.memoizedState=null,e}function gm(e,a,t,r,o,l,u){if(t)return a.flags&256?(a.flags&=-257,r=yu(Error(I(422))),zo(e,a,u,r)):a.memoizedState!==null?(a.child=e.child,a.flags|=128,null):(l=r.fallback,o=a.mode,r=Fl({mode:"visible",children:r.children},o,0,null),l=qa(l,o,u,null),l.flags|=2,r.return=a,l.return=a,r.sibling=l,a.child=r,(a.mode&1)!==0&&It(a,e.child,null,u),a.child.memoizedState=nn(u),a.memoizedState=un,l);if((a.mode&1)===0)return zo(e,a,u,null);if(o.data==="$!"){if(r=o.nextSibling&&o.nextSibling.dataset,r)var n=r.dgst;return r=n,l=Error(I(419)),r=yu(l,r,void 0),zo(e,a,u,r)}if(n=(u&e.childLanes)!==0,he||n){if(r=ae,r!==null){switch(u&-u){case 4:o=2;break;case 16:o=8;break;case 64:case 128:case 256:case 512:case 1024:case 2048:case 4096:case 8192:case 16384:case 32768:case 65536:case 131072:case 262144:case 524288:case 1048576:case 2097152:case 4194304:case 8388608:case 16777216:case 33554432:case 67108864:o=32;break;case 536870912:o=268435456;break;default:o=0}o=(o&(r.suspendedLanes|u))!==0?0:o,o!==0&&o!==l.retryLane&&(l.retryLane=o,ta(e,o),_e(r,e,o,-1))}return ts(),r=yu(Error(I(421))),zo(e,a,u,r)}return o.data==="$?"?(a.flags|=128,a.child=e.child,a=Dm.bind(null,e),o._reactRetry=a,null):(e=l.treeContext,Ce=Ia(o.nextSibling),ye=a,V=!0,He=null,e!==null&&(Ae[De++]=Ze,Ae[De++]=Ye,Ae[De++]=Na,Ze=e.id,Ye=e.overflow,Na=a),a=$n(a,r.children),a.flags|=4096,a)}function _d(e,a,t){e.lanes|=a;var r=e.alternate;r!==null&&(r.lanes|=a),en(e.return,a,t)}function vu(e,a,t,r,o){var l=e.memoizedState;l===null?e.memoizedState={isBackwards:a,rendering:null,renderingStartTime:0,last:r,tail:t,tailMode:o}:(l.isBackwards=a,l.rendering=null,l.renderingStartTime=0,l.last=r,l.tail=t,l.tailMode=o)}function Ff(e,a,t){var r=a.pendingProps,o=r.revealOrder,l=r.tail;if(fe(e,a,r.children,t),r=W.current,(r&2)!==0)r=r&1|2,a.flags|=128;else{if(e!==null&&(e.flags&128)!==0)e:for(e=a.child;e!==null;){if(e.tag===13)e.memoizedState!==null&&_d(e,t,a);else if(e.tag===19)_d(e,t,a);else if(e.child!==null){e.child.return=e,e=e.child;continue}if(e===a)break e;for(;e.sibling===null;){if(e.return===null||e.return===a)break e;e=e.return}e.sibling.return=e.return,e=e.sibling}r&=1}if(H(W,r),(a.mode&1)===0)a.memoizedState=null;else switch(o){case"forwards":for(t=a.child,o=null;t!==null;)e=t.alternate,e!==null&&cl(e)===null&&(o=t),t=t.sibling;t=o,t===null?(o=a.child,a.child=null):(o=t.sibling,t.sibling=null),vu(a,!1,o,t,l);break;case"backwards":for(t=null,o=a.child,a.child=null;o!==null;){if(e=o.alternate,e!==null&&cl(e)===null){a.child=o;break}e=o.sibling,o.sibling=t,t=o,o=e}vu(a,!0,t,null,l);break;case"together":vu(a,!1,null,null,void 0);break;default:a.memoizedState=null}return a.child}function jo(e,a){(a.mode&1)===0&&e!==null&&(e.alternate=null,a.alternate=null,a.flags|=2)}function ra(e,a,t){if(e!==null&&(a.dependencies=e.dependencies),Va|=a.lanes,(t&a.childLanes)===0)return null;if(e!==null&&a.child!==e.child)throw Error(I(153));if(a.child!==null){for(e=a.child,t=Sa(e,e.pendingProps),a.child=t,t.return=a;e.sibling!==null;)e=e.sibling,t=t.sibling=Sa(e,e.pendingProps),t.return=a;t.sibling=null}return a.child}function Lm(e,a,t){switch(a.tag){case 3:Af(a),xt();break;case 5:af(a);break;case 1:Le(a.type)&&ul(a);break;case 4:Vn(a,a.stateNode.containerInfo);break;case 10:var r=a.type._context,o=a.memoizedProps.value;H(dl,r._currentValue),r._currentValue=o;break;case 13:if(r=a.memoizedState,r!==null)return r.dehydrated!==null?(H(W,W.current&1),a.flags|=128,null):(t&a.child.childLanes)!==0?Df(e,a,t):(H(W,W.current&1),e=ra(e,a,t),e!==null?e.sibling:null);H(W,W.current&1);break;case 19:if(r=(t&a.childLanes)!==0,(e.flags&128)!==0){if(r)return Ff(e,a,t);a.flags|=128}if(o=a.memoizedState,o!==null&&(o.rendering=null,o.tail=null,o.lastEffect=null),H(W,W.current),r)break;return null;case 22:case 23:return a.lanes=0,Pf(e,a,t)}return ra(e,a,t)}var Bf,sn,Tf,Ef;Bf=function(e,a){for(var t=a.child;t!==null;){if(t.tag===5||t.tag===6)e.appendChild(t.stateNode);else if(t.tag!==4&&t.child!==null){t.child.return=t,t=t.child;continue}if(t===a)break;for(;t.sibling===null;){if(t.return===null||t.return===a)return;t=t.return}t.sibling.return=t.return,t=t.sibling}};sn=function(){};Tf=function(e,a,t,r){var o=e.memoizedProps;if(o!==r){e=a.stateNode,Ua(Ke.current);var l=null;switch(t){case"input":o=Fu(e,o),r=Fu(e,r),l=[];break;case"select":o=b({},o,{value:void 0}),r=b({},r,{value:void 0}),l=[];break;case"textarea":o=Eu(e,o),r=Eu(e,r),l=[];break;default:typeof o.onClick!="function"&&typeof r.onClick=="function"&&(e.onclick=ol)}Ou(t,r);var u;t=null;for(f in o)if(!r.hasOwnProperty(f)&&o.hasOwnProperty(f)&&o[f]!=null)if(f==="style"){var n=o[f];for(u in n)n.hasOwnProperty(u)&&(t||(t={}),t[u]="")}else f!=="dangerouslySetInnerHTML"&&f!=="children"&&f!=="suppressContentEditableWarning"&&f!=="suppressHydrationWarning"&&f!=="autoFocus"&&(sr.hasOwnProperty(f)?l||(l=[]):(l=l||[]).push(f,null));for(f in r){var s=r[f];if(n=o?.[f],r.hasOwnProperty(f)&&s!==n&&(s!=null||n!=null))if(f==="style")if(n){for(u in n)!n.hasOwnProperty(u)||s&&s.hasOwnProperty(u)||(t||(t={}),t[u]="");for(u in s)s.hasOwnProperty(u)&&n[u]!==s[u]&&(t||(t={}),t[u]=s[u])}else t||(l||(l=[]),l.push(f,t)),t=s;else f==="dangerouslySetInnerHTML"?(s=s?s.__html:void 0,n=n?n.__html:void 0,s!=null&&n!==s&&(l=l||[]).push(f,s)):f==="children"?typeof s!="string"&&typeof s!="number"||(l=l||[]).push(f,""+s):f!=="suppressContentEditableWarning"&&f!=="suppressHydrationWarning"&&(sr.hasOwnProperty(f)?(s!=null&&f==="onScroll"&&N("scroll",e),l||n===s||(l=[])):(l=l||[]).push(f,s))}t&&(l=l||[]).push("style",t);var f=l;(a.updateQueue=f)&&(a.flags|=4)}};Ef=function(e,a,t,r){t!==r&&(a.flags|=4)};function jt(e,a){if(!V)switch(e.tailMode){case"hidden":a=e.tail;for(var t=null;a!==null;)a.alternate!==null&&(t=a),a=a.sibling;t===null?e.tail=null:t.sibling=null;break;case"collapsed":t=e.tail;for(var r=null;t!==null;)t.alternate!==null&&(r=t),t=t.sibling;r===null?a||e.tail===null?e.tail=null:e.tail.sibling=null:r.sibling=null}}function ne(e){var a=e.alternate!==null&&e.alternate.child===e.child,t=0,r=0;if(a)for(var o=e.child;o!==null;)t|=o.lanes|o.childLanes,r|=o.subtreeFlags&14680064,r|=o.flags&14680064,o.return=e,o=o.sibling;else for(o=e.child;o!==null;)t|=o.lanes|o.childLanes,r|=o.subtreeFlags,r|=o.flags,o.return=e,o=o.sibling;return e.subtreeFlags|=r,e.childLanes=t,a}function xm(e,a,t){var r=a.pendingProps;switch(On(a),a.tag){case 2:case 16:case 15:case 0:case 11:case 7:case 8:case 12:case 9:case 14:return ne(a),null;case 1:return Le(a.type)&&ll(),ne(a),null;case 3:return r=a.stateNode,Ct(),_(ge),_(de),Gn(),r.pendingContext&&(r.context=r.pendingContext,r.pendingContext=null),(e===null||e.child===null)&&(Oo(a)?a.flags|=4:e===null||e.memoizedState.isDehydrated&&(a.flags&256)===0||(a.flags|=1024,He!==null&&(Ln(He),He=null))),sn(e,a),ne(a),null;case 5:Wn(a);var o=Ua(Cr.current);if(t=a.type,e!==null&&a.stateNode!=null)Tf(e,a,t,r,o),e.ref!==a.ref&&(a.flags|=512,a.flags|=2097152);else{if(!r){if(a.stateNode===null)throw Error(I(166));return ne(a),null}if(e=Ua(Ke.current),Oo(a)){r=a.stateNode,t=a.type;var l=a.memoizedProps;switch(r[je]=a,r[xr]=l,e=(a.mode&1)!==0,t){case"dialog":N("cancel",r),N("close",r);break;case"iframe":case"object":case"embed":N("load",r);break;case"video":case"audio":for(o=0;o<Yt.length;o++)N(Yt[o],r);break;case"source":N("error",r);break;case"img":case"image":case"link":N("error",r),N("load",r);break;case"details":N("toggle",r);break;case"input":Qs(r,l),N("invalid",r);break;case"select":r._wrapperState={wasMultiple:!!l.multiple},N("invalid",r);break;case"textarea":Zs(r,l),N("invalid",r)}Ou(t,l),o=null;for(var u in l)if(l.hasOwnProperty(u)){var n=l[u];u==="children"?typeof n=="string"?r.textContent!==n&&(l.suppressHydrationWarning!==!0&&Ro(r.textContent,n,e),o=["children",n]):typeof n=="number"&&r.textContent!==""+n&&(l.suppressHydrationWarning!==!0&&Ro(r.textContent,n,e),o=["children",""+n]):sr.hasOwnProperty(u)&&n!=null&&u==="onScroll"&&N("scroll",r)}switch(t){case"input":vo(r),$s(r,l,!0);break;case"textarea":vo(r),Ys(r);break;case"select":case"option":break;default:typeof l.onClick=="function"&&(r.onclick=ol)}r=o,a.updateQueue=r,r!==null&&(a.flags|=4)}else{u=o.nodeType===9?o:o.ownerDocument,e==="http://www.w3.org/1999/xhtml"&&(e=ui(t)),e==="http://www.w3.org/1999/xhtml"?t==="script"?(e=u.createElement("div"),e.innerHTML="<script><\/script>",e=e.removeChild(e.firstChild)):typeof r.is=="string"?e=u.createElement(t,{is:r.is}):(e=u.createElement(t),t==="select"&&(u=e,r.multiple?u.multiple=!0:r.size&&(u.size=r.size))):e=u.createElementNS(e,t),e[je]=a,e[xr]=r,Bf(e,a,!1,!1),a.stateNode=e;e:{switch(u=Uu(t,r),t){case"dialog":N("cancel",e),N("close",e),o=r;break;case"iframe":case"object":case"embed":N("load",e),o=r;break;case"video":case"audio":for(o=0;o<Yt.length;o++)N(Yt[o],e);o=r;break;case"source":N("error",e),o=r;break;case"img":case"image":case"link":N("error",e),N("load",e),o=r;break;case"details":N("toggle",e),o=r;break;case"input":Qs(e,r),o=Fu(e,r),N("invalid",e);break;case"option":o=r;break;case"select":e._wrapperState={wasMultiple:!!r.multiple},o=b({},r,{value:void 0}),N("invalid",e);break;case"textarea":Zs(e,r),o=Eu(e,r),N("invalid",e);break;default:o=r}Ou(t,o),n=o;for(l in n)if(n.hasOwnProperty(l)){var s=n[l];l==="style"?di(e,s):l==="dangerouslySetInnerHTML"?(s=s?s.__html:void 0,s!=null&&ni(e,s)):l==="children"?typeof s=="string"?(t!=="textarea"||s!=="")&&dr(e,s):typeof s=="number"&&dr(e,""+s):l!=="suppressContentEditableWarning"&&l!=="suppressHydrationWarning"&&l!=="autoFocus"&&(sr.hasOwnProperty(l)?s!=null&&l==="onScroll"&&N("scroll",e):s!=null&&Cn(e,l,s,u))}switch(t){case"input":vo(e),$s(e,r,!1);break;case"textarea":vo(e),Ys(e);break;case"option":r.value!=null&&e.setAttribute("value",""+wa(r.value));break;case"select":e.multiple=!!r.multiple,l=r.value,l!=null?it(e,!!r.multiple,l,!1):r.defaultValue!=null&&it(e,!!r.multiple,r.defaultValue,!0);break;default:typeof o.onClick=="function"&&(e.onclick=ol)}switch(t){case"button":case"input":case"select":case"textarea":r=!!r.autoFocus;break e;case"img":r=!0;break e;default:r=!1}}r&&(a.flags|=4)}a.ref!==null&&(a.flags|=512,a.flags|=2097152)}return ne(a),null;case 6:if(e&&a.stateNode!=null)Ef(e,a,e.memoizedProps,r);else{if(typeof r!="string"&&a.stateNode===null)throw Error(I(166));if(t=Ua(Cr.current),Ua(Ke.current),Oo(a)){if(r=a.stateNode,t=a.memoizedProps,r[je]=a,(l=r.nodeValue!==t)&&(e=ye,e!==null))switch(e.tag){case 3:Ro(r.nodeValue,t,(e.mode&1)!==0);break;case 5:e.memoizedProps.suppressHydrationWarning!==!0&&Ro(r.nodeValue,t,(e.mode&1)!==0)}l&&(a.flags|=4)}else r=(t.nodeType===9?t:t.ownerDocument).createTextNode(r),r[je]=a,a.stateNode=r}return ne(a),null;case 13:if(_(W),r=a.memoizedState,e===null||e.memoizedState!==null&&e.memoizedState.dehydrated!==null){if(V&&Ce!==null&&(a.mode&1)!==0&&(a.flags&128)===0)$i(),xt(),a.flags|=98560,l=!1;else if(l=Oo(a),r!==null&&r.dehydrated!==null){if(e===null){if(!l)throw Error(I(318));if(l=a.memoizedState,l=l!==null?l.dehydrated:null,!l)throw Error(I(317));l[je]=a}else xt(),(a.flags&128)===0&&(a.memoizedState=null),a.flags|=4;ne(a),l=!1}else He!==null&&(Ln(He),He=null),l=!0;if(!l)return a.flags&65536?a:null}return(a.flags&128)!==0?(a.lanes=t,a):(r=r!==null,r!==(e!==null&&e.memoizedState!==null)&&r&&(a.child.flags|=8192,(a.mode&1)!==0&&(e===null||(W.current&1)!==0?J===0&&(J=3):ts())),a.updateQueue!==null&&(a.flags|=4),ne(a),null);case 4:return Ct(),sn(e,a),e===null&&gr(a.stateNode.containerInfo),ne(a),null;case 10:return Hn(a.type._context),ne(a),null;case 17:return Le(a.type)&&ll(),ne(a),null;case 19:if(_(W),l=a.memoizedState,l===null)return ne(a),null;if(r=(a.flags&128)!==0,u=l.rendering,u===null)if(r)jt(l,!1);else{if(J!==0||e!==null&&(e.flags&128)!==0)for(e=a.child;e!==null;){if(u=cl(e),u!==null){for(a.flags|=128,jt(l,!1),r=u.updateQueue,r!==null&&(a.updateQueue=r,a.flags|=4),a.subtreeFlags=0,r=t,t=a.child;t!==null;)l=t,e=r,l.flags&=14680066,u=l.alternate,u===null?(l.childLanes=0,l.lanes=e,l.child=null,l.subtreeFlags=0,l.memoizedProps=null,l.memoizedState=null,l.updateQueue=null,l.dependencies=null,l.stateNode=null):(l.childLanes=u.childLanes,l.lanes=u.lanes,l.child=u.child,l.subtreeFlags=0,l.deletions=null,l.memoizedProps=u.memoizedProps,l.memoizedState=u.memoizedState,l.updateQueue=u.updateQueue,l.type=u.type,e=u.dependencies,l.dependencies=e===null?null:{lanes:e.lanes,firstContext:e.firstContext}),t=t.sibling;return H(W,W.current&1|2),a.child}e=e.sibling}l.tail!==null&&$()>vt&&(a.flags|=128,r=!0,jt(l,!1),a.lanes=4194304)}else{if(!r)if(e=cl(u),e!==null){if(a.flags|=128,r=!0,t=e.updateQueue,t!==null&&(a.updateQueue=t,a.flags|=4),jt(l,!0),l.tail===null&&l.tailMode==="hidden"&&!u.alternate&&!V)return ne(a),null}else 2*$()-l.renderingStartTime>vt&&t!==1073741824&&(a.flags|=128,r=!0,jt(l,!1),a.lanes=4194304);l.isBackwards?(u.sibling=a.child,a.child=u):(t=l.last,t!==null?t.sibling=u:a.child=u,l.last=u)}return l.tail!==null?(a=l.tail,l.rendering=a,l.tail=a.sibling,l.renderingStartTime=$(),a.sibling=null,t=W.current,H(W,r?t&1|2:t&1),a):(ne(a),null);case 22:case 23:return as(),r=a.memoizedState!==null,e!==null&&e.memoizedState!==null!==r&&(a.flags|=8192),r&&(a.mode&1)!==0?(Ie&1073741824)!==0&&(ne(a),a.subtreeFlags&6&&(a.flags|=8192)):ne(a),null;case 24:return null;case 25:return null}throw Error(I(156,a.tag))}function Im(e,a){switch(On(a),a.tag){case 1:return Le(a.type)&&ll(),e=a.flags,e&65536?(a.flags=e&-65537|128,a):null;case 3:return Ct(),_(ge),_(de),Gn(),e=a.flags,(e&65536)!==0&&(e&128)===0?(a.flags=e&-65537|128,a):null;case 5:return Wn(a),null;case 13:if(_(W),e=a.memoizedState,e!==null&&e.dehydrated!==null){if(a.alternate===null)throw Error(I(340));xt()}return e=a.flags,e&65536?(a.flags=e&-65537|128,a):null;case 19:return _(W),null;case 4:return Ct(),null;case 10:return Hn(a.type._context),null;case 22:case 23:return as(),null;case 24:return null;default:return null}}var qo=!1,se=!1,Cm=typeof WeakSet=="function"?WeakSet:Set,w=null;function st(e,a){var t=e.ref;if(t!==null)if(typeof t=="function")try{t(null)}catch(r){K(e,a,r)}else t.current=null}function dn(e,a,t){try{t()}catch(r){K(e,a,r)}}var Vd=!1;function ym(e,a){if(ju=al,e=zi(),En(e)){if("selectionStart"in e)var t={start:e.selectionStart,end:e.selectionEnd};else e:{t=(t=e.ownerDocument)&&t.defaultView||window;var r=t.getSelection&&t.getSelection();if(r&&r.rangeCount!==0){t=r.anchorNode;var o=r.anchorOffset,l=r.focusNode;r=r.focusOffset;try{t.nodeType,l.nodeType}catch{t=null;break e}var u=0,n=-1,s=-1,f=0,h=0,L=e,g=null;a:for(;;){for(var v;L!==t||o!==0&&L.nodeType!==3||(n=u+o),L!==l||r!==0&&L.nodeType!==3||(s=u+r),L.nodeType===3&&(u+=L.nodeValue.length),(v=L.firstChild)!==null;)g=L,L=v;for(;;){if(L===e)break a;if(g===t&&++f===o&&(n=u),g===l&&++h===r&&(s=u),(v=L.nextSibling)!==null)break;L=g,g=L.parentNode}L=v}t=n===-1||s===-1?null:{start:n,end:s}}else t=null}t=t||{start:0,end:0}}else t=null;for(Xu={focusedElem:e,selectionRange:t},al=!1,w=a;w!==null;)if(a=w,e=a.child,(a.subtreeFlags&1028)!==0&&e!==null)e.return=a,w=e;else for(;w!==null;){a=w;try{var y=a.alternate;if((a.flags&1024)!==0)switch(a.tag){case 0:case 11:case 15:break;case 1:if(y!==null){var S=y.memoizedProps,O=y.memoizedState,c=a.stateNode,d=c.getSnapshotBeforeUpdate(a.elementType===a.type?S:ze(a.type,S),O);c.__reactInternalSnapshotBeforeUpdate=d}break;case 3:var p=a.stateNode.containerInfo;p.nodeType===1?p.textContent="":p.nodeType===9&&p.documentElement&&p.removeChild(p.documentElement);break;case 5:case 6:case 4:case 17:break;default:throw Error(I(163))}}catch(x){K(a,a.return,x)}if(e=a.sibling,e!==null){e.return=a.return,w=e;break}w=a.return}return y=Vd,Vd=!1,y}function lr(e,a,t){var r=a.updateQueue;if(r=r!==null?r.lastEffect:null,r!==null){var o=r=r.next;do{if((o.tag&e)===e){var l=o.destroy;o.destroy=void 0,l!==void 0&&dn(a,t,l)}o=o.next}while(o!==r)}}function Al(e,a){if(a=a.updateQueue,a=a!==null?a.lastEffect:null,a!==null){var t=a=a.next;do{if((t.tag&e)===e){var r=t.create;t.destroy=r()}t=t.next}while(t!==a)}}function fn(e){var a=e.ref;if(a!==null){var t=e.stateNode;switch(e.tag){case 5:e=t;break;default:e=t}typeof a=="function"?a(e):a.current=e}}function Rf(e){var a=e.alternate;a!==null&&(e.alternate=null,Rf(a)),e.child=null,e.deletions=null,e.sibling=null,e.tag===5&&(a=e.stateNode,a!==null&&(delete a[je],delete a[xr],delete a[$u],delete a[rm],delete a[om])),e.stateNode=null,e.return=null,e.dependencies=null,e.memoizedProps=null,e.memoizedState=null,e.pendingProps=null,e.stateNode=null,e.updateQueue=null}function Of(e){return e.tag===5||e.tag===3||e.tag===4}function Wd(e){e:for(;;){for(;e.sibling===null;){if(e.return===null||Of(e.return))return null;e=e.return}for(e.sibling.return=e.return,e=e.sibling;e.tag!==5&&e.tag!==6&&e.tag!==18;){if(e.flags&2||e.child===null||e.tag===4)continue e;e.child.return=e,e=e.child}if(!(e.flags&2))return e.stateNode}}function cn(e,a,t){var r=e.tag;if(r===5||r===6)e=e.stateNode,a?t.nodeType===8?t.parentNode.insertBefore(e,a):t.insertBefore(e,a):(t.nodeType===8?(a=t.parentNode,a.insertBefore(e,t)):(a=t,a.appendChild(e)),t=t._reactRootContainer,t!=null||a.onclick!==null||(a.onclick=ol));else if(r!==4&&(e=e.child,e!==null))for(cn(e,a,t),e=e.sibling;e!==null;)cn(e,a,t),e=e.sibling}function pn(e,a,t){var r=e.tag;if(r===5||r===6)e=e.stateNode,a?t.insertBefore(e,a):t.appendChild(e);else if(r!==4&&(e=e.child,e!==null))for(pn(e,a,t),e=e.sibling;e!==null;)pn(e,a,t),e=e.sibling}var te=null,qe=!1;function da(e,a,t){for(t=t.child;t!==null;)Uf(e,a,t),t=t.sibling}function Uf(e,a,t){if(Xe&&typeof Xe.onCommitFiberUnmount=="function")try{Xe.onCommitFiberUnmount(Cl,t)}catch{}switch(t.tag){case 5:se||st(t,a);case 6:var r=te,o=qe;te=null,da(e,a,t),te=r,qe=o,te!==null&&(qe?(e=te,t=t.stateNode,e.nodeType===8?e.parentNode.removeChild(t):e.removeChild(t)):te.removeChild(t.stateNode));break;case 18:te!==null&&(qe?(e=te,t=t.stateNode,e.nodeType===8?hu(e.parentNode,t):e.nodeType===1&&hu(e,t),pr(e)):hu(te,t.stateNode));break;case 4:r=te,o=qe,te=t.stateNode.containerInfo,qe=!0,da(e,a,t),te=r,qe=o;break;case 0:case 11:case 14:case 15:if(!se&&(r=t.updateQueue,r!==null&&(r=r.lastEffect,r!==null))){o=r=r.next;do{var l=o,u=l.destroy;l=l.tag,u!==void 0&&((l&2)!==0||(l&4)!==0)&&dn(t,a,u),o=o.next}while(o!==r)}da(e,a,t);break;case 1:if(!se&&(st(t,a),r=t.stateNode,typeof r.componentWillUnmount=="function"))try{r.props=t.memoizedProps,r.state=t.memoizedState,r.componentWillUnmount()}catch(n){K(t,a,n)}da(e,a,t);break;case 21:da(e,a,t);break;case 22:t.mode&1?(se=(r=se)||t.memoizedState!==null,da(e,a,t),se=r):da(e,a,t);break;default:da(e,a,t)}}function Gd(e){var a=e.updateQueue;if(a!==null){e.updateQueue=null;var t=e.stateNode;t===null&&(t=e.stateNode=new Cm),a.forEach(function(r){var o=Fm.bind(null,e,r);t.has(r)||(t.add(r),r.then(o,o))})}}function Ue(e,a){var t=a.deletions;if(t!==null)for(var r=0;r<t.length;r++){var o=t[r];try{var l=e,u=a,n=u;e:for(;n!==null;){switch(n.tag){case 5:te=n.stateNode,qe=!1;break e;case 3:te=n.stateNode.containerInfo,qe=!0;break e;case 4:te=n.stateNode.containerInfo,qe=!0;break e}n=n.return}if(te===null)throw Error(I(160));Uf(l,u,o),te=null,qe=!1;var s=o.alternate;s!==null&&(s.return=null),o.return=null}catch(f){K(o,a,f)}}if(a.subtreeFlags&12854)for(a=a.child;a!==null;)zf(a,e),a=a.sibling}function zf(e,a){var t=e.alternate,r=e.flags;switch(e.tag){case 0:case 11:case 14:case 15:if(Ue(a,e),Ge(e),r&4){try{lr(3,e,e.return),Al(3,e)}catch(S){K(e,e.return,S)}try{lr(5,e,e.return)}catch(S){K(e,e.return,S)}}break;case 1:Ue(a,e),Ge(e),r&512&&t!==null&&st(t,t.return);break;case 5:if(Ue(a,e),Ge(e),r&512&&t!==null&&st(t,t.return),e.flags&32){var o=e.stateNode;try{dr(o,"")}catch(S){K(e,e.return,S)}}if(r&4&&(o=e.stateNode,o!=null)){var l=e.memoizedProps,u=t!==null?t.memoizedProps:l,n=e.type,s=e.updateQueue;if(e.updateQueue=null,s!==null)try{n==="input"&&l.type==="radio"&&l.name!=null&&oi(o,l),Uu(n,u);var f=Uu(n,l);for(u=0;u<s.length;u+=2){var h=s[u],L=s[u+1];h==="style"?di(o,L):h==="dangerouslySetInnerHTML"?ni(o,L):h==="children"?dr(o,L):Cn(o,h,L,f)}switch(n){case"input":Bu(o,l);break;case"textarea":li(o,l);break;case"select":var g=o._wrapperState.wasMultiple;o._wrapperState.wasMultiple=!!l.multiple;var v=l.value;v!=null?it(o,!!l.multiple,v,!1):g!==!!l.multiple&&(l.defaultValue!=null?it(o,!!l.multiple,l.defaultValue,!0):it(o,!!l.multiple,l.multiple?[]:"",!1))}o[xr]=l}catch(S){K(e,e.return,S)}}break;case 6:if(Ue(a,e),Ge(e),r&4){if(e.stateNode===null)throw Error(I(162));o=e.stateNode,l=e.memoizedProps;try{o.nodeValue=l}catch(S){K(e,e.return,S)}}break;case 3:if(Ue(a,e),Ge(e),r&4&&t!==null&&t.memoizedState.isDehydrated)try{pr(a.containerInfo)}catch(S){K(e,e.return,S)}break;case 4:Ue(a,e),Ge(e);break;case 13:Ue(a,e),Ge(e),o=e.child,o.flags&8192&&(l=o.memoizedState!==null,o.stateNode.isHidden=l,!l||o.alternate!==null&&o.alternate.memoizedState!==null||(Jn=$())),r&4&&Gd(e);break;case 22:if(h=t!==null&&t.memoizedState!==null,e.mode&1?(se=(f=se)||h,Ue(a,e),se=f):Ue(a,e),Ge(e),r&8192){if(f=e.memoizedState!==null,(e.stateNode.isHidden=f)&&!h&&(e.mode&1)!==0)for(w=e,h=e.child;h!==null;){for(L=w=h;w!==null;){switch(g=w,v=g.child,g.tag){case 0:case 11:case 14:case 15:lr(4,g,g.return);break;case 1:st(g,g.return);var y=g.stateNode;if(typeof y.componentWillUnmount=="function"){r=g,t=g.return;try{a=r,y.props=a.memoizedProps,y.state=a.memoizedState,y.componentWillUnmount()}catch(S){K(r,t,S)}}break;case 5:st(g,g.return);break;case 22:if(g.memoizedState!==null){jd(L);continue}}v!==null?(v.return=g,w=v):jd(L)}h=h.sibling}e:for(h=null,L=e;;){if(L.tag===5){if(h===null){h=L;try{o=L.stateNode,f?(l=o.style,typeof l.setProperty=="function"?l.setProperty("display","none","important"):l.display="none"):(n=L.stateNode,s=L.memoizedProps.style,u=s!=null&&s.hasOwnProperty("display")?s.display:null,n.style.display=si("display",u))}catch(S){K(e,e.return,S)}}}else if(L.tag===6){if(h===null)try{L.stateNode.nodeValue=f?"":L.memoizedProps}catch(S){K(e,e.return,S)}}else if((L.tag!==22&&L.tag!==23||L.memoizedState===null||L===e)&&L.child!==null){L.child.return=L,L=L.child;continue}if(L===e)break e;for(;L.sibling===null;){if(L.return===null||L.return===e)break e;h===L&&(h=null),L=L.return}h===L&&(h=null),L.sibling.return=L.return,L=L.sibling}}break;case 19:Ue(a,e),Ge(e),r&4&&Gd(e);break;case 21:break;default:Ue(a,e),Ge(e)}}function Ge(e){var a=e.flags;if(a&2){try{e:{for(var t=e.return;t!==null;){if(Of(t)){var r=t;break e}t=t.return}throw Error(I(160))}switch(r.tag){case 5:var o=r.stateNode;r.flags&32&&(dr(o,""),r.flags&=-33);var l=Wd(e);pn(e,l,o);break;case 3:case 4:var u=r.stateNode.containerInfo,n=Wd(e);cn(e,n,u);break;default:throw Error(I(161))}}catch(s){K(e,e.return,s)}e.flags&=-3}a&4096&&(e.flags&=-4097)}function vm(e,a,t){w=e,qf(e,a,t)}function qf(e,a,t){for(var r=(e.mode&1)!==0;w!==null;){var o=w,l=o.child;if(o.tag===22&&r){var u=o.memoizedState!==null||qo;if(!u){var n=o.alternate,s=n!==null&&n.memoizedState!==null||se;n=qo;var f=se;if(qo=u,(se=s)&&!f)for(w=o;w!==null;)u=w,s=u.child,u.tag===22&&u.memoizedState!==null?Xd(o):s!==null?(s.return=u,w=s):Xd(o);for(;l!==null;)w=l,qf(l,a,t),l=l.sibling;w=o,qo=n,se=f}bd(e,a,t)}else(o.subtreeFlags&8772)!==0&&l!==null?(l.return=o,w=l):bd(e,a,t)}}function bd(e){for(;w!==null;){var a=w;if((a.flags&8772)!==0){var t=a.alternate;try{if((a.flags&8772)!==0)switch(a.tag){case 0:case 11:case 15:se||Al(5,a);break;case 1:var r=a.stateNode;if(a.flags&4&&!se)if(t===null)r.componentDidMount();else{var o=a.elementType===a.type?t.memoizedProps:ze(a.type,t.memoizedProps);r.componentDidUpdate(o,t.memoizedState,r.__reactInternalSnapshotBeforeUpdate)}var l=a.updateQueue;l!==null&&Dd(a,l,r);break;case 3:var u=a.updateQueue;if(u!==null){if(t=null,a.child!==null)switch(a.child.tag){case 5:t=a.child.stateNode;break;case 1:t=a.child.stateNode}Dd(a,u,t)}break;case 5:var n=a.stateNode;if(t===null&&a.flags&4){t=n;var s=a.memoizedProps;switch(a.type){case"button":case"input":case"select":case"textarea":s.autoFocus&&t.focus();break;case"img":s.src&&(t.src=s.src)}}break;case 6:break;case 4:break;case 12:break;case 13:if(a.memoizedState===null){var f=a.alternate;if(f!==null){var h=f.memoizedState;if(h!==null){var L=h.dehydrated;L!==null&&pr(L)}}}break;case 19:case 17:case 21:case 22:case 23:case 25:break;default:throw Error(I(163))}se||a.flags&512&&fn(a)}catch(g){K(a,a.return,g)}}if(a===e){w=null;break}if(t=a.sibling,t!==null){t.return=a.return,w=t;break}w=a.return}}function jd(e){for(;w!==null;){var a=w;if(a===e){w=null;break}var t=a.sibling;if(t!==null){t.return=a.return,w=t;break}w=a.return}}function Xd(e){for(;w!==null;){var a=w;try{switch(a.tag){case 0:case 11:case 15:var t=a.return;try{Al(4,a)}catch(s){K(a,t,s)}break;case 1:var r=a.stateNode;if(typeof r.componentDidMount=="function"){var o=a.return;try{r.componentDidMount()}catch(s){K(a,o,s)}}var l=a.return;try{fn(a)}catch(s){K(a,l,s)}break;case 5:var u=a.return;try{fn(a)}catch(s){K(a,u,s)}}}catch(s){K(a,a.return,s)}if(a===e){w=null;break}var n=a.sibling;if(n!==null){n.return=a.return,w=n;break}w=a.return}}var Sm=Math.ceil,hl=oa.ReactCurrentDispatcher,Zn=oa.ReactCurrentOwner,Be=oa.ReactCurrentBatchConfig,R=0,ae=null,Z=null,re=0,Ie=0,dt=Ma(0),J=0,wr=null,Va=0,Dl=0,Yn=0,ur=null,me=null,Jn=0,vt=1/0,Qe=null,gl=!1,mn=null,ya=null,Ho=!1,ha=null,Ll=0,nr=0,hn=null,Xo=-1,Ko=0;function ce(){return(R&6)!==0?$():Xo!==-1?Xo:Xo=$()}function va(e){return(e.mode&1)===0?1:(R&2)!==0&&re!==0?re&-re:um.transition!==null?(Ko===0&&(Ko=yi()),Ko):(e=z,e!==0||(e=window.event,e=e===void 0?16:Ai(e.type)),e)}function _e(e,a,t,r){if(50<nr)throw nr=0,hn=null,Error(I(185));kr(e,t,r),((R&2)===0||e!==ae)&&(e===ae&&((R&2)===0&&(Dl|=t),J===4&&pa(e,re)),xe(e,r),t===1&&R===0&&(a.mode&1)===0&&(vt=$()+500,kl&&Aa()))}function xe(e,a){var t=e.callbackNode;sp(e,a);var r=el(e,e===ae?re:0);if(r===0)t!==null&&ad(t),e.callbackNode=null,e.callbackPriority=0;else if(a=r&-r,e.callbackPriority!==a){if(t!=null&&ad(t),a===1)e.tag===0?lm(Kd.bind(null,e)):Xi(Kd.bind(null,e)),am(function(){(R&6)===0&&Aa()}),t=null;else{switch(vi(r)){case 1:t=kn;break;case 4:t=Ii;break;case 16:t=Jo;break;case 536870912:t=Ci;break;default:t=Jo}t=jf(t,Hf.bind(null,e))}e.callbackPriority=a,e.callbackNode=t}}function Hf(e,a){if(Xo=-1,Ko=0,(R&6)!==0)throw Error(I(327));var t=e.callbackNode;if(ht()&&e.callbackNode!==t)return null;var r=el(e,e===ae?re:0);if(r===0)return null;if((r&30)!==0||(r&e.expiredLanes)!==0||a)a=xl(e,r);else{a=r;var o=R;R|=2;var l=_f();(ae!==e||re!==a)&&(Qe=null,vt=$()+500,za(e,a));do try{Pm();break}catch(n){Nf(e,n)}while(!0);qn(),hl.current=l,R=o,Z!==null?a=0:(ae=null,re=0,a=J)}if(a!==0){if(a===2&&(o=_u(e),o!==0&&(r=o,a=gn(e,o))),a===1)throw t=wr,za(e,0),pa(e,r),xe(e,$()),t;if(a===6)pa(e,r);else{if(o=e.current.alternate,(r&30)===0&&!wm(o)&&(a=xl(e,r),a===2&&(l=_u(e),l!==0&&(r=l,a=gn(e,l))),a===1))throw t=wr,za(e,0),pa(e,r),xe(e,$()),t;switch(e.finishedWork=o,e.finishedLanes=r,a){case 0:case 1:throw Error(I(345));case 2:Ea(e,me,Qe);break;case 3:if(pa(e,r),(r&130023424)===r&&(a=Jn+500-$(),10<a)){if(el(e,0)!==0)break;if(o=e.suspendedLanes,(o&r)!==r){ce(),e.pingedLanes|=e.suspendedLanes&o;break}e.timeoutHandle=Qu(Ea.bind(null,e,me,Qe),a);break}Ea(e,me,Qe);break;case 4:if(pa(e,r),(r&4194240)===r)break;for(a=e.eventTimes,o=-1;0<r;){var u=31-Ne(r);l=1<<u,u=a[u],u>o&&(o=u),r&=~l}if(r=o,r=$()-r,r=(120>r?120:480>r?480:1080>r?1080:1920>r?1920:3e3>r?3e3:4320>r?4320:1960*Sm(r/1960))-r,10<r){e.timeoutHandle=Qu(Ea.bind(null,e,me,Qe),r);break}Ea(e,me,Qe);break;case 5:Ea(e,me,Qe);break;default:throw Error(I(329))}}}return xe(e,$()),e.callbackNode===t?Hf.bind(null,e):null}function gn(e,a){var t=ur;return e.current.memoizedState.isDehydrated&&(za(e,a).flags|=256),e=xl(e,a),e!==2&&(a=me,me=t,a!==null&&Ln(a)),e}function Ln(e){me===null?me=e:me.push.apply(me,e)}function wm(e){for(var a=e;;){if(a.flags&16384){var t=a.updateQueue;if(t!==null&&(t=t.stores,t!==null))for(var r=0;r<t.length;r++){var o=t[r],l=o.getSnapshot;o=o.value;try{if(!Ve(l(),o))return!1}catch{return!1}}}if(t=a.child,a.subtreeFlags&16384&&t!==null)t.return=a,a=t;else{if(a===e)break;for(;a.sibling===null;){if(a.return===null||a.return===e)return!0;a=a.return}a.sibling.return=a.return,a=a.sibling}}return!0}function pa(e,a){for(a&=~Yn,a&=~Dl,e.suspendedLanes|=a,e.pingedLanes&=~a,e=e.expirationTimes;0<a;){var t=31-Ne(a),r=1<<t;e[t]=-1,a&=~r}}function Kd(e){if((R&6)!==0)throw Error(I(327));ht();var a=el(e,0);if((a&1)===0)return xe(e,$()),null;var t=xl(e,a);if(e.tag!==0&&t===2){var r=_u(e);r!==0&&(a=r,t=gn(e,r))}if(t===1)throw t=wr,za(e,0),pa(e,a),xe(e,$()),t;if(t===6)throw Error(I(345));return e.finishedWork=e.current.alternate,e.finishedLanes=a,Ea(e,me,Qe),xe(e,$()),null}function es(e,a){var t=R;R|=1;try{return e(a)}finally{R=t,R===0&&(vt=$()+500,kl&&Aa())}}function Wa(e){ha!==null&&ha.tag===0&&(R&6)===0&&ht();var a=R;R|=1;var t=Be.transition,r=z;try{if(Be.transition=null,z=1,e)return e()}finally{z=r,Be.transition=t,R=a,(R&6)===0&&Aa()}}function as(){Ie=dt.current,_(dt)}function za(e,a){e.finishedWork=null,e.finishedLanes=0;var t=e.timeoutHandle;if(t!==-1&&(e.timeoutHandle=-1,em(t)),Z!==null)for(t=Z.return;t!==null;){var r=t;switch(On(r),r.tag){case 1:r=r.type.childContextTypes,r!=null&&ll();break;case 3:Ct(),_(ge),_(de),Gn();break;case 5:Wn(r);break;case 4:Ct();break;case 13:_(W);break;case 19:_(W);break;case 10:Hn(r.type._context);break;case 22:case 23:as()}t=t.return}if(ae=e,Z=e=Sa(e.current,null),re=Ie=a,J=0,wr=null,Yn=Dl=Va=0,me=ur=null,Oa!==null){for(a=0;a<Oa.length;a++)if(t=Oa[a],r=t.interleaved,r!==null){t.interleaved=null;var o=r.next,l=t.pending;if(l!==null){var u=l.next;l.next=o,r.next=u}t.pending=r}Oa=null}return e}function Nf(e,a){do{var t=Z;try{if(qn(),Go.current=ml,pl){for(var r=G.memoizedState;r!==null;){var o=r.queue;o!==null&&(o.pending=null),r=r.next}pl=!1}if(_a=0,ee=Y=G=null,or=!1,yr=0,Zn.current=null,t===null||t.return===null){J=1,wr=a,Z=null;break}e:{var l=e,u=t.return,n=t,s=a;if(a=re,n.flags|=32768,s!==null&&typeof s=="object"&&typeof s.then=="function"){var f=s,h=n,L=h.tag;if((h.mode&1)===0&&(L===0||L===11||L===15)){var g=h.alternate;g?(h.updateQueue=g.updateQueue,h.memoizedState=g.memoizedState,h.lanes=g.lanes):(h.updateQueue=null,h.memoizedState=null)}var v=Od(u);if(v!==null){v.flags&=-257,Ud(v,u,n,l,a),v.mode&1&&Rd(l,f,a),a=v,s=f;var y=a.updateQueue;if(y===null){var S=new Set;S.add(s),a.updateQueue=S}else y.add(s);break e}else{if((a&1)===0){Rd(l,f,a),ts();break e}s=Error(I(426))}}else if(V&&n.mode&1){var O=Od(u);if(O!==null){(O.flags&65536)===0&&(O.flags|=256),Ud(O,u,n,l,a),Un(yt(s,n));break e}}l=s=yt(s,n),J!==4&&(J=2),ur===null?ur=[l]:ur.push(l),l=u;do{switch(l.tag){case 3:l.flags|=65536,a&=-a,l.lanes|=a;var c=Sf(l,s,a);Ad(l,c);break e;case 1:n=s;var d=l.type,p=l.stateNode;if((l.flags&128)===0&&(typeof d.getDerivedStateFromError=="function"||p!==null&&typeof p.componentDidCatch=="function"&&(ya===null||!ya.has(p)))){l.flags|=65536,a&=-a,l.lanes|=a;var x=wf(l,n,a);Ad(l,x);break e}}l=l.return}while(l!==null)}Wf(t)}catch(k){a=k,Z===t&&t!==null&&(Z=t=t.return);continue}break}while(!0)}function _f(){var e=hl.current;return hl.current=ml,e===null?ml:e}function ts(){(J===0||J===3||J===2)&&(J=4),ae===null||(Va&268435455)===0&&(Dl&268435455)===0||pa(ae,re)}function xl(e,a){var t=R;R|=2;var r=_f();(ae!==e||re!==a)&&(Qe=null,za(e,a));do try{km();break}catch(o){Nf(e,o)}while(!0);if(qn(),R=t,hl.current=r,Z!==null)throw Error(I(261));return ae=null,re=0,J}function km(){for(;Z!==null;)Vf(Z)}function Pm(){for(;Z!==null&&!Jc();)Vf(Z)}function Vf(e){var a=bf(e.alternate,e,Ie);e.memoizedProps=e.pendingProps,a===null?Wf(e):Z=a,Zn.current=null}function Wf(e){var a=e;do{var t=a.alternate;if(e=a.return,(a.flags&32768)===0){if(t=xm(t,a,Ie),t!==null){Z=t;return}}else{if(t=Im(t,a),t!==null){t.flags&=32767,Z=t;return}if(e!==null)e.flags|=32768,e.subtreeFlags=0,e.deletions=null;else{J=6,Z=null;return}}if(a=a.sibling,a!==null){Z=a;return}Z=a=e}while(a!==null);J===0&&(J=5)}function Ea(e,a,t){var r=z,o=Be.transition;try{Be.transition=null,z=1,Mm(e,a,t,r)}finally{Be.transition=o,z=r}return null}function Mm(e,a,t,r){do ht();while(ha!==null);if((R&6)!==0)throw Error(I(327));t=e.finishedWork;var o=e.finishedLanes;if(t===null)return null;if(e.finishedWork=null,e.finishedLanes=0,t===e.current)throw Error(I(177));e.callbackNode=null,e.callbackPriority=0;var l=t.lanes|t.childLanes;if(dp(e,l),e===ae&&(Z=ae=null,re=0),(t.subtreeFlags&2064)===0&&(t.flags&2064)===0||Ho||(Ho=!0,jf(Jo,function(){return ht(),null})),l=(t.flags&15990)!==0,(t.subtreeFlags&15990)!==0||l){l=Be.transition,Be.transition=null;var u=z;z=1;var n=R;R|=4,Zn.current=null,ym(e,t),zf(t,e),Qp(Xu),al=!!ju,Xu=ju=null,e.current=t,vm(t,e,o),ep(),R=n,z=u,Be.transition=l}else e.current=t;if(Ho&&(Ho=!1,ha=e,Ll=o),l=e.pendingLanes,l===0&&(ya=null),rp(t.stateNode,r),xe(e,$()),a!==null)for(r=e.onRecoverableError,t=0;t<a.length;t++)o=a[t],r(o.value,{componentStack:o.stack,digest:o.digest});if(gl)throw gl=!1,e=mn,mn=null,e;return(Ll&1)!==0&&e.tag!==0&&ht(),l=e.pendingLanes,(l&1)!==0?e===hn?nr++:(nr=0,hn=e):nr=0,Aa(),null}function ht(){if(ha!==null){var e=vi(Ll),a=Be.transition,t=z;try{if(Be.transition=null,z=16>e?16:e,ha===null)var r=!1;else{if(e=ha,ha=null,Ll=0,(R&6)!==0)throw Error(I(331));var o=R;for(R|=4,w=e.current;w!==null;){var l=w,u=l.child;if((w.flags&16)!==0){var n=l.deletions;if(n!==null){for(var s=0;s<n.length;s++){var f=n[s];for(w=f;w!==null;){var h=w;switch(h.tag){case 0:case 11:case 15:lr(8,h,l)}var L=h.child;if(L!==null)L.return=h,w=L;else for(;w!==null;){h=w;var g=h.sibling,v=h.return;if(Rf(h),h===f){w=null;break}if(g!==null){g.return=v,w=g;break}w=v}}}var y=l.alternate;if(y!==null){var S=y.child;if(S!==null){y.child=null;do{var O=S.sibling;S.sibling=null,S=O}while(S!==null)}}w=l}}if((l.subtreeFlags&2064)!==0&&u!==null)u.return=l,w=u;else e:for(;w!==null;){if(l=w,(l.flags&2048)!==0)switch(l.tag){case 0:case 11:case 15:lr(9,l,l.return)}var c=l.sibling;if(c!==null){c.return=l.return,w=c;break e}w=l.return}}var d=e.current;for(w=d;w!==null;){u=w;var p=u.child;if((u.subtreeFlags&2064)!==0&&p!==null)p.return=u,w=p;else e:for(u=d;w!==null;){if(n=w,(n.flags&2048)!==0)try{switch(n.tag){case 0:case 11:case 15:Al(9,n)}}catch(k){K(n,n.return,k)}if(n===u){w=null;break e}var x=n.sibling;if(x!==null){x.return=n.return,w=x;break e}w=n.return}}if(R=o,Aa(),Xe&&typeof Xe.onPostCommitFiberRoot=="function")try{Xe.onPostCommitFiberRoot(Cl,e)}catch{}r=!0}return r}finally{z=t,Be.transition=a}}return!1}function Qd(e,a,t){a=yt(t,a),a=Sf(e,a,1),e=Ca(e,a,1),a=ce(),e!==null&&(kr(e,1,a),xe(e,a))}function K(e,a,t){if(e.tag===3)Qd(e,e,t);else for(;a!==null;){if(a.tag===3){Qd(a,e,t);break}else if(a.tag===1){var r=a.stateNode;if(typeof a.type.getDerivedStateFromError=="function"||typeof r.componentDidCatch=="function"&&(ya===null||!ya.has(r))){e=yt(t,e),e=wf(a,e,1),a=Ca(a,e,1),e=ce(),a!==null&&(kr(a,1,e),xe(a,e));break}}a=a.return}}function Am(e,a,t){var r=e.pingCache;r!==null&&r.delete(a),a=ce(),e.pingedLanes|=e.suspendedLanes&t,ae===e&&(re&t)===t&&(J===4||J===3&&(re&130023424)===re&&500>$()-Jn?za(e,0):Yn|=t),xe(e,a)}function Gf(e,a){a===0&&((e.mode&1)===0?a=1:(a=ko,ko<<=1,(ko&130023424)===0&&(ko=4194304)));var t=ce();e=ta(e,a),e!==null&&(kr(e,a,t),xe(e,t))}function Dm(e){var a=e.memoizedState,t=0;a!==null&&(t=a.retryLane),Gf(e,t)}function Fm(e,a){var t=0;switch(e.tag){case 13:var r=e.stateNode,o=e.memoizedState;o!==null&&(t=o.retryLane);break;case 19:r=e.stateNode;break;default:throw Error(I(314))}r!==null&&r.delete(a),Gf(e,t)}var bf;bf=function(e,a,t){if(e!==null)if(e.memoizedProps!==a.pendingProps||ge.current)he=!0;else{if((e.lanes&t)===0&&(a.flags&128)===0)return he=!1,Lm(e,a,t);he=(e.flags&131072)!==0}else he=!1,V&&(a.flags&1048576)!==0&&Ki(a,sl,a.index);switch(a.lanes=0,a.tag){case 2:var r=a.type;jo(e,a),e=a.pendingProps;var o=Lt(a,de.current);mt(a,t),o=jn(null,a,r,e,o,t);var l=Xn();return a.flags|=1,typeof o=="object"&&o!==null&&typeof o.render=="function"&&o.$$typeof===void 0?(a.tag=1,a.memoizedState=null,a.updateQueue=null,Le(r)?(l=!0,ul(a)):l=!1,a.memoizedState=o.state!==null&&o.state!==void 0?o.state:null,_n(a),o.updater=Ml,a.stateNode=o,o._reactInternals=a,tn(a,r,e,t),a=ln(null,a,r,!0,l,t)):(a.tag=0,V&&l&&Rn(a),fe(null,a,o,t),a=a.child),a;case 16:r=a.elementType;e:{switch(jo(e,a),e=a.pendingProps,o=r._init,r=o(r._payload),a.type=r,o=a.tag=Tm(r),e=ze(r,e),o){case 0:a=on(null,a,r,e,t);break e;case 1:a=Hd(null,a,r,e,t);break e;case 11:a=zd(null,a,r,e,t);break e;case 14:a=qd(null,a,r,ze(r.type,e),t);break e}throw Error(I(306,r,""))}return a;case 0:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:ze(r,o),on(e,a,r,o,t);case 1:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:ze(r,o),Hd(e,a,r,o,t);case 3:e:{if(Af(a),e===null)throw Error(I(387));r=a.pendingProps,l=a.memoizedState,o=l.element,ef(e,a),fl(a,r,null,t);var u=a.memoizedState;if(r=u.element,l.isDehydrated)if(l={element:r,isDehydrated:!1,cache:u.cache,pendingSuspenseBoundaries:u.pendingSuspenseBoundaries,transitions:u.transitions},a.updateQueue.baseState=l,a.memoizedState=l,a.flags&256){o=yt(Error(I(423)),a),a=Nd(e,a,r,t,o);break e}else if(r!==o){o=yt(Error(I(424)),a),a=Nd(e,a,r,t,o);break e}else for(Ce=Ia(a.stateNode.containerInfo.firstChild),ye=a,V=!0,He=null,t=Yi(a,null,r,t),a.child=t;t;)t.flags=t.flags&-3|4096,t=t.sibling;else{if(xt(),r===o){a=ra(e,a,t);break e}fe(e,a,r,t)}a=a.child}return a;case 5:return af(a),e===null&&Ju(a),r=a.type,o=a.pendingProps,l=e!==null?e.memoizedProps:null,u=o.children,Ku(r,o)?u=null:l!==null&&Ku(r,l)&&(a.flags|=32),Mf(e,a),fe(e,a,u,t),a.child;case 6:return e===null&&Ju(a),null;case 13:return Df(e,a,t);case 4:return Vn(a,a.stateNode.containerInfo),r=a.pendingProps,e===null?a.child=It(a,null,r,t):fe(e,a,r,t),a.child;case 11:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:ze(r,o),zd(e,a,r,o,t);case 7:return fe(e,a,a.pendingProps,t),a.child;case 8:return fe(e,a,a.pendingProps.children,t),a.child;case 12:return fe(e,a,a.pendingProps.children,t),a.child;case 10:e:{if(r=a.type._context,o=a.pendingProps,l=a.memoizedProps,u=o.value,H(dl,r._currentValue),r._currentValue=u,l!==null)if(Ve(l.value,u)){if(l.children===o.children&&!ge.current){a=ra(e,a,t);break e}}else for(l=a.child,l!==null&&(l.return=a);l!==null;){var n=l.dependencies;if(n!==null){u=l.child;for(var s=n.firstContext;s!==null;){if(s.context===r){if(l.tag===1){s=Je(-1,t&-t),s.tag=2;var f=l.updateQueue;if(f!==null){f=f.shared;var h=f.pending;h===null?s.next=s:(s.next=h.next,h.next=s),f.pending=s}}l.lanes|=t,s=l.alternate,s!==null&&(s.lanes|=t),en(l.return,t,a),n.lanes|=t;break}s=s.next}}else if(l.tag===10)u=l.type===a.type?null:l.child;else if(l.tag===18){if(u=l.return,u===null)throw Error(I(341));u.lanes|=t,n=u.alternate,n!==null&&(n.lanes|=t),en(u,t,a),u=l.sibling}else u=l.child;if(u!==null)u.return=l;else for(u=l;u!==null;){if(u===a){u=null;break}if(l=u.sibling,l!==null){l.return=u.return,u=l;break}u=u.return}l=u}fe(e,a,o.children,t),a=a.child}return a;case 9:return o=a.type,r=a.pendingProps.children,mt(a,t),o=Te(o),r=r(o),a.flags|=1,fe(e,a,r,t),a.child;case 14:return r=a.type,o=ze(r,a.pendingProps),o=ze(r.type,o),qd(e,a,r,o,t);case 15:return kf(e,a,a.type,a.pendingProps,t);case 17:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:ze(r,o),jo(e,a),a.tag=1,Le(r)?(e=!0,ul(a)):e=!1,mt(a,t),vf(a,r,o),tn(a,r,o,t),ln(null,a,r,!0,e,t);case 19:return Ff(e,a,t);case 22:return Pf(e,a,t)}throw Error(I(156,a.tag))};function jf(e,a){return xi(e,a)}function Bm(e,a,t,r){this.tag=e,this.key=t,this.sibling=this.child=this.return=this.stateNode=this.type=this.elementType=null,this.index=0,this.ref=null,this.pendingProps=a,this.dependencies=this.memoizedState=this.updateQueue=this.memoizedProps=null,this.mode=r,this.subtreeFlags=this.flags=0,this.deletions=null,this.childLanes=this.lanes=0,this.alternate=null}function Fe(e,a,t,r){return new Bm(e,a,t,r)}function rs(e){return e=e.prototype,!(!e||!e.isReactComponent)}function Tm(e){if(typeof e=="function")return rs(e)?1:0;if(e!=null){if(e=e.$$typeof,e===vn)return 11;if(e===Sn)return 14}return 2}function Sa(e,a){var t=e.alternate;return t===null?(t=Fe(e.tag,a,e.key,e.mode),t.elementType=e.elementType,t.type=e.type,t.stateNode=e.stateNode,t.alternate=e,e.alternate=t):(t.pendingProps=a,t.type=e.type,t.flags=0,t.subtreeFlags=0,t.deletions=null),t.flags=e.flags&14680064,t.childLanes=e.childLanes,t.lanes=e.lanes,t.child=e.child,t.memoizedProps=e.memoizedProps,t.memoizedState=e.memoizedState,t.updateQueue=e.updateQueue,a=e.dependencies,t.dependencies=a===null?null:{lanes:a.lanes,firstContext:a.firstContext},t.sibling=e.sibling,t.index=e.index,t.ref=e.ref,t}function Qo(e,a,t,r,o,l){var u=2;if(r=e,typeof e=="function")rs(e)&&(u=1);else if(typeof e=="string")u=5;else e:switch(e){case Ja:return qa(t.children,o,l,a);case yn:u=8,o|=8;break;case Pu:return e=Fe(12,t,a,o|2),e.elementType=Pu,e.lanes=l,e;case Mu:return e=Fe(13,t,a,o),e.elementType=Mu,e.lanes=l,e;case Au:return e=Fe(19,t,a,o),e.elementType=Au,e.lanes=l,e;case ai:return Fl(t,o,l,a);default:if(typeof e=="object"&&e!==null)switch(e.$$typeof){case Jd:u=10;break e;case ei:u=9;break e;case vn:u=11;break e;case Sn:u=14;break e;case ia:u=16,r=null;break e}throw Error(I(130,e==null?e:typeof e,""))}return a=Fe(u,t,a,o),a.elementType=e,a.type=r,a.lanes=l,a}function qa(e,a,t,r){return e=Fe(7,e,r,a),e.lanes=t,e}function Fl(e,a,t,r){return e=Fe(22,e,r,a),e.elementType=ai,e.lanes=t,e.stateNode={isHidden:!1},e}function Su(e,a,t){return e=Fe(6,e,null,a),e.lanes=t,e}function wu(e,a,t){return a=Fe(4,e.children!==null?e.children:[],e.key,a),a.lanes=t,a.stateNode={containerInfo:e.containerInfo,pendingChildren:null,implementation:e.implementation},a}function Em(e,a,t,r,o){this.tag=a,this.containerInfo=e,this.finishedWork=this.pingCache=this.current=this.pendingChildren=null,this.timeoutHandle=-1,this.callbackNode=this.pendingContext=this.context=null,this.callbackPriority=0,this.eventTimes=nu(0),this.expirationTimes=nu(-1),this.entangledLanes=this.finishedLanes=this.mutableReadLanes=this.expiredLanes=this.pingedLanes=this.suspendedLanes=this.pendingLanes=0,this.entanglements=nu(0),this.identifierPrefix=r,this.onRecoverableError=o,this.mutableSourceEagerHydrationData=null}function os(e,a,t,r,o,l,u,n,s){return e=new Em(e,a,t,n,s),a===1?(a=1,l===!0&&(a|=8)):a=0,l=Fe(3,null,null,a),e.current=l,l.stateNode=e,l.memoizedState={element:r,isDehydrated:t,cache:null,transitions:null,pendingSuspenseBoundaries:null},_n(l),e}function Rm(e,a,t){var r=3<arguments.length&&arguments[3]!==void 0?arguments[3]:null;return{$$typeof:Ya,key:r==null?null:""+r,children:e,containerInfo:a,implementation:t}}function Xf(e){if(!e)return ka;e=e._reactInternals;e:{if(ba(e)!==e||e.tag!==1)throw Error(I(170));var a=e;do{switch(a.tag){case 3:a=a.stateNode.context;break e;case 1:if(Le(a.type)){a=a.stateNode.__reactInternalMemoizedMergedChildContext;break e}}a=a.return}while(a!==null);throw Error(I(171))}if(e.tag===1){var t=e.type;if(Le(t))return ji(e,t,a)}return a}function Kf(e,a,t,r,o,l,u,n,s){return e=os(t,r,!0,e,o,l,u,n,s),e.context=Xf(null),t=e.current,r=ce(),o=va(t),l=Je(r,o),l.callback=a??null,Ca(t,l,o),e.current.lanes=o,kr(e,o,r),xe(e,r),e}function Bl(e,a,t,r){var o=a.current,l=ce(),u=va(o);return t=Xf(t),a.context===null?a.context=t:a.pendingContext=t,a=Je(l,u),a.payload={element:e},r=r===void 0?null:r,r!==null&&(a.callback=r),e=Ca(o,a,u),e!==null&&(_e(e,o,u,l),Wo(e,o,u)),u}function Il(e){if(e=e.current,!e.child)return null;switch(e.child.tag){case 5:return e.child.stateNode;default:return e.child.stateNode}}function $d(e,a){if(e=e.memoizedState,e!==null&&e.dehydrated!==null){var t=e.retryLane;e.retryLane=t!==0&&t<a?t:a}}function ls(e,a){$d(e,a),(e=e.alternate)&&$d(e,a)}function Om(){return null}var Qf=typeof reportError=="function"?reportError:function(e){console.error(e)};function us(e){this._internalRoot=e}Tl.prototype.render=us.prototype.render=function(e){var a=this._internalRoot;if(a===null)throw Error(I(409));Bl(e,a,null,null)};Tl.prototype.unmount=us.prototype.unmount=function(){var e=this._internalRoot;if(e!==null){this._internalRoot=null;var a=e.containerInfo;Wa(function(){Bl(null,e,null,null)}),a[aa]=null}};function Tl(e){this._internalRoot=e}Tl.prototype.unstable_scheduleHydration=function(e){if(e){var a=ki();e={blockedOn:null,target:e,priority:a};for(var t=0;t<ca.length&&a!==0&&a<ca[t].priority;t++);ca.splice(t,0,e),t===0&&Mi(e)}};function ns(e){return!(!e||e.nodeType!==1&&e.nodeType!==9&&e.nodeType!==11)}function El(e){return!(!e||e.nodeType!==1&&e.nodeType!==9&&e.nodeType!==11&&(e.nodeType!==8||e.nodeValue!==" react-mount-point-unstable "))}function Zd(){}function Um(e,a,t,r,o){if(o){if(typeof r=="function"){var l=r;r=function(){var f=Il(u);l.call(f)}}var u=Kf(a,r,e,0,null,!1,!1,"",Zd);return e._reactRootContainer=u,e[aa]=u.current,gr(e.nodeType===8?e.parentNode:e),Wa(),u}for(;o=e.lastChild;)e.removeChild(o);if(typeof r=="function"){var n=r;r=function(){var f=Il(s);n.call(f)}}var s=os(e,0,!1,null,null,!1,!1,"",Zd);return e._reactRootContainer=s,e[aa]=s.current,gr(e.nodeType===8?e.parentNode:e),Wa(function(){Bl(a,s,t,r)}),s}function Rl(e,a,t,r,o){var l=t._reactRootContainer;if(l){var u=l;if(typeof o=="function"){var n=o;o=function(){var s=Il(u);n.call(s)}}Bl(a,u,e,o)}else u=Um(t,a,e,o,r);return Il(u)}Si=function(e){switch(e.tag){case 3:var a=e.stateNode;if(a.current.memoizedState.isDehydrated){var t=Zt(a.pendingLanes);t!==0&&(Pn(a,t|1),xe(a,$()),(R&6)===0&&(vt=$()+500,Aa()))}break;case 13:Wa(function(){var r=ta(e,1);if(r!==null){var o=ce();_e(r,e,1,o)}}),ls(e,1)}};Mn=function(e){if(e.tag===13){var a=ta(e,134217728);if(a!==null){var t=ce();_e(a,e,134217728,t)}ls(e,134217728)}};wi=function(e){if(e.tag===13){var a=va(e),t=ta(e,a);if(t!==null){var r=ce();_e(t,e,a,r)}ls(e,a)}};ki=function(){return z};Pi=function(e,a){var t=z;try{return z=e,a()}finally{z=t}};qu=function(e,a,t){switch(a){case"input":if(Bu(e,t),a=t.name,t.type==="radio"&&a!=null){for(t=e;t.parentNode;)t=t.parentNode;for(t=t.querySelectorAll("input[name="+JSON.stringify(""+a)+'][type="radio"]'),a=0;a<t.length;a++){var r=t[a];if(r!==e&&r.form===e.form){var o=wl(r);if(!o)throw Error(I(90));ri(r),Bu(r,o)}}}break;case"textarea":li(e,t);break;case"select":a=t.value,a!=null&&it(e,!!t.multiple,a,!1)}};ci=es;pi=Wa;var zm={usingClientEntryPoint:!1,Events:[Mr,rt,wl,ii,fi,es]},Xt={findFiberByHostInstance:Ra,bundleType:0,version:"18.3.1",rendererPackageName:"react-dom"},qm={bundleType:Xt.bundleType,version:Xt.version,rendererPackageName:Xt.rendererPackageName,rendererConfig:Xt.rendererConfig,overrideHookState:null,overrideHookStateDeletePath:null,overrideHookStateRenamePath:null,overrideProps:null,overridePropsDeletePath:null,overridePropsRenamePath:null,setErrorHandler:null,setSuspenseHandler:null,scheduleUpdate:null,currentDispatcherRef:oa.ReactCurrentDispatcher,findHostInstanceByFiber:function(e){return e=gi(e),e===null?null:e.stateNode},findFiberByHostInstance:Xt.findFiberByHostInstance||Om,findHostInstancesForRefresh:null,scheduleRefresh:null,scheduleRoot:null,setRefreshHandler:null,getCurrentFiber:null,reconcilerVersion:"18.3.1-next-f1338f8080-20240426"};if(typeof __REACT_DEVTOOLS_GLOBAL_HOOK__<"u"&&(Kt=__REACT_DEVTOOLS_GLOBAL_HOOK__,!Kt.isDisabled&&Kt.supportsFiber))try{Cl=Kt.inject(qm),Xe=Kt}catch{}var Kt;we.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED=zm;we.createPortal=function(e,a){var t=2<arguments.length&&arguments[2]!==void 0?arguments[2]:null;if(!ns(a))throw Error(I(200));return Rm(e,a,null,t)};we.createRoot=function(e,a){if(!ns(e))throw Error(I(299));var t=!1,r="",o=Qf;return a!=null&&(a.unstable_strictMode===!0&&(t=!0),a.identifierPrefix!==void 0&&(r=a.identifierPrefix),a.onRecoverableError!==void 0&&(o=a.onRecoverableError)),a=os(e,1,!1,null,null,t,!1,r,o),e[aa]=a.current,gr(e.nodeType===8?e.parentNode:e),new us(a)};we.findDOMNode=function(e){if(e==null)return null;if(e.nodeType===1)return e;var a=e._reactInternals;if(a===void 0)throw typeof e.render=="function"?Error(I(188)):(e=Object.keys(e).join(","),Error(I(268,e)));return e=gi(a),e=e===null?null:e.stateNode,e};we.flushSync=function(e){return Wa(e)};we.hydrate=function(e,a,t){if(!El(a))throw Error(I(200));return Rl(null,e,a,!0,t)};we.hydrateRoot=function(e,a,t){if(!ns(e))throw Error(I(405));var r=t!=null&&t.hydratedSources||null,o=!1,l="",u=Qf;if(t!=null&&(t.unstable_strictMode===!0&&(o=!0),t.identifierPrefix!==void 0&&(l=t.identifierPrefix),t.onRecoverableError!==void 0&&(u=t.onRecoverableError)),a=Kf(a,null,e,1,t??null,o,!1,l,u),e[aa]=a.current,gr(e),r)for(e=0;e<r.length;e++)t=r[e],o=t._getVersion,o=o(t._source),a.mutableSourceEagerHydrationData==null?a.mutableSourceEagerHydrationData=[t,o]:a.mutableSourceEagerHydrationData.push(t,o);return new Tl(a)};we.render=function(e,a,t){if(!El(a))throw Error(I(200));return Rl(null,e,a,!1,t)};we.unmountComponentAtNode=function(e){if(!El(e))throw Error(I(40));return e._reactRootContainer?(Wa(function(){Rl(null,null,e,!1,function(){e._reactRootContainer=null,e[aa]=null})}),!0):!1};we.unstable_batchedUpdates=es;we.unstable_renderSubtreeIntoContainer=function(e,a,t,r){if(!El(t))throw Error(I(200));if(e==null||e._reactInternals===void 0)throw Error(I(38));return Rl(e,a,t,!1,r)};we.version="18.3.1-next-f1338f8080-20240426"});var Jf=Fa((Qm,Yf)=>{"use strict";function Zf(){if(!(typeof __REACT_DEVTOOLS_GLOBAL_HOOK__>"u"||typeof __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE!="function"))try{__REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE(Zf)}catch(e){console.error(e)}}Zf(),Yf.exports=$f()});var ac=Fa(ss=>{"use strict";var ec=Jf();ss.createRoot=ec.createRoot,ss.hydrateRoot=ec.hydrateRoot;var $m});var i=co(zt()),sc=co(ac());var Ul=co(zt());/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var tc=e=>e.replace(/([a-z0-9])([A-Z])/g,"$1-$2").toLowerCase(),Ol=(...e)=>e.filter((a,t,r)=>!!a&&a.trim()!==""&&r.indexOf(a)===t).join(" ").trim();var Dr=co(zt());/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var rc={xmlns:"http://www.w3.org/2000/svg",width:24,height:24,viewBox:"0 0 24 24",fill:"none",stroke:"currentColor",strokeWidth:2,strokeLinecap:"round",strokeLinejoin:"round"};/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var oc=(0,Dr.forwardRef)(({color:e="currentColor",size:a=24,strokeWidth:t=2,absoluteStrokeWidth:r,className:o="",children:l,iconNode:u,...n},s)=>(0,Dr.createElement)("svg",{ref:s,...rc,width:a,height:a,stroke:e,strokeWidth:r?Number(t)*24/Number(a):t,className:Ol("lucide",o),...n},[...u.map(([f,h])=>(0,Dr.createElement)(f,h)),...Array.isArray(l)?l:[l]]));/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var P=(e,a)=>{let t=(0,Ul.forwardRef)(({className:r,...o},l)=>(0,Ul.createElement)(oc,{ref:l,iconNode:a,className:Ol(`lucide-${tc(e)}`,r),...o}));return t.displayName=`${e}`,t};/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var ja=P("Album",[["rect",{width:"18",height:"18",x:"3",y:"3",rx:"2",ry:"2",key:"1m3agn"}],["polyline",{points:"11 3 11 11 14 8 17 11 17 3",key:"1wcwz3"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var kt=P("ArrowLeft",[["path",{d:"m12 19-7-7 7-7",key:"1l729n"}],["path",{d:"M19 12H5",key:"x3x0zl"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Fr=P("ArrowUpDown",[["path",{d:"m21 16-4 4-4-4",key:"f6ql7i"}],["path",{d:"M17 20V4",key:"1ejh1v"}],["path",{d:"m3 8 4-4 4 4",key:"11wl7u"}],["path",{d:"M7 4v16",key:"1glfcx"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Br=P("CheckCheck",[["path",{d:"M18 6 7 17l-5-5",key:"116fxf"}],["path",{d:"m22 10-7.5 7.5L13 16",key:"ke71qq"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Tr=P("ChevronLeft",[["path",{d:"m15 18-6-6 6-6",key:"1wnfg3"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Er=P("ChevronRight",[["path",{d:"m9 18 6-6-6-6",key:"mthhwq"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var la=P("CircleCheck",[["circle",{cx:"12",cy:"12",r:"10",key:"1mglay"}],["path",{d:"m9 12 2 2 4-4",key:"dzmm74"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Pt=P("Circle",[["circle",{cx:"12",cy:"12",r:"10",key:"1mglay"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Rr=P("Copy",[["rect",{width:"14",height:"14",x:"8",y:"8",rx:"2",ry:"2",key:"17jyea"}],["path",{d:"M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2",key:"zix9uf"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Mt=P("Download",[["path",{d:"M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4",key:"ih7n3h"}],["polyline",{points:"7 10 12 15 17 10",key:"2ggqvy"}],["line",{x1:"12",x2:"12",y1:"15",y2:"3",key:"1vk2je"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Or=P("Film",[["rect",{width:"18",height:"18",x:"3",y:"3",rx:"2",key:"afitv7"}],["path",{d:"M7 3v18",key:"bbkbws"}],["path",{d:"M3 7.5h4",key:"zfgn84"}],["path",{d:"M3 12h18",key:"1i2n21"}],["path",{d:"M3 16.5h4",key:"1230mu"}],["path",{d:"M17 3v18",key:"in4fa5"}],["path",{d:"M17 7.5h4",key:"myr1c1"}],["path",{d:"M17 16.5h4",key:"go4c1d"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Ur=P("FolderInput",[["path",{d:"M2 9V5a2 2 0 0 1 2-2h3.9a2 2 0 0 1 1.69.9l.81 1.2a2 2 0 0 0 1.67.9H20a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2v-1",key:"fm4g5t"}],["path",{d:"M2 13h10",key:"pgb2dq"}],["path",{d:"m9 16 3-3-3-3",key:"6m91ic"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var zr=P("FolderPlus",[["path",{d:"M12 10v6",key:"1bos4e"}],["path",{d:"M9 13h6",key:"1uhe8q"}],["path",{d:"M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2Z",key:"1kt360"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var qr=P("ImageOff",[["line",{x1:"2",x2:"22",y1:"2",y2:"22",key:"a6p6uj"}],["path",{d:"M10.41 10.41a2 2 0 1 1-2.83-2.83",key:"1bzlo9"}],["line",{x1:"13.5",x2:"6",y1:"13.5",y2:"21",key:"1q0aeu"}],["line",{x1:"18",x2:"21",y1:"12",y2:"15",key:"5mozeu"}],["path",{d:"M3.59 3.59A1.99 1.99 0 0 0 3 5v14a2 2 0 0 0 2 2h14c.55 0 1.052-.22 1.41-.59",key:"mmje98"}],["path",{d:"M21 15V5a2 2 0 0 0-2-2H9",key:"43el77"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Hr=P("Image",[["rect",{width:"18",height:"18",x:"3",y:"3",rx:"2",ry:"2",key:"1m3agn"}],["circle",{cx:"9",cy:"9",r:"2",key:"af1f0g"}],["path",{d:"m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21",key:"1xmnt7"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var At=P("Images",[["path",{d:"M18 22H4a2 2 0 0 1-2-2V6",key:"pblm9e"}],["path",{d:"m22 13-1.296-1.296a2.41 2.41 0 0 0-3.408 0L11 18",key:"nf6bnh"}],["circle",{cx:"12",cy:"8",r:"2",key:"1822b1"}],["rect",{width:"16",height:"16",x:"6",y:"2",rx:"2",key:"12espp"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Nr=P("Info",[["circle",{cx:"12",cy:"12",r:"10",key:"1mglay"}],["path",{d:"M12 16v-4",key:"1dtifu"}],["path",{d:"M12 8h.01",key:"e9boi3"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var _r=P("LayoutGrid",[["rect",{width:"7",height:"7",x:"3",y:"3",rx:"1",key:"1g98yp"}],["rect",{width:"7",height:"7",x:"14",y:"3",rx:"1",key:"6d4xhi"}],["rect",{width:"7",height:"7",x:"14",y:"14",rx:"1",key:"nxv5o0"}],["rect",{width:"7",height:"7",x:"3",y:"14",rx:"1",key:"1bb6yr"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Vr=P("Moon",[["path",{d:"M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z",key:"a7tn18"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Wr=P("Pencil",[["path",{d:"M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z",key:"1a8usu"}],["path",{d:"m15 5 4 4",key:"1mk7zo"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Gr=P("Play",[["polygon",{points:"6 3 20 12 6 21 6 3",key:"1oa8hb"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var br=P("Plus",[["path",{d:"M5 12h14",key:"1ays0h"}],["path",{d:"M12 5v14",key:"s699le"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var jr=P("RefreshCw",[["path",{d:"M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8",key:"v9h5vc"}],["path",{d:"M21 3v5h-5",key:"1q7to0"}],["path",{d:"M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16",key:"3uifl3"}],["path",{d:"M8 16H3v5",key:"1cv678"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Xr=P("Search",[["circle",{cx:"11",cy:"11",r:"8",key:"4ej97u"}],["path",{d:"m21 21-4.3-4.3",key:"1qie3q"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Kr=P("Smartphone",[["rect",{width:"14",height:"20",x:"5",y:"2",rx:"2",ry:"2",key:"1yt0o3"}],["path",{d:"M12 18h.01",key:"mhygvu"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Qr=P("Sun",[["circle",{cx:"12",cy:"12",r:"4",key:"4exip2"}],["path",{d:"M12 2v2",key:"tus03m"}],["path",{d:"M12 20v2",key:"1lh1kg"}],["path",{d:"m4.93 4.93 1.41 1.41",key:"149t6j"}],["path",{d:"m17.66 17.66 1.41 1.41",key:"ptbguv"}],["path",{d:"M2 12h2",key:"1t8f8n"}],["path",{d:"M20 12h2",key:"1q8mjw"}],["path",{d:"m6.34 17.66-1.41 1.41",key:"1m8zz5"}],["path",{d:"m19.07 4.93-1.41 1.41",key:"1shlcs"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var $r=P("Trash2",[["path",{d:"M3 6h18",key:"d0wm0j"}],["path",{d:"M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6",key:"4alrt4"}],["path",{d:"M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2",key:"v07s0e"}],["line",{x1:"10",x2:"10",y1:"11",y2:"17",key:"1uufr5"}],["line",{x1:"14",x2:"14",y1:"11",y2:"17",key:"xtxkd"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Zr=P("Upload",[["path",{d:"M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4",key:"ih7n3h"}],["polyline",{points:"17 8 12 3 7 8",key:"t8dd8p"}],["line",{x1:"12",x2:"12",y1:"3",y2:"15",key:"widbto"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Dt=P("Wifi",[["path",{d:"M12 20h.01",key:"zekei9"}],["path",{d:"M2 8.82a15 15 0 0 1 20 0",key:"dnpr2z"}],["path",{d:"M5 12.859a10 10 0 0 1 14 0",key:"1x1e6c"}],["path",{d:"M8.5 16.429a5 5 0 0 1 7 0",key:"1bycff"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Ft=P("X",[["path",{d:"M18 6 6 18",key:"1bl5f8"}],["path",{d:"m6 6 12 12",key:"d8bk6v"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var lc=`* {
  box-sizing: border-box;
}

body {
  margin: 0;
  font: 15px/1.45 "Google Sans", "Roboto", "Segoe UI", system-ui, sans-serif;
  -webkit-font-smoothing: antialiased;
}

button,
select,
input {
  font: inherit;
  background: none;
  border: 0;
  color: inherit;
  min-width: 0;
}

button,
select {
  cursor: pointer;
}

button {
  position: relative;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  border-radius: var(--md-sys-shape-full);
  min-height: 40px;
  padding: 8px 12px;
  transition:
    background-color 0.2s var(--md-sys-motion-emphasized),
    box-shadow 0.2s var(--md-sys-motion-emphasized),
    transform 0.16s var(--md-sys-motion-emphasized),
    color 0.2s var(--md-sys-motion-emphasized);
}

button:hover:not(:disabled) {
  background: color-mix(in srgb, var(--md-sys-color-on-surface) 8%, transparent);
}

button:active:not(:disabled) {
  transform: scale(0.97);
}

button:focus-visible,
input:focus-visible,
select:focus-visible {
  outline: 2px solid var(--md-sys-color-primary);
  outline-offset: 2px;
}

button:disabled {
  opacity: 0.38;
  cursor: not-allowed;
}

svg {
  flex: none;
}

h1,
h2,
h3,
p {
  margin: 0;
}

h1 {
  font-size: 28px;
  line-height: 1.2;
  font-weight: 500;
  letter-spacing: -0.6px;
}

h2 {
  font-size: 24px;
  line-height: 1.3;
  font-weight: 500;
  letter-spacing: -0.3px;
}

small {
  font-size: 13px;
  color: var(--md-sys-color-on-surface-variant);
}

/* ===== Material 3 Expressive Design Tokens ===== */
.app {
  /* Shape Scale */
  --md-sys-shape-small: 8px;
  --md-sys-shape-medium: 16px;
  --md-sys-shape-large: 24px;
  --md-sys-shape-extra-large: 28px;
  --md-sys-shape-full: 9999px;

  /* Motion */
  --md-sys-motion-emphasized: cubic-bezier(0.2, 0, 0, 1);
  --md-sys-motion-spring: cubic-bezier(0.2, 0.86, 0.2, 1);

  /* Light Color Scheme (Gapix Expressive Violet + Rose) */
  --md-sys-color-primary: #7a3daa;
  --md-sys-color-on-primary: #ffffff;
  --md-sys-color-primary-container: #eedcff;
  --md-sys-color-on-primary-container: #38006b;

  --md-sys-color-secondary: #68587a;
  --md-sys-color-on-secondary: #ffffff;
  --md-sys-color-secondary-container: #e8def8;
  --md-sys-color-on-secondary-container: #221633;

  --md-sys-color-tertiary: #a62c65;
  --md-sys-color-on-tertiary: #ffffff;
  --md-sys-color-tertiary-container: #ffd2e8;
  --md-sys-color-on-tertiary-container: #500c2d;

  --md-sys-color-surface: #faf5ff;
  --md-sys-color-surface-container-lowest: #ffffff;
  --md-sys-color-surface-container-low: #f4ecfd;
  --md-sys-color-surface-container: #eee5f9;
  --md-sys-color-surface-container-high: #e7ddf3;
  --md-sys-color-surface-container-highest: #dfd3ec;

  --md-sys-color-on-surface: #251934;
  --md-sys-color-on-surface-variant: #615370;
  --md-sys-color-outline: #7e6f8e;
  --md-sys-color-outline-variant: #d4c6e3;

  --md-sys-color-error: #ba1a1a;
  --md-sys-color-error-container: #ffdad6;
  --md-sys-color-inverse-surface: #332940;
  --md-sys-color-inverse-on-surface: #f7edff;

  --md-sys-elevation-1: 0 1px 3px rgba(37, 25, 52, 0.08), 0 1px 2px rgba(37, 25, 52, 0.05);
  --md-sys-elevation-2: 0 3px 10px rgba(37, 25, 52, 0.12), 0 1px 3px rgba(37, 25, 52, 0.08);
  --md-sys-elevation-3: 0 8px 28px rgba(37, 25, 52, 0.18), 0 2px 6px rgba(37, 25, 52, 0.1);

  display: grid;
  height: 100dvh;
  grid-template-columns: 248px 1fr;
  grid-template-rows: 76px minmax(0, 1fr);
  background: var(--md-sys-color-surface);
  color: var(--md-sys-color-on-surface);
  overflow: hidden;
  accent-color: var(--md-sys-color-primary);
}

.app.dark {
  /* Dark Color Scheme (Gapix Expressive Violet + Rose) */
  --md-sys-color-primary: #c6afff;
  --md-sys-color-on-primary: #2d0d54;
  --md-sys-color-primary-container: #4b2b7a;
  --md-sys-color-on-primary-container: #eedcff;

  --md-sys-color-secondary: #cfbfdf;
  --md-sys-color-on-secondary: #362945;
  --md-sys-color-secondary-container: #433258;
  --md-sys-color-on-secondary-container: #eadff8;

  --md-sys-color-tertiary: #ffa4ca;
  --md-sys-color-on-tertiary: #4e0c2d;
  --md-sys-color-tertiary-container: #741f46;
  --md-sys-color-on-tertiary-container: #ffd8e8;

  --md-sys-color-surface: #140a24;
  --md-sys-color-surface-container-lowest: #0e061b;
  --md-sys-color-surface-container-low: #1c1030;
  --md-sys-color-surface-container: #22143a;
  --md-sys-color-surface-container-high: #2b1b47;
  --md-sys-color-surface-container-highest: #362356;

  --md-sys-color-on-surface: #f7edff;
  --md-sys-color-on-surface-variant: #c6b7d6;
  --md-sys-color-outline: #9382a6;
  --md-sys-color-outline-variant: #443159;

  --md-sys-color-error: #ffb4ab;
  --md-sys-color-error-container: #690005;
  --md-sys-color-inverse-surface: #f2e6ff;
  --md-sys-color-inverse-on-surface: #2a1c3d;

  --md-sys-elevation-1: 0 1px 4px rgba(6, 2, 12, 0.35);
  --md-sys-elevation-2: 0 4px 14px rgba(6, 2, 12, 0.45);
  --md-sys-elevation-3: 0 10px 32px rgba(6, 2, 12, 0.55);

  color-scheme: dark;
}

/* ===== M3 Button Variants ===== */
.primary {
  background: var(--md-sys-color-tertiary-container);
  color: var(--md-sys-color-on-tertiary-container);
  padding: 10px 22px;
  min-height: 44px;
  font-weight: 600;
  letter-spacing: 0.1px;
}

.app.dark .primary {
  background: var(--md-sys-color-tertiary);
  color: var(--md-sys-color-on-tertiary);
}

.primary:hover:not(:disabled) {
  background: var(--md-sys-color-tertiary-container);
  box-shadow: var(--md-sys-elevation-1);
  filter: brightness(1.06);
}

.app.dark .primary:hover:not(:disabled) {
  background: var(--md-sys-color-tertiary);
}

.tonal {
  background: var(--md-sys-color-secondary-container);
  color: var(--md-sys-color-on-secondary-container);
  padding: 8px 18px;
  font-weight: 550;
}

.tonal:hover:not(:disabled) {
  background: var(--md-sys-color-secondary-container);
  filter: brightness(1.06);
}

.text-btn {
  color: var(--md-sys-color-primary);
  padding: 8px 16px;
  font-weight: 600;
}

.text-btn:hover:not(:disabled) {
  background: color-mix(in srgb, var(--md-sys-color-primary) 10%, transparent);
}

/* ===== Header & M3 Search Bar ===== */
header {
  grid-column: 1 / -1;
  display: flex;
  align-items: center;
  padding: 0 20px;
  gap: 20px;
}

.brand {
  display: flex;
  align-items: center;
  gap: 11px;
  font-size: 25px;
  letter-spacing: -1px;
  font-weight: 650;
  min-width: 212px;
  color: var(--md-sys-color-on-surface);
}

.search,
.tools,
.heading,
.head,
.controls,
.sorting,
.slider,
.status div,
.cap,
.bar,
.vtop {
  display: flex;
  align-items: center;
}

/* M3 Search Bar: 56px pill, surface-container-high */
.search {
  flex: 1;
  max-width: 720px;
  border-radius: var(--md-sys-shape-full);
  background: var(--md-sys-color-surface-container-high);
  color: var(--md-sys-color-on-surface);
  padding: 0 12px 0 20px;
  gap: 12px;
  height: 56px;
  transition:
    background-color 0.2s var(--md-sys-motion-emphasized),
    box-shadow 0.2s var(--md-sys-motion-emphasized);
}

.search svg {
  color: var(--md-sys-color-on-surface-variant);
}

.search:focus-within {
  background: var(--md-sys-color-surface-container-highest);
  box-shadow: var(--md-sys-elevation-2);
}

.search input {
  flex: 1;
  outline: none;
  font-size: 15px;
}

.search input::placeholder {
  color: var(--md-sys-color-on-surface-variant);
}

.tools {
  margin-left: auto;
  gap: 6px;
}

.tools .primary {
  margin-left: 8px;
}

/* ===== M3 Navigation Drawer / Rail / Bottom Bar ===== */
aside {
  display: flex;
  flex-direction: column;
  padding: 4px 14px 18px;
  min-height: 0;
}

nav,
.short {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

nav button {
  justify-content: flex-start;
  gap: 14px;
  padding: 0 20px;
  min-height: 52px;
  font-weight: 500;
  color: var(--md-sys-color-on-surface-variant);
}

nav button.active {
  background: var(--md-sys-color-secondary-container);
  color: var(--md-sys-color-on-secondary-container);
  font-weight: 600;
}

.app.dark nav button.active {
  background: var(--md-sys-color-primary);
  color: var(--md-sys-color-on-primary);
}

nav button.active svg {
  animation: m3-pop 0.34s var(--md-sys-motion-spring);
}

@keyframes m3-pop {
  from {
    transform: rotate(-14deg) scale(0.72);
  }
  70% {
    transform: rotate(4deg) scale(1.12);
  }
  to {
    transform: none;
  }
}

.short {
  margin-top: 20px;
  border-top: 1px solid var(--md-sys-color-outline-variant);
  padding-top: 12px;
  overflow: auto;
  scrollbar-width: thin;
}

.cap {
  font-size: 13px;
  font-weight: 600;
  letter-spacing: 0.2px;
  color: var(--md-sys-color-on-surface-variant);
  padding: 0 6px 0 16px;
  justify-content: space-between;
  min-height: 40px;
}

.short button {
  justify-content: flex-start;
  padding: 0 12px 0 14px;
  gap: 10px;
  font-size: 14px;
  font-weight: 450;
  min-height: 44px;
  border-radius: var(--md-sys-shape-medium);
  color: var(--md-sys-color-on-surface);
}

.short .selected {
  background: var(--md-sys-color-surface-container-high);
  color: var(--md-sys-color-on-surface);
  font-weight: 600;
}

.short img {
  width: 30px;
  height: 30px;
  border-radius: 10px;
  object-fit: cover;
}

.short small {
  margin-left: auto;
}

.short span,
.album b,
.vtop span,
.heading h1 {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.status {
  margin-top: auto;
  background: var(--md-sys-color-surface-container-high);
  border-radius: var(--md-sys-shape-large);
  padding: 14px 18px;
}

.status div {
  gap: 8px;
  font-weight: 600;
  font-size: 14px;
  color: var(--md-sys-color-primary);
}

.status small {
  display: block;
  margin-top: 4px;
}

/* ===== Main Gallery Container ===== */
main {
  background: var(--md-sys-color-surface-container-lowest);
  border-radius: var(--md-sys-shape-extra-large);
  margin: 0 16px 16px 0;
  display: flex;
  flex-direction: column;
  position: relative;
  min-width: 0;
  overflow: hidden;
  padding: 0 28px 0 24px;
  border: 1px solid color-mix(in srgb, var(--md-sys-color-outline-variant) 45%, transparent);
}

.app.dark main {
  background: var(--md-sys-color-surface-container-low);
}

.head {
  justify-content: space-between;
  padding: 20px 8px 10px 0;
  gap: 14px;
}

.heading {
  gap: 8px;
  min-width: 0;
}

.heading > div {
  min-width: 0;
}

.heading small {
  display: block;
  margin-top: 3px;
  overflow-wrap: anywhere;
}

.controls {
  gap: 12px;
}

.sorting {
  gap: 6px;
  color: var(--md-sys-color-on-surface-variant);
  background: var(--md-sys-color-surface-container-high);
  border-radius: var(--md-sys-shape-full);
  padding: 0 14px;
  min-height: 40px;
  font-size: 14px;
  font-weight: 500;
}

.sorting select {
  padding: 6px 2px;
  outline: none;
}

/* M3 Slider */
.slider {
  gap: 8px;
  color: var(--md-sys-color-on-surface-variant);
  font-size: 14px;
}

.slider input[type="range"] {
  appearance: none;
  width: 96px;
  height: 28px;
  background: transparent;
  cursor: pointer;
}

.slider input[type="range"]::-webkit-slider-runnable-track {
  height: 6px;
  border-radius: var(--md-sys-shape-full);
  background: var(--md-sys-color-surface-container-highest);
}

.slider input[type="range"]::-webkit-slider-thumb {
  appearance: none;
  width: 18px;
  height: 18px;
  margin-top: -6px;
  border-radius: var(--md-sys-shape-full);
  background: var(--md-sys-color-primary);
  box-shadow: var(--md-sys-elevation-1);
  transition: transform 0.16s var(--md-sys-motion-emphasized);
}

.slider input[type="range"]:hover::-webkit-slider-thumb {
  transform: scale(1.15);
}

.slider input[type="range"]::-moz-range-track {
  height: 6px;
  border-radius: var(--md-sys-shape-full);
  background: var(--md-sys-color-surface-container-highest);
}

.slider input[type="range"]::-moz-range-thumb {
  width: 18px;
  height: 18px;
  border: 0;
  border-radius: var(--md-sys-shape-full);
  background: var(--md-sys-color-primary);
  box-shadow: var(--md-sys-elevation-1);
}

.controls button.active {
  background: var(--md-sys-color-primary-container);
  color: var(--md-sys-color-on-primary-container);
}

/* ===== Custom Gallery Grid & Cookie Morphing Selection ===== */
.scroller {
  flex: 1;
  overflow: auto;
  scrollbar-width: none;
  scrollbar-gutter: auto;
  padding: 0;
  overscroll-behavior: contain;
}

.line,
h3 {
  position: absolute;
  display: flex;
  align-items: center;
  left: 0;
  right: 0;
}

h3 {
  height: 52px;
  font: 600 20px Georgia, "Noto Serif", serif;
  justify-content: space-between;
  letter-spacing: -0.35px;
  color: var(--md-sys-color-on-surface);
}

h3 button {
  color: var(--md-sys-color-primary);
}

.tile,
.album > div {
  position: relative;
  overflow: hidden;
  background: var(--md-sys-color-surface-container-high);
  border-radius: var(--md-sys-shape-small);
}

.tile button.open,
.album > div {
  padding: 0;
  width: 100%;
  height: 100%;
  display: grid;
  place-items: center;
  border-radius: 0;
}

.tile img,
.album img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  position: absolute;
  inset: 0;
  clip-path: var(--square);
  transition:
    clip-path 0.32s var(--md-sys-motion-spring),
    transform 0.28s var(--md-sys-motion-emphasized);
}

.tile:hover img,
.album:hover img {
  transform: scale(1.04);
}

.tile.on {
  background: var(--md-sys-color-primary-container);
}

.tile.on img,
.tile.on:hover img {
  clip-path: var(--petal);
  transform: scale(0.92);
}

.check {
  position: absolute;
  top: 2px;
  left: 2px;
  color: white;
  opacity: 0;
  filter: drop-shadow(0 1px 3px rgba(0, 0, 0, 0.55));
}

.tile:hover .check,
.check:focus,
.check.visible {
  opacity: 1;
}

.check svg {
  fill: rgba(0, 0, 0, 0.25);
}

.tile.on .check svg {
  fill: var(--md-sys-color-primary);
  stroke: var(--md-sys-color-on-primary);
  animation: m3-pop 0.25s var(--md-sys-motion-spring);
}

.tile em {
  position: absolute;
  right: 8px;
  top: 8px;
  font-size: 12px;
  font-weight: 550;
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 4px 8px;
  border-radius: var(--md-sys-shape-full);
  background: rgba(15, 10, 24, 0.65);
  backdrop-filter: blur(4px);
  color: white;
  font-style: normal;
}

.album {
  display: block;
  text-align: left;
  border-radius: var(--md-sys-shape-medium);
  padding: 0;
}

.album > div {
  border-radius: 20px;
}

.album b {
  display: block;
  margin: 10px 4px 2px;
  font-weight: 600;
}

.album small {
  margin-left: 4px;
}

/* ===== Custom Vertical Timeline Slider ===== */
.rail {
  position: absolute;
  right: 5px;
  bottom: 14px;
  width: 22px;
  display: grid;
  place-items: center;
}

.rail input {
  writing-mode: vertical-lr;
  appearance: none;
  width: 22px;
  height: 100%;
  margin: 0;
  background: linear-gradient(
      var(--md-sys-color-outline-variant),
      var(--md-sys-color-outline-variant)
    )
    center / 3px 100% no-repeat;
  cursor: grab;
  touch-action: none;
}

.rail input::-webkit-slider-thumb {
  appearance: none;
  width: 12px;
  height: 52px;
  background: var(--md-sys-color-primary);
  border-radius: var(--md-sys-shape-full);
  transition:
    width 0.2s var(--md-sys-motion-emphasized),
    background-color 0.2s;
}

.rail input::-moz-range-thumb {
  width: 12px;
  height: 52px;
  background: var(--md-sys-color-primary);
  border: none;
  border-radius: var(--md-sys-shape-full);
}

.rail input:active::-webkit-slider-thumb,
.rail input:hover::-webkit-slider-thumb {
  width: 18px;
  background: var(--md-sys-color-tertiary);
}

.rail b {
  position: absolute;
  right: 32px;
  white-space: nowrap;
  padding: 12px 20px;
  background: var(--md-sys-color-tertiary);
  color: var(--md-sys-color-on-tertiary);
  border-radius: 24px 24px 6px 24px;
  pointer-events: none;
  box-shadow: var(--md-sys-elevation-2);
  font-weight: 600;
}

/* ===== M3 Floating Selection Toolbar ===== */
.bar {
  position: absolute;
  bottom: 20px;
  left: 50%;
  transform: translateX(-50%);
  padding: 6px 14px;
  gap: 4px;
  background: var(--md-sys-color-surface-container-highest);
  color: var(--md-sys-color-on-surface);
  border: 1px solid var(--md-sys-color-outline-variant);
  border-radius: var(--md-sys-shape-full);
  box-shadow: var(--md-sys-elevation-3);
  white-space: nowrap;
  max-width: 96%;
  overflow: auto;
  animation: m3-rise 0.22s var(--md-sys-motion-emphasized);
}

.bar b {
  margin-right: 10px;
  font-weight: 600;
}

.bar button:hover:not(:disabled) {
  background: var(--md-sys-color-primary-container);
  color: var(--md-sys-color-on-primary-container);
}

/* ===== M3 Snackbar ===== */
.notice {
  position: fixed;
  bottom: 88px;
  left: 50%;
  transform: translateX(-50%);
  background: var(--md-sys-color-inverse-surface);
  color: var(--md-sys-color-inverse-on-surface);
  border-radius: var(--md-sys-shape-medium);
  padding: 14px 22px;
  max-width: min(92vw, 520px);
  box-shadow: var(--md-sys-elevation-3);
  z-index: 12;
  font-size: 14px;
  font-weight: 500;
  animation: m3-rise 0.2s var(--md-sys-motion-emphasized);
}

@keyframes m3-rise {
  from {
    opacity: 0;
    transform: translate(-50%, 10px);
  }
  to {
    opacity: 1;
    transform: translate(-50%, 0);
  }
}

/* ===== M3 Dialog & Login ===== */
.veil,
.viewer,
.login {
  position: fixed;
  inset: 0;
  display: grid;
  place-items: center;
  z-index: 6;
  background: rgba(14, 6, 27, 0.56);
  backdrop-filter: blur(4px);
}

.login {
  background: var(--md-sys-color-surface);
  backdrop-filter: none;
  padding: 16px;
  overflow: auto;
}

.login form,
.dialog {
  background: var(--md-sys-color-surface-container-high);
  color: var(--md-sys-color-on-surface);
  border-radius: var(--md-sys-shape-extra-large);
  padding: 28px 32px;
  width: min(100%, 420px);
  box-shadow: var(--md-sys-elevation-3);
}

.login form {
  padding: 40px 36px;
  background: var(--md-sys-color-surface-container-low);
  text-align: center;
  border: 1px solid color-mix(in srgb, var(--md-sys-color-outline-variant) 50%, transparent);
}

.login .brand {
  justify-content: center;
  min-width: 0;
}

.login h1 {
  margin: 14px auto 8px;
}

.art {
  margin: 28px auto 18px;
  width: 120px;
  height: 120px;
  clip-path: var(--petal);
  background: var(--md-sys-color-primary-container);
  color: var(--md-sys-color-on-primary-container);
  display: grid;
  place-items: center;
  position: relative;
}

.art svg + svg {
  position: absolute;
  right: 22px;
  top: 23px;
  border-radius: 50%;
  background: var(--md-sys-color-primary-container);
  padding: 4px;
}

.login input,
.dialog input,
.dialog select {
  width: 100%;
  background: var(--md-sys-color-surface-container-highest);
  border: 1px solid var(--md-sys-color-outline-variant);
  border-radius: var(--md-sys-shape-medium);
  padding: 14px 16px;
  margin: 18px auto 14px;
  transition: border-color 0.2s;
}

.login input:focus,
.dialog input:focus,
.dialog select:focus {
  border-color: var(--md-sys-color-primary);
}

.login input {
  text-align: center;
  font-size: 30px;
  letter-spacing: 0.55em;
  padding-left: 1em;
}

.login button {
  width: 100%;
  min-height: 48px;
}

.login p,
.dialog p,
.empty p {
  color: var(--md-sys-color-on-surface-variant);
  line-height: 1.55;
  margin: 10px 0;
}

.login .error {
  color: var(--md-sys-color-error);
  font-size: 14px;
  font-weight: 500;
}

.dialog {
  max-width: 94vw;
}

.dialog > div {
  display: flex;
  gap: 8px;
  justify-content: flex-end;
  margin-top: 20px;
}

.empty {
  text-align: center;
  margin: 14vh auto;
  color: var(--md-sys-color-on-surface-variant);
}

.empty h2 {
  margin: 16px auto 8px;
  color: var(--md-sys-color-on-surface);
}

/* ===== Custom Photo & Video Viewer ===== */
.viewer {
  background: #0a0612;
  color: #f7edff;
  display: flex;
  flex-direction: column;
  backdrop-filter: none;
}

.vtop {
  width: 100%;
  gap: 10px;
  padding: 10px 16px;
  background: linear-gradient(rgba(10, 6, 18, 0.72), transparent);
}

.vtop span {
  flex: 1;
  font-weight: 500;
}

.stage {
  flex: 1;
  min-height: 0;
  overflow: auto;
  width: 100%;
  display: grid;
  place-items: center;
}

.stage img,
.stage video {
  max-height: calc(100dvh - 116px);
  max-width: 100vw;
  cursor: zoom-in;
}

.stage img.zoom {
  max-height: none;
  max-width: none;
  cursor: zoom-out;
}

.viewer .prev,
.viewer .next {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  width: 48px;
  height: 48px;
  background: rgba(43, 27, 71, 0.78);
  color: #f7edff;
  backdrop-filter: blur(6px);
}

.prev {
  left: 16px;
}

.next {
  right: 16px;
}

.viewer p {
  padding: 10px 18px;
  margin-bottom: 12px;
  border-radius: var(--md-sys-shape-full);
  background: rgba(43, 27, 71, 0.78);
  font-size: 13px;
}

.viewer button:hover:not(:disabled) {
  background: rgba(92, 64, 140, 0.85);
}

.spin svg {
  animation: roll 0.9s linear infinite;
}

@keyframes roll {
  to {
    transform: rotate(360deg);
  }
}

/* ===== Responsive Breakpoints: Navigation Rail (<=920px) & Bottom Bar (<=660px) ===== */
@media (max-width: 920px) {
  .app {
    grid-template-columns: 92px 1fr;
  }
  aside {
    padding: 4px 6px;
  }
  .short,
  .status,
  .slider {
    display: none;
  }
  nav button {
    padding: 8px 4px;
    flex-direction: column;
    border-radius: 20px;
    gap: 4px;
    font-size: 12px;
    min-height: 58px;
  }
  header {
    gap: 12px;
    padding: 0 14px;
  }
  .brand {
    min-width: 0;
  }
  main {
    padding-left: 16px;
  }
  .tools .primary {
    margin: 0;
    padding: 10px 12px;
  }
  .tools span {
    display: none;
  }
}

@media (max-width: 660px) {
  .app {
    display: flex;
    flex-direction: column;
  }
  main {
    flex: 1;
    margin: 0;
    border-radius: 22px 22px 0 0;
    padding: 0 22px 0 6px;
    border-bottom: 0;
  }
  .head {
    padding: 14px 4px 8px;
  }
  .heading h1 {
    font-size: 22px;
  }
  .heading small {
    font-size: 12px;
  }
  .controls {
    gap: 4px;
  }
  .sorting {
    font-size: 13px;
    padding: 0 10px;
    min-height: 36px;
  }
  .rail {
    right: 1px;
  }
  aside {
    order: 3;
    background: var(--md-sys-color-surface-container);
    padding: 6px 8px calc(6px + env(safe-area-inset-bottom, 0px));
    border-top: 1px solid color-mix(in srgb, var(--md-sys-color-outline-variant) 45%, transparent);
  }
  nav {
    flex-direction: row;
    gap: 6px;
  }
  nav button {
    flex: 1;
    min-height: 54px;
    border-radius: var(--md-sys-shape-full);
  }
  header {
    flex-wrap: wrap;
    gap: 8px;
    padding: 8px 12px 10px;
  }
  .search {
    order: 3;
    min-width: 100%;
    height: 48px;
  }
  .tools {
    gap: 2px;
  }
  .bar {
    padding: 4px 8px;
    gap: 2px;
  }
  .bar b {
    margin: 0 4px;
    font-size: 13px;
  }
  .bar button {
    padding: 8px;
  }
  .brand {
    font-size: 20px;
    gap: 8px;
  }
  .brand svg {
    width: 30px;
    height: 30px;
  }
  h3 {
    font-size: 16px;
    padding-left: 4px;
  }
  .login form {
    padding: 28px 22px;
  }
  .check {
    opacity: 1;
  }
  .tile em {
    top: auto;
    bottom: 6px;
  }
  .tile {
    border-radius: 6px;
  }
  .dialog {
    padding: 24px;
  }
}

@media (prefers-reduced-motion: reduce) {
  * {
    transition: none !important;
    animation: none !important;
  }
}

/* Cookie Morphing Clip Paths */
:root {
  --square: polygon(
    100% 50%,
    100% 52.62%,
    100% 55.26%,
    100% 57.92%,
    100% 60.63%,
    100% 63.4%,
    100% 66.25%,
    100% 69.19%,
    100% 72.26%,
    100% 75.48%,
    100% 78.87%,
    100% 82.47%,
    100% 86.33%,
    100% 90.49%,
    100% 95.02%,
    100% 100%,
    95.02% 100%,
    90.49% 100%,
    86.33% 100%,
    82.47% 100%,
    78.87% 100%,
    75.48% 100%,
    72.26% 100%,
    69.19% 100%,
    66.25% 100%,
    63.4% 100%,
    60.63% 100%,
    57.92% 100%,
    55.26% 100%,
    52.62% 100%,
    50% 100%,
    47.38% 100%,
    44.74% 100%,
    42.08% 100%,
    39.37% 100%,
    36.6% 100%,
    33.75% 100%,
    30.81% 100%,
    27.74% 100%,
    24.52% 100%,
    21.13% 100%,
    17.53% 100%,
    13.67% 100%,
    9.51% 100%,
    4.98% 100%,
    0% 100%,
    0% 95.02%,
    -0% 90.49%,
    0% 86.33%,
    0% 82.47%,
    0% 78.87%,
    0% 75.48%,
    0% 72.26%,
    0% 69.19%,
    0% 66.25%,
    0% 63.4%,
    0% 60.63%,
    0% 57.92%,
    0% 55.26%,
    0% 52.62%,
    0% 50%,
    0% 47.38%,
    0% 44.74%,
    0% 42.08%,
    0% 39.37%,
    0% 36.6%,
    0% 33.75%,
    0% 30.81%,
    0% 27.74%,
    0% 24.52%,
    0% 21.13%,
    0% 17.53%,
    0% 13.67%,
    0% 9.51%,
    0% 4.98%,
    0% 0%,
    4.98% 0%,
    9.51% -0%,
    13.67% 0%,
    17.53% 0%,
    21.13% 0%,
    24.52% 0%,
    27.74% 0%,
    30.81% 0%,
    33.75% 0%,
    36.6% 0%,
    39.37% 0%,
    42.08% 0%,
    44.74% 0%,
    47.38% 0%,
    50% 0%,
    52.62% 0%,
    55.26% 0%,
    57.92% 0%,
    60.63% 0%,
    63.4% 0%,
    66.25% 0%,
    69.19% 0%,
    72.26% 0%,
    75.48% 0%,
    78.87% 0%,
    82.47% 0%,
    86.33% 0%,
    90.49% 0%,
    95.02% 0%,
    100% 0%,
    100% 4.98%,
    100% 9.51%,
    100% 13.67%,
    100% 17.53%,
    100% 21.13%,
    100% 24.52%,
    100% 27.74%,
    100% 30.81%,
    100% 33.75%,
    100% 36.6%,
    100% 39.37%,
    100% 42.08%,
    100% 44.74%,
    100% 47.38%
  );
  --petal: polygon(
    95% 50%,
    94.54% 52.33%,
    93.26% 54.55%,
    91.48% 56.57%,
    89.61% 58.42%,
    88.06% 60.2%,
    87.09% 62.05%,
    86.78% 64.12%,
    87% 66.47%,
    87.42% 69.07%,
    87.67% 71.75%,
    87.4% 74.29%,
    86.41% 76.45%,
    84.66% 78.07%,
    82.33% 79.11%,
    79.7% 79.7%,
    77.1% 80.1%,
    74.8% 80.62%,
    72.92% 81.55%,
    71.46% 83.05%,
    70.25% 85.07%,
    69.07% 87.42%,
    67.69% 89.74%,
    65.98% 91.64%,
    63.91% 92.8%,
    61.54% 93.08%,
    59.04% 92.55%,
    56.57% 91.48%,
    54.23% 90.28%,
    52.06% 89.35%,
    50% 89%,
    47.94% 89.35%,
    45.77% 90.28%,
    43.43% 91.48%,
    40.96% 92.55%,
    38.46% 93.08%,
    36.09% 92.8%,
    34.02% 91.64%,
    32.31% 89.74%,
    30.93% 87.42%,
    29.75% 85.07%,
    28.54% 83.05%,
    27.08% 81.55%,
    25.2% 80.62%,
    22.9% 80.1%,
    20.3% 79.7%,
    17.67% 79.11%,
    15.34% 78.07%,
    13.59% 76.45%,
    12.6% 74.29%,
    12.33% 71.75%,
    12.58% 69.07%,
    13% 66.47%,
    13.22% 64.12%,
    12.91% 62.05%,
    11.94% 60.2%,
    10.39% 58.42%,
    8.52% 56.57%,
    6.74% 54.55%,
    5.46% 52.33%,
    5% 50%,
    5.46% 47.67%,
    6.74% 45.45%,
    8.52% 43.43%,
    10.39% 41.58%,
    11.94% 39.8%,
    12.91% 37.95%,
    13.22% 35.88%,
    13% 33.53%,
    12.58% 30.93%,
    12.33% 28.25%,
    12.6% 25.71%,
    13.59% 23.55%,
    15.34% 21.93%,
    17.67% 20.89%,
    20.3% 20.3%,
    22.9% 19.9%,
    25.2% 19.38%,
    27.08% 18.45%,
    28.54% 16.95%,
    29.75% 14.93%,
    30.93% 12.58%,
    32.31% 10.26%,
    34.02% 8.36%,
    36.09% 7.2%,
    38.46% 6.92%,
    40.96% 7.45%,
    43.43% 8.52%,
    45.77% 9.72%,
    47.94% 10.65%,
    50% 11%,
    52.06% 10.65%,
    54.23% 9.72%,
    56.57% 8.52%,
    59.04% 7.45%,
    61.54% 6.92%,
    63.91% 7.2%,
    65.98% 8.36%,
    67.69% 10.26%,
    69.07% 12.58%,
    70.25% 14.93%,
    71.46% 16.95%,
    72.92% 18.45%,
    74.8% 19.38%,
    77.1% 19.9%,
    79.7% 20.3%,
    82.33% 20.89%,
    84.66% 21.93%,
    86.41% 23.55%,
    87.4% 25.71%,
    87.67% 28.25%,
    87.42% 30.93%,
    87% 33.53%,
    86.78% 35.88%,
    87.09% 37.95%,
    88.06% 39.8%,
    89.61% 41.58%,
    91.48% 43.43%,
    93.26% 45.45%,
    94.54% 47.67%
  );
}
`;var dc=document.createElement("style");dc.textContent=lc;document.head.append(dc);var uc=new Intl.DateTimeFormat("id-ID",{weekday:"long",day:"numeric",month:"long",year:"numeric"}),Nm=e=>e>=1073741824?(e/1073741824).toFixed(1)+" GB":e>=1048576?(e/1048576).toFixed(1)+" MB":Math.ceil(e/1024)+" KB",_m=e=>Math.floor(e/60)+":"+String(e%60).padStart(2,"0"),ds=e=>e.split("/").filter(Boolean).at(-1)||e,Bt=(e,a)=>"/"+e+"?"+new URLSearchParams(a),Q=({icon:e,text:a,onClick:t,cls:r="",children:o,disabled:l})=>i.default.createElement("button",{className:r,title:a,"aria-label":a,onClick:t,disabled:l},i.default.createElement(e,{size:21,strokeWidth:1.85}),o);function nc(){return i.default.createElement("div",{className:"brand"},i.default.createElement("svg",{width:"38",height:"38",viewBox:"0 0 64 64","aria-hidden":"true"},i.default.createElement("defs",null,i.default.createElement("linearGradient",{id:"gxBg",x1:"0",y1:"0",x2:"1",y2:"1"},i.default.createElement("stop",{offset:"0%",stopColor:"#281548"}),i.default.createElement("stop",{offset:"100%",stopColor:"#150a28"}))),i.default.createElement("rect",{width:"64",height:"64",rx:"16",fill:"url(#gxBg)"}),i.default.createElement("path",{d:"M12 18V12h6M46 12h6v6M52 46v6h-6M18 52h-6v-6",fill:"none",stroke:"#7b5dc0",strokeWidth:"2.2",strokeLinecap:"round",strokeLinejoin:"round"}),i.default.createElement("path",{d:"M42 22a15 15 0 1 0 4 12H32",fill:"none",stroke:"#c6afff",strokeWidth:"6.8",strokeLinecap:"round",strokeLinejoin:"round"}),i.default.createElement("path",{d:"M22.5 23.5a11.5 11.5 0 0 1 13-3",fill:"none",stroke:"#f3ecff",strokeWidth:"2.1",strokeLinecap:"round"}),i.default.createElement("rect",{x:"38.5",y:"13.5",width:"12",height:"12",rx:"3.2",fill:"#ffa4ca"}),i.default.createElement("circle",{cx:"42.8",cy:"17.8",r:"1.6",fill:"#fff2f8"})),"Gapix")}function is({a:e}){let[a,t]=(0,i.useState)(!1);return a?i.default.createElement(qr,null):i.default.createElement("img",{draggable:"false",loading:"lazy",decoding:"async",src:Bt("thumb",{id:e[0]}),onError:()=>t(!0),alt:e[1]})}function Vm(){let[e,a]=(0,i.useState)(null),[t,r]=(0,i.useState)(""),[o,l]=(0,i.useState)(""),[u,n]=(0,i.useState)("Galeri"),[s,f]=(0,i.useState)(""),[h,L]=(0,i.useState)(0),[g,v]=(0,i.useState)(174),[y,S]=(0,i.useState)(new Set),[O,c]=(0,i.useState)(-1),[d,p]=(0,i.useState)(!1),[x,k]=(0,i.useState)(!0),[D,F]=(0,i.useState)(""),[M,U]=(0,i.useState)(""),[B,ke]=(0,i.useState)(""),[Yr,fs]=(0,i.useState)(!1),[Tt,Jr]=(0,i.useState)(!0),[Xa,ic]=(0,i.useState)(1),[Et,zl]=(0,i.useState)(0),[eo,fc]=(0,i.useState)(800),Da=(0,i.useRef)(-1),cs=(0,i.useRef)(),ps=(0,i.useRef)(),Rt=(0,i.useRef)(),ms=(0,i.useRef)(0),ql=e?.rows||[],Ka=e?.edit,ao=m=>{clearTimeout(cs.current),F(m),cs.current=setTimeout(()=>F(""),4900)};async function to(m,C={},A,T={}){let X=await fetch(Bt(m,C),m==="list"?{}:{method:"POST",headers:{"X-Local":"1",...T},body:A}).catch(()=>{throw Error("Sesi terputus. Periksa alamat Wi-Fi dan buka kembali dari HP.")});if(X.status===401)throw a(null),c(-1),U(""),Error(m==="login"?"PIN keliru. Periksa kembali PIN di HP.":"");if(!X.ok)throw Error(await X.text());if(m==="list")return X.json()}async function ro(){let m=++ms.current;Jr(!0);try{let C=await to("list");m===ms.current&&(a(C),S(new Set),r(""))}catch(C){r(C.message),C.message&&ao(C.message)}finally{Jr(!1)}}(0,i.useEffect)(()=>{ro()},[]),(0,i.useEffect)(()=>{if(!e)return;let m=Rt.current,C=()=>{ic(m.clientWidth),fc(m.clientHeight)},A=new ResizeObserver(C);return A.observe(m),C(),()=>A.disconnect()},[!!e]);let Hl=(0,i.useMemo)(()=>{let m=new Map((e?.albums||[]).map(C=>[C,[]]));for(let C of ql)m.has(C[5])||m.set(C[5],[]),m.get(C[5]).push(C);return[...m].sort((C,A)=>A[1].length-C[1].length)},[e]),Pe=u==="Album"&&!s,j=(0,i.useMemo)(()=>{let m=A=>A.toLowerCase().includes(o.toLowerCase().trim());if(Pe)return Hl.filter(([A])=>m(A));let C=ql.filter(A=>(!s||A[5]===s)&&(u!=="Video"||A[2].startsWith("video/"))&&(u!=="Foto"||A[2].startsWith("image/"))&&(m(A[1])||m(A[5])));return h===1&&C.reverse(),h===2&&C.sort((A,T)=>T[3]-A[3]),h===3&&C.sort((A,T)=>A[1].localeCompare(T[1])),C},[e,s,o,u,h]),ua=m=>{p(!1),fs(!1),c(m<0?-1:m%Math.max(1,j.length))},oo=()=>{S(new Set),Da.current=-1,Rt.current?.scrollTo(0,0),zl(0)};function lo(m,C=""){n(m),f(C),l(""),oo()}let Nl=!!j.length&&y.size===j.length,hs=()=>{Da.current=-1,S(Nl?new Set:new Set(j.map(m=>m[0])))},cc=m=>{let C=new Set(y),A=m.every(T=>C.has(T));for(let T of m)A?C.delete(T):C.add(T);S(C)},gs=(m,C)=>{C.stopPropagation();let A=new Set(y);if(C.shiftKey&&Da.current>=0)for(let T=Math.min(m,Da.current);T<=Math.max(m,Da.current);T++)j[T]&&A.add(j[T][0]);else{let T=j[m][0];A.has(T)?A.delete(T):A.add(T)}Da.current=m,S(A)};function Ls(m){if(m.length>400)return ao("Gunakan maksimal 400 file per ZIP.");let C=document.createElement("a");C.href=m.length===1?Bt("file",{id:m[0],save:1}):Bt("zip",{keys:m.join(",")}),C.download="",C.click()}async function xs(m,C={},A=[]){if(B)return;U("");let T=0;try{if(A.length)for(let X of A)ke("Mengunggah "+(T+1)+" dari "+A.length+" \xB7 "+X.name),await to("upload",{name:X.name,dest:s},X),T++;else{if(y.size>400)throw Error("Pilih maksimal 400 file.");ke(["move","rename","delete"].includes(m)?"Buka Gapix di HP untuk menyetujui jika diminta\u2026":"Memproses\u2026"),await to(m,{keys:[...y].join(","),...C})}ao(m==="new"?"Album siap. Tambahkan media agar tersimpan di HP.":"Selesai")}catch(X){ao((T?T+" berhasil. ":"")+X.message)}finally{ke(""),await ro()}}function Is(m){!Ka||!m.length||confirm("Unggah "+m.length+" file ke "+(s||"Pictures/Gapix/")+"?")&&xs("upload",{},[...m])}(0,i.useEffect)(()=>{function m(C){if(!(!e||B)){if(!M&&O<0&&!Pe&&(C.ctrlKey||C.metaKey)&&C.key.toLowerCase()==="a"&&!["INPUT","SELECT","TEXTAREA"].includes(C.target.tagName)){C.preventDefault(),hs();return}C.key==="Escape"&&(M?U(""):O>=0?ua(-1):S(new Set)),O>=0&&C.target.tagName!=="VIDEO"&&(C.key==="ArrowLeft"&&ua((O+j.length-1)%j.length),C.key==="ArrowRight"&&ua(O+1))}}return window.addEventListener("keydown",m),()=>window.removeEventListener("keydown",m)});let uo=Pe?16:4,no=Math.max(1,Math.floor((Xa+uo)/(Pe?Xa<560?145:215:Math.min(g,Xa<560?107:g)))),na=(Xa-(no-1)*uo)/no,so=(0,i.useMemo)(()=>{if(Xa<=1)return{lines:[],total:0};let m=[],C=0,A="",T=[],X=null;for(let fo=0;fo<j.length;fo++){let Ot=j[fo],Vl=Pe||h>1?"":Ot[4]?new Date(Ot[4]).toDateString():"Tanpa tanggal";Vl!==A&&(A=Vl,T=[],X={top:C,label:Ot[4]?uc.format(Ot[4]):Vl,ids:[]},m.push(X),C+=52),(!T.length||T.length===no)&&(T=[],m.push({top:C,row:T}),C+=na+uo+(Pe?60:0)),T.push(fo),X&&X.ids.push(Ot[0])}return{lines:m,total:C}},[j,na,h,no,Xa]),Re=j[O],_l=Math.max(0,so.total+98-eo),[pc,io]=(0,i.useState)(!1),mc=()=>{let m=so.lines.find(A=>A.row&&A.top+na>Et),C=j[m?.row[0]??j.length-1];return C?.[4]?new Date(C[4]).toLocaleDateString("id-ID",{month:"long",year:"numeric"}):""};(0,i.useEffect)(()=>{let m=Rt.current;if(!m)return;let C=A=>{A.ctrlKey&&(A.preventDefault(),v(T=>Math.min(310,Math.max(122,T-Math.sign(A.deltaY)*16))))};return m.addEventListener("wheel",C,{passive:!1}),()=>m.removeEventListener("wheel",C)},[!!e]);let hc=[["Galeri",At],["Album",ja],["Foto",Hr],["Video",Or]];return i.default.createElement("div",{className:"app"+(x?" dark":""),onDragOver:m=>m.preventDefault(),onDrop:m=>{m.preventDefault(),Is(m.dataTransfer.files)}},e?i.default.createElement(i.default.Fragment,null,i.default.createElement("header",null,i.default.createElement(nc,null),i.default.createElement("label",{className:"search"},i.default.createElement(Xr,null),i.default.createElement("input",{type:"text",value:o,onChange:m=>{l(m.target.value),oo()},placeholder:Pe?"Cari album":"Telusuri foto, video, dan album"}),o&&i.default.createElement(Q,{icon:Ft,text:"Kosongkan",onClick:()=>{l(""),oo()}})),i.default.createElement("div",{className:"tools"},i.default.createElement(Q,{icon:jr,text:"Muat ulang",cls:Tt?"spin":"",onClick:()=>ro()}),i.default.createElement(Q,{icon:x?Qr:Vr,text:"Ubah tema",onClick:()=>k(!x)}),Ka&&i.default.createElement(Q,{icon:Zr,text:"Unggah",cls:"primary",onClick:()=>ps.current.click()},i.default.createElement("span",null,"Unggah")))),i.default.createElement("aside",null,i.default.createElement("nav",{role:"navigation","aria-label":"Menu utama"},hc.map(([m,C])=>i.default.createElement(Q,{key:m,icon:C,text:m,cls:u===m?"active":"",onClick:()=>lo(m)},m))),i.default.createElement("div",{className:"short"},i.default.createElement("div",{className:"cap"},"Album di HP"," ",Ka&&i.default.createElement(Q,{icon:br,text:"Buat album",onClick:()=>U("new")})),Hl.slice(0,10).map(([m,C])=>i.default.createElement("button",{title:m,key:m,onClick:()=>lo("Album",m),className:s===m?"selected":""},C[0]?i.default.createElement(is,{a:C[0]}):i.default.createElement(ja,null),i.default.createElement("span",null,ds(m)),i.default.createElement("small",null,C.length)))),i.default.createElement("div",{className:"status"},i.default.createElement("div",null,i.default.createElement(Dt,{size:18})," Wi-Fi lokal"),i.default.createElement("small",null,Ka?"Mode kelola":"Hanya lihat dan unduh"))),i.default.createElement("main",null,i.default.createElement("div",{className:"head"},i.default.createElement("div",{className:"heading"},s&&i.default.createElement(Q,{icon:kt,text:"Kembali",onClick:()=>lo("Album")}),i.default.createElement("div",null,i.default.createElement("h1",null,s?ds(s):o?"Hasil pencarian":u),i.default.createElement("small",null,j.length.toLocaleString("id-ID")," ",Pe?"album":"item",s?" \xB7 "+s:""))),i.default.createElement("div",{className:"controls"},Pe?Ka&&i.default.createElement(Q,{icon:zr,text:"Buat album",onClick:()=>U("new")},"Buat album"):i.default.createElement(i.default.Fragment,null,i.default.createElement("label",{className:"sorting"},i.default.createElement(Fr,{size:16}),i.default.createElement("select",{value:h,onChange:m=>{L(+m.target.value),oo()}},["Terbaru","Terlama","Terbesar","Nama"].map((m,C)=>i.default.createElement("option",{key:C,value:C},m)))),i.default.createElement("label",{className:"slider"},i.default.createElement(_r,{size:17}),i.default.createElement("input",{type:"range",min:"122",max:"310",value:g,onChange:m=>v(+m.target.value),"aria-label":"Ukuran foto"})),i.default.createElement(Q,{icon:Br,text:Nl?"Batalkan semua":"Pilih semua",disabled:!j.length,cls:Nl?"active":"",onClick:hs})))),i.default.createElement("input",{ref:ps,hidden:!0,type:"file",multiple:!0,accept:"image/*,video/*",onChange:m=>{Is(m.target.files),m.target.value=""}}),i.default.createElement("div",{className:"scroller",ref:Rt,onScroll:m=>zl(m.target.scrollTop)},j.length?i.default.createElement("div",{style:{height:so.total+98,position:"relative"}},so.lines.filter(m=>m.top>Et-na-520&&m.top<Et+eo+420).map(m=>m.label?i.default.createElement("h3",{key:m.top,style:{top:m.top}},m.label,i.default.createElement(Q,{icon:m.ids.every(C=>y.has(C))?la:Pt,text:"Pilih tanggal "+m.label,onClick:()=>cc(m.ids)})):i.default.createElement("div",{key:m.top,className:"line",style:{top:m.top,gap:uo}},m.row.map(C=>{let A=j[C];if(Pe)return i.default.createElement("button",{className:"album",key:A[0],style:{width:na},onClick:()=>lo("Album",A[0])},i.default.createElement("div",{style:{height:na}},A[1].length?i.default.createElement(is,{a:A[1][0]}):i.default.createElement(ja,null)),i.default.createElement("b",null,ds(A[0])),i.default.createElement("small",null,A[1].length," item"));let T=y.has(A[0]);return i.default.createElement("div",{className:"tile"+(T?" on":""),key:A[0],style:{width:na,height:na}},i.default.createElement("button",{className:"open",title:A[1],"aria-pressed":T,onDoubleClick:()=>ua(C),onClick:X=>y.size||X.ctrlKey||X.shiftKey||X.metaKey?gs(C,X):ua(C)},i.default.createElement(is,{a:A}),A[2].startsWith("video/")&&i.default.createElement("em",null,i.default.createElement(Gr,{size:12,fill:"white"}),_m(A[6]))),i.default.createElement(Q,{icon:T?la:Pt,cls:"check"+(y.size?" visible":""),text:"Pilih "+A[1],onClick:X=>gs(C,X)}))})))):i.default.createElement("div",{className:"empty"},i.default.createElement(At,{size:50}),i.default.createElement("h2",null,o?"Tidak ada hasil":"Belum ada media"),i.default.createElement("p",null,o?"Coba nama file atau album lain.":"Periksa izin foto dan video di HP, lalu muat ulang."))),_l>0&&j.length>0&&i.default.createElement("div",{className:"rail",style:{height:eo-26}},i.default.createElement("input",{"aria-label":"Gulir linimasa",type:"range",min:0,max:Math.ceil(_l),value:Math.round(Et),onPointerDown:()=>io(!0),onLostPointerCapture:()=>io(!1),onPointerCancel:()=>io(!1),onPointerUp:()=>io(!1),onChange:m=>{let C=+m.target.value;Rt.current.scrollTop=C,zl(C)}}),pc&&!Pe&&i.default.createElement("b",{style:{top:Math.min(1,Et/_l)*(eo-76)}},mc())),!!y.size&&i.default.createElement("div",{className:"bar",role:"toolbar","aria-label":"Aksi seleksi"},i.default.createElement(Q,{icon:Ft,text:"Batal",onClick:()=>{Da.current=-1,S(new Set)}}),i.default.createElement("b",null,y.size," dipilih"),i.default.createElement(Q,{icon:Mt,text:"Unduh",onClick:()=>Ls([...y])}),Ka&&i.default.createElement(i.default.Fragment,null,y.size===1&&i.default.createElement(Q,{icon:Wr,text:"Ubah nama",onClick:()=>U("rename")}),i.default.createElement(Q,{icon:Rr,text:"Salin",onClick:()=>U("copy")}),i.default.createElement(Q,{icon:Ur,text:"Pindah",onClick:()=>U("move")}),i.default.createElement(Q,{icon:$r,text:"Hapus",onClick:()=>U("delete")})))),M&&i.default.createElement("div",{className:"veil"},i.default.createElement("form",{className:"dialog",role:"dialog","aria-modal":"true",onSubmit:m=>{m.preventDefault(),xs(M,Object.fromEntries(new FormData(m.target)))}},i.default.createElement("h2",null,{rename:"Ubah nama",new:"Buat album",move:"Pindahkan ke album",copy:"Salin ke album",delete:e.trash?"Pindahkan ke sampah?":"Hapus permanen?"}[M]),M==="delete"?i.default.createElement("p",null,y.size," file di HP akan"," ",e.trash?"dipindahkan ke sampah.":"dihapus permanen. Tindakan ini tidak bisa dibatalkan."):M==="new"||M==="rename"?i.default.createElement(i.default.Fragment,null,i.default.createElement("input",{name:"name",autoFocus:!0,required:!0,placeholder:"Nama album",defaultValue:M==="rename"?ql.find(m=>y.has(m[0]))?.[1]:""}),M==="new"&&i.default.createElement("p",null,"Album tersimpan di Pictures setelah Anda menambahkan media.")):i.default.createElement("select",{name:"dest"},[...new Set(["Pictures/Gapix/",...Hl.map(m=>m[0])])].map(m=>i.default.createElement("option",{key:m},m))),i.default.createElement("div",null,i.default.createElement("button",{type:"button",className:"text-btn",onClick:()=>U("")},"Batal"),i.default.createElement("button",{className:"primary"},M==="delete"?"Lanjutkan":"Simpan")))),Re&&!Pe&&i.default.createElement("div",{className:"viewer"},i.default.createElement("div",{className:"vtop"},i.default.createElement(Q,{icon:kt,text:"Tutup",onClick:()=>ua(-1)}),i.default.createElement("span",null,Re[1]),i.default.createElement(Q,{icon:Nr,text:"Info",onClick:()=>fs(!Yr)}),i.default.createElement(Q,{icon:Mt,text:"Unduh",onClick:()=>Ls([Re[0]])})),i.default.createElement("div",{className:"stage",key:Re[0]},Re[2].startsWith("video/")?i.default.createElement("video",{src:Bt("file",{id:Re[0]}),controls:!0,autoPlay:!0}):i.default.createElement("img",{src:Bt("file",{id:Re[0]}),alt:Re[1],className:d?"zoom":"",onClick:()=>p(!d)})),i.default.createElement(Q,{icon:Tr,text:"Sebelumnya",cls:"prev",onClick:()=>ua((O+j.length-1)%j.length)}),i.default.createElement(Q,{icon:Er,text:"Berikutnya",cls:"next",onClick:()=>ua(O+1)}),Yr&&i.default.createElement("p",null,uc.format(Re[4])," \xB7 ",Nm(Re[3])," \xB7 ",Re[5])),B&&i.default.createElement("div",{className:"veil"},i.default.createElement("div",{className:"dialog",role:"status","aria-live":"polite"},B))):i.default.createElement("div",{className:"login"},i.default.createElement("form",{onSubmit:async m=>{m.preventDefault();let C=m.target.pin.value;if(!Tt){Jr(!0),r("");try{await to("login",{},null,{Pin:C}),await ro()}catch(A){r(A.message),Jr(!1),m.target.pin.select()}}}},i.default.createElement(nc,null),i.default.createElement("div",{className:"art"},i.default.createElement(Kr,{size:60,strokeWidth:1.4}),i.default.createElement(Dt,{size:32})),i.default.createElement("h1",null,"Hubungkan ke HP"),i.default.createElement("p",null,"Masukkan PIN 4 digit dari menu Bagikan di HP Anda."),i.default.createElement("input",{autoFocus:!0,required:!0,name:"pin",placeholder:"0000",onInput:m=>{m.target.value=m.target.value.replace(/[^0-9]/g,""),m.target.value.length===4&&!Tt&&m.target.form.requestSubmit()},autoComplete:"off",inputMode:"numeric",pattern:"[0-9]{4}",maxLength:4,"aria-label":"PIN"}),i.default.createElement("button",{className:"primary",disabled:Tt},Tt?"Menghubungkan\u2026":"Buka galeri"),i.default.createElement("p",{className:"error"},t),i.default.createElement("small",null,"Gunakan Wi-Fi pribadi. HTTP tidak terenkripsi."))),D&&i.default.createElement("div",{className:"notice",role:"status","aria-live":"polite"},D))}(0,sc.createRoot)(document.querySelector("#root")).render(i.default.createElement(Vm,null));})();
