(()=>{var Uc=Object.create;var qs=Object.defineProperty;var Nc=Object.getOwnPropertyDescriptor;var _c=Object.getOwnPropertyNames;var Vc=Object.getPrototypeOf,Wc=Object.prototype.hasOwnProperty;var ba=(e,a)=>()=>(a||e((a={exports:{}}).exports,a),a.exports);var Gc=(e,a,t,r)=>{if(a&&typeof a=="object"||typeof a=="function")for(let o of _c(a))!Wc.call(e,o)&&o!==t&&qs(e,o,{get:()=>a[o],enumerable:!(r=Nc(a,o))||r.enumerable});return e};var So=(e,a,t)=>(t=e!=null?Uc(Vc(e)):{},Gc(a||!e||!e.__esModule?qs(t,"default",{value:e,enumerable:!0}):t,e));var Qs=ba(O=>{"use strict";/**
 * @license React
 * react.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */var Jt=Symbol.for("react.element"),jc=Symbol.for("react.portal"),Kc=Symbol.for("react.fragment"),Yc=Symbol.for("react.strict_mode"),Zc=Symbol.for("react.profiler"),Qc=Symbol.for("react.provider"),$c=Symbol.for("react.context"),Jc=Symbol.for("react.forward_ref"),ep=Symbol.for("react.suspense"),ap=Symbol.for("react.memo"),tp=Symbol.for("react.lazy"),Us=Symbol.iterator;function rp(e){return e===null||typeof e!="object"?null:(e=Us&&e[Us]||e["@@iterator"],typeof e=="function"?e:null)}var Vs={isMounted:function(){return!1},enqueueForceUpdate:function(){},enqueueReplaceState:function(){},enqueueSetState:function(){}},Ws=Object.assign,Gs={};function rt(e,a,t){this.props=e,this.context=a,this.refs=Gs,this.updater=t||Vs}rt.prototype.isReactComponent={};rt.prototype.setState=function(e,a){if(typeof e!="object"&&typeof e!="function"&&e!=null)throw Error("setState(...): takes an object of state variables to update or a function which returns an object of state variables.");this.updater.enqueueSetState(this,e,a,"setState")};rt.prototype.forceUpdate=function(e){this.updater.enqueueForceUpdate(this,e,"forceUpdate")};function Xs(){}Xs.prototype=rt.prototype;function tu(e,a,t){this.props=e,this.context=a,this.refs=Gs,this.updater=t||Vs}var ru=tu.prototype=new Xs;ru.constructor=tu;Ws(ru,rt.prototype);ru.isPureReactComponent=!0;var Ns=Array.isArray,js=Object.prototype.hasOwnProperty,ou={current:null},Ks={key:!0,ref:!0,__self:!0,__source:!0};function Ys(e,a,t){var r,o={},l=null,u=null;if(a!=null)for(r in a.ref!==void 0&&(u=a.ref),a.key!==void 0&&(l=""+a.key),a)js.call(a,r)&&!Ks.hasOwnProperty(r)&&(o[r]=a[r]);var n=arguments.length-2;if(n===1)o.children=t;else if(1<n){for(var s=Array(n),f=0;f<n;f++)s[f]=arguments[f+2];o.children=s}if(e&&e.defaultProps)for(r in n=e.defaultProps,n)o[r]===void 0&&(o[r]=n[r]);return{$$typeof:Jt,type:e,key:l,ref:u,props:o,_owner:ou.current}}function op(e,a){return{$$typeof:Jt,type:e.type,key:a,ref:e.ref,props:e.props,_owner:e._owner}}function lu(e){return typeof e=="object"&&e!==null&&e.$$typeof===Jt}function lp(e){var a={"=":"=0",":":"=2"};return"$"+e.replace(/[=:]/g,function(t){return a[t]})}var _s=/\/+/g;function au(e,a){return typeof e=="object"&&e!==null&&e.key!=null?lp(""+e.key):a.toString(36)}function ko(e,a,t,r,o){var l=typeof e;(l==="undefined"||l==="boolean")&&(e=null);var u=!1;if(e===null)u=!0;else switch(l){case"string":case"number":u=!0;break;case"object":switch(e.$$typeof){case Jt:case jc:u=!0}}if(u)return u=e,o=o(u),e=r===""?"."+au(u,0):r,Ns(o)?(t="",e!=null&&(t=e.replace(_s,"$&/")+"/"),ko(o,a,t,"",function(f){return f})):o!=null&&(lu(o)&&(o=op(o,t+(!o.key||u&&u.key===o.key?"":(""+o.key).replace(_s,"$&/")+"/")+e)),a.push(o)),1;if(u=0,r=r===""?".":r+":",Ns(e))for(var n=0;n<e.length;n++){l=e[n];var s=r+au(l,n);u+=ko(l,a,t,s,o)}else if(s=rp(e),typeof s=="function")for(e=s.call(e),n=0;!(l=e.next()).done;)l=l.value,s=r+au(l,n++),u+=ko(l,a,t,s,o);else if(l==="object")throw a=String(e),Error("Objects are not valid as a React child (found: "+(a==="[object Object]"?"object with keys {"+Object.keys(e).join(", ")+"}":a)+"). If you meant to render a collection of children, use an array instead.");return u}function wo(e,a,t){if(e==null)return e;var r=[],o=0;return ko(e,r,"","",function(l){return a.call(t,l,o++)}),r}function up(e){if(e._status===-1){var a=e._result;a=a(),a.then(function(t){(e._status===0||e._status===-1)&&(e._status=1,e._result=t)},function(t){(e._status===0||e._status===-1)&&(e._status=2,e._result=t)}),e._status===-1&&(e._status=0,e._result=a)}if(e._status===1)return e._result.default;throw e._result}var ce={current:null},Po={transition:null},np={ReactCurrentDispatcher:ce,ReactCurrentBatchConfig:Po,ReactCurrentOwner:ou};function Zs(){throw Error("act(...) is not supported in production builds of React.")}O.Children={map:wo,forEach:function(e,a,t){wo(e,function(){a.apply(this,arguments)},t)},count:function(e){var a=0;return wo(e,function(){a++}),a},toArray:function(e){return wo(e,function(a){return a})||[]},only:function(e){if(!lu(e))throw Error("React.Children.only expected to receive a single React element child.");return e}};O.Component=rt;O.Fragment=Kc;O.Profiler=Zc;O.PureComponent=tu;O.StrictMode=Yc;O.Suspense=ep;O.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED=np;O.act=Zs;O.cloneElement=function(e,a,t){if(e==null)throw Error("React.cloneElement(...): The argument must be a React element, but you passed "+e+".");var r=Ws({},e.props),o=e.key,l=e.ref,u=e._owner;if(a!=null){if(a.ref!==void 0&&(l=a.ref,u=ou.current),a.key!==void 0&&(o=""+a.key),e.type&&e.type.defaultProps)var n=e.type.defaultProps;for(s in a)js.call(a,s)&&!Ks.hasOwnProperty(s)&&(r[s]=a[s]===void 0&&n!==void 0?n[s]:a[s])}var s=arguments.length-2;if(s===1)r.children=t;else if(1<s){n=Array(s);for(var f=0;f<s;f++)n[f]=arguments[f+2];r.children=n}return{$$typeof:Jt,type:e.type,key:o,ref:l,props:r,_owner:u}};O.createContext=function(e){return e={$$typeof:$c,_currentValue:e,_currentValue2:e,_threadCount:0,Provider:null,Consumer:null,_defaultValue:null,_globalName:null},e.Provider={$$typeof:Qc,_context:e},e.Consumer=e};O.createElement=Ys;O.createFactory=function(e){var a=Ys.bind(null,e);return a.type=e,a};O.createRef=function(){return{current:null}};O.forwardRef=function(e){return{$$typeof:Jc,render:e}};O.isValidElement=lu;O.lazy=function(e){return{$$typeof:tp,_payload:{_status:-1,_result:e},_init:up}};O.memo=function(e,a){return{$$typeof:ap,type:e,compare:a===void 0?null:a}};O.startTransition=function(e){var a=Po.transition;Po.transition={};try{e()}finally{Po.transition=a}};O.unstable_act=Zs;O.useCallback=function(e,a){return ce.current.useCallback(e,a)};O.useContext=function(e){return ce.current.useContext(e)};O.useDebugValue=function(){};O.useDeferredValue=function(e){return ce.current.useDeferredValue(e)};O.useEffect=function(e,a){return ce.current.useEffect(e,a)};O.useId=function(){return ce.current.useId()};O.useImperativeHandle=function(e,a,t){return ce.current.useImperativeHandle(e,a,t)};O.useInsertionEffect=function(e,a){return ce.current.useInsertionEffect(e,a)};O.useLayoutEffect=function(e,a){return ce.current.useLayoutEffect(e,a)};O.useMemo=function(e,a){return ce.current.useMemo(e,a)};O.useReducer=function(e,a,t){return ce.current.useReducer(e,a,t)};O.useRef=function(e){return ce.current.useRef(e)};O.useState=function(e){return ce.current.useState(e)};O.useSyncExternalStore=function(e,a,t){return ce.current.useSyncExternalStore(e,a,t)};O.useTransition=function(){return ce.current.useTransition()};O.version="18.3.1"});var er=ba((xh,$s)=>{"use strict";$s.exports=Qs()});var sd=ba(H=>{"use strict";/**
 * @license React
 * scheduler.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */function du(e,a){var t=e.length;e.push(a);e:for(;0<t;){var r=t-1>>>1,o=e[r];if(0<Ao(o,a))e[r]=a,e[t]=o,t=r;else break e}}function ze(e){return e.length===0?null:e[0]}function Do(e){if(e.length===0)return null;var a=e[0],t=e.pop();if(t!==a){e[0]=t;e:for(var r=0,o=e.length,l=o>>>1;r<l;){var u=2*(r+1)-1,n=e[u],s=u+1,f=e[s];if(0>Ao(n,t))s<o&&0>Ao(f,n)?(e[r]=f,e[s]=t,r=s):(e[r]=n,e[u]=t,r=u);else if(s<o&&0>Ao(f,t))e[r]=f,e[s]=t,r=s;else break e}}return a}function Ao(e,a){var t=e.sortIndex-a.sortIndex;return t!==0?t:e.id-a.id}typeof performance=="object"&&typeof performance.now=="function"?(Js=performance,H.unstable_now=function(){return Js.now()}):(uu=Date,ed=uu.now(),H.unstable_now=function(){return uu.now()-ed});var Js,uu,ed,Ge=[],fa=[],sp=1,Me=null,ne=3,Fo=!1,qa=!1,tr=!1,rd=typeof setTimeout=="function"?setTimeout:null,od=typeof clearTimeout=="function"?clearTimeout:null,ad=typeof setImmediate<"u"?setImmediate:null;typeof navigator<"u"&&navigator.scheduling!==void 0&&navigator.scheduling.isInputPending!==void 0&&navigator.scheduling.isInputPending.bind(navigator.scheduling);function iu(e){for(var a=ze(fa);a!==null;){if(a.callback===null)Do(fa);else if(a.startTime<=e)Do(fa),a.sortIndex=a.expirationTime,du(Ge,a);else break;a=ze(fa)}}function fu(e){if(tr=!1,iu(e),!qa)if(ze(Ge)!==null)qa=!0,pu(cu);else{var a=ze(fa);a!==null&&mu(fu,a.startTime-e)}}function cu(e,a){qa=!1,tr&&(tr=!1,od(rr),rr=-1),Fo=!0;var t=ne;try{for(iu(a),Me=ze(Ge);Me!==null&&(!(Me.expirationTime>a)||e&&!nd());){var r=Me.callback;if(typeof r=="function"){Me.callback=null,ne=Me.priorityLevel;var o=r(Me.expirationTime<=a);a=H.unstable_now(),typeof o=="function"?Me.callback=o:Me===ze(Ge)&&Do(Ge),iu(a)}else Do(Ge);Me=ze(Ge)}if(Me!==null)var l=!0;else{var u=ze(fa);u!==null&&mu(fu,u.startTime-a),l=!1}return l}finally{Me=null,ne=t,Fo=!1}}var Bo=!1,Mo=null,rr=-1,ld=5,ud=-1;function nd(){return!(H.unstable_now()-ud<ld)}function nu(){if(Mo!==null){var e=H.unstable_now();ud=e;var a=!0;try{a=Mo(!0,e)}finally{a?ar():(Bo=!1,Mo=null)}}else Bo=!1}var ar;typeof ad=="function"?ar=function(){ad(nu)}:typeof MessageChannel<"u"?(su=new MessageChannel,td=su.port2,su.port1.onmessage=nu,ar=function(){td.postMessage(null)}):ar=function(){rd(nu,0)};var su,td;function pu(e){Mo=e,Bo||(Bo=!0,ar())}function mu(e,a){rr=rd(function(){e(H.unstable_now())},a)}H.unstable_IdlePriority=5;H.unstable_ImmediatePriority=1;H.unstable_LowPriority=4;H.unstable_NormalPriority=3;H.unstable_Profiling=null;H.unstable_UserBlockingPriority=2;H.unstable_cancelCallback=function(e){e.callback=null};H.unstable_continueExecution=function(){qa||Fo||(qa=!0,pu(cu))};H.unstable_forceFrameRate=function(e){0>e||125<e?console.error("forceFrameRate takes a positive int between 0 and 125, forcing frame rates higher than 125 fps is not supported"):ld=0<e?Math.floor(1e3/e):5};H.unstable_getCurrentPriorityLevel=function(){return ne};H.unstable_getFirstCallbackNode=function(){return ze(Ge)};H.unstable_next=function(e){switch(ne){case 1:case 2:case 3:var a=3;break;default:a=ne}var t=ne;ne=a;try{return e()}finally{ne=t}};H.unstable_pauseExecution=function(){};H.unstable_requestPaint=function(){};H.unstable_runWithPriority=function(e,a){switch(e){case 1:case 2:case 3:case 4:case 5:break;default:e=3}var t=ne;ne=e;try{return a()}finally{ne=t}};H.unstable_scheduleCallback=function(e,a,t){var r=H.unstable_now();switch(typeof t=="object"&&t!==null?(t=t.delay,t=typeof t=="number"&&0<t?r+t:r):t=r,e){case 1:var o=-1;break;case 2:o=250;break;case 5:o=1073741823;break;case 4:o=1e4;break;default:o=5e3}return o=t+o,e={id:sp++,callback:a,priorityLevel:e,startTime:t,expirationTime:o,sortIndex:-1},t>r?(e.sortIndex=t,du(fa,e),ze(Ge)===null&&e===ze(fa)&&(tr?(od(rr),rr=-1):tr=!0,mu(fu,t-r))):(e.sortIndex=o,du(Ge,e),qa||Fo||(qa=!0,pu(cu))),e};H.unstable_shouldYield=nd;H.unstable_wrapCallback=function(e){var a=ne;return function(){var t=ne;ne=a;try{return e.apply(this,arguments)}finally{ne=t}}}});var id=ba((yh,dd)=>{"use strict";dd.exports=sd()});var hc=ba(Ae=>{"use strict";/**
 * @license React
 * react-dom.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */var dp=er(),ke=id();function y(e){for(var a="https://reactjs.org/docs/error-decoder.html?invariant="+e,t=1;t<arguments.length;t++)a+="&args[]="+encodeURIComponent(arguments[t]);return"Minified React error #"+e+"; visit "+a+" for the full message or use the non-minified dev environment for full errors and additional helpful warnings."}var xi=new Set,kr={};function Qa(e,a){wt(e,a),wt(e+"Capture",a)}function wt(e,a){for(kr[e]=a,e=0;e<a.length;e++)xi.add(a[e])}var ra=!(typeof window>"u"||typeof window.document>"u"||typeof window.document.createElement>"u"),bu=Object.prototype.hasOwnProperty,ip=/^[:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD][:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD\-.0-9\u00B7\u0300-\u036F\u203F-\u2040]*$/,fd={},cd={};function fp(e){return bu.call(cd,e)?!0:bu.call(fd,e)?!1:ip.test(e)?cd[e]=!0:(fd[e]=!0,!1)}function cp(e,a,t,r){if(t!==null&&t.type===0)return!1;switch(typeof a){case"function":case"symbol":return!0;case"boolean":return r?!1:t!==null?!t.acceptsBooleans:(e=e.toLowerCase().slice(0,5),e!=="data-"&&e!=="aria-");default:return!1}}function pp(e,a,t,r){if(a===null||typeof a>"u"||cp(e,a,t,r))return!0;if(r)return!1;if(t!==null)switch(t.type){case 3:return!a;case 4:return a===!1;case 5:return isNaN(a);case 6:return isNaN(a)||1>a}return!1}function he(e,a,t,r,o,l,u){this.acceptsBooleans=a===2||a===3||a===4,this.attributeName=r,this.attributeNamespace=o,this.mustUseProperty=t,this.propertyName=e,this.type=a,this.sanitizeURL=l,this.removeEmptyString=u}var le={};"children dangerouslySetInnerHTML defaultValue defaultChecked innerHTML suppressContentEditableWarning suppressHydrationWarning style".split(" ").forEach(function(e){le[e]=new he(e,0,!1,e,null,!1,!1)});[["acceptCharset","accept-charset"],["className","class"],["htmlFor","for"],["httpEquiv","http-equiv"]].forEach(function(e){var a=e[0];le[a]=new he(a,1,!1,e[1],null,!1,!1)});["contentEditable","draggable","spellCheck","value"].forEach(function(e){le[e]=new he(e,2,!1,e.toLowerCase(),null,!1,!1)});["autoReverse","externalResourcesRequired","focusable","preserveAlpha"].forEach(function(e){le[e]=new he(e,2,!1,e,null,!1,!1)});"allowFullScreen async autoFocus autoPlay controls default defer disabled disablePictureInPicture disableRemotePlayback formNoValidate hidden loop noModule noValidate open playsInline readOnly required reversed scoped seamless itemScope".split(" ").forEach(function(e){le[e]=new he(e,3,!1,e.toLowerCase(),null,!1,!1)});["checked","multiple","muted","selected"].forEach(function(e){le[e]=new he(e,3,!0,e,null,!1,!1)});["capture","download"].forEach(function(e){le[e]=new he(e,4,!1,e,null,!1,!1)});["cols","rows","size","span"].forEach(function(e){le[e]=new he(e,6,!1,e,null,!1,!1)});["rowSpan","start"].forEach(function(e){le[e]=new he(e,5,!1,e.toLowerCase(),null,!1,!1)});var Fn=/[\-:]([a-z])/g;function Bn(e){return e[1].toUpperCase()}"accent-height alignment-baseline arabic-form baseline-shift cap-height clip-path clip-rule color-interpolation color-interpolation-filters color-profile color-rendering dominant-baseline enable-background fill-opacity fill-rule flood-color flood-opacity font-family font-size font-size-adjust font-stretch font-style font-variant font-weight glyph-name glyph-orientation-horizontal glyph-orientation-vertical horiz-adv-x horiz-origin-x image-rendering letter-spacing lighting-color marker-end marker-mid marker-start overline-position overline-thickness paint-order panose-1 pointer-events rendering-intent shape-rendering stop-color stop-opacity strikethrough-position strikethrough-thickness stroke-dasharray stroke-dashoffset stroke-linecap stroke-linejoin stroke-miterlimit stroke-opacity stroke-width text-anchor text-decoration text-rendering underline-position underline-thickness unicode-bidi unicode-range units-per-em v-alphabetic v-hanging v-ideographic v-mathematical vector-effect vert-adv-y vert-origin-x vert-origin-y word-spacing writing-mode xmlns:xlink x-height".split(" ").forEach(function(e){var a=e.replace(Fn,Bn);le[a]=new he(a,1,!1,e,null,!1,!1)});"xlink:actuate xlink:arcrole xlink:role xlink:show xlink:title xlink:type".split(" ").forEach(function(e){var a=e.replace(Fn,Bn);le[a]=new he(a,1,!1,e,"http://www.w3.org/1999/xlink",!1,!1)});["xml:base","xml:lang","xml:space"].forEach(function(e){var a=e.replace(Fn,Bn);le[a]=new he(a,1,!1,e,"http://www.w3.org/XML/1998/namespace",!1,!1)});["tabIndex","crossOrigin"].forEach(function(e){le[e]=new he(e,1,!1,e.toLowerCase(),null,!1,!1)});le.xlinkHref=new he("xlinkHref",1,!1,"xlink:href","http://www.w3.org/1999/xlink",!0,!1);["src","href","action","formAction"].forEach(function(e){le[e]=new he(e,1,!1,e.toLowerCase(),null,!0,!0)});function Tn(e,a,t,r){var o=le.hasOwnProperty(a)?le[a]:null;(o!==null?o.type!==0:r||!(2<a.length)||a[0]!=="o"&&a[0]!=="O"||a[1]!=="n"&&a[1]!=="N")&&(pp(a,t,o,r)&&(t=null),r||o===null?fp(a)&&(t===null?e.removeAttribute(a):e.setAttribute(a,""+t)):o.mustUseProperty?e[o.propertyName]=t===null?o.type===3?!1:"":t:(a=o.attributeName,r=o.attributeNamespace,t===null?e.removeAttribute(a):(o=o.type,t=o===3||o===4&&t===!0?"":""+t,r?e.setAttributeNS(r,a,t):e.setAttribute(a,t))))}var na=dp.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED,To=Symbol.for("react.element"),ut=Symbol.for("react.portal"),nt=Symbol.for("react.fragment"),On=Symbol.for("react.strict_mode"),qu=Symbol.for("react.profiler"),Li=Symbol.for("react.provider"),yi=Symbol.for("react.context"),En=Symbol.for("react.forward_ref"),Hu=Symbol.for("react.suspense"),Uu=Symbol.for("react.suspense_list"),Rn=Symbol.for("react.memo"),pa=Symbol.for("react.lazy");Symbol.for("react.scope");Symbol.for("react.debug_trace_mode");var Ii=Symbol.for("react.offscreen");Symbol.for("react.legacy_hidden");Symbol.for("react.cache");Symbol.for("react.tracing_marker");var pd=Symbol.iterator;function or(e){return e===null||typeof e!="object"?null:(e=pd&&e[pd]||e["@@iterator"],typeof e=="function"?e:null)}var j=Object.assign,hu;function cr(e){if(hu===void 0)try{throw Error()}catch(t){var a=t.stack.trim().match(/\n( *(at )?)/);hu=a&&a[1]||""}return`
`+hu+e}var gu=!1;function xu(e,a){if(!e||gu)return"";gu=!0;var t=Error.prepareStackTrace;Error.prepareStackTrace=void 0;try{if(a)if(a=function(){throw Error()},Object.defineProperty(a.prototype,"props",{set:function(){throw Error()}}),typeof Reflect=="object"&&Reflect.construct){try{Reflect.construct(a,[])}catch(f){var r=f}Reflect.construct(e,[],a)}else{try{a.call()}catch(f){r=f}e.call(a.prototype)}else{try{throw Error()}catch(f){r=f}e()}}catch(f){if(f&&r&&typeof f.stack=="string"){for(var o=f.stack.split(`
`),l=r.stack.split(`
`),u=o.length-1,n=l.length-1;1<=u&&0<=n&&o[u]!==l[n];)n--;for(;1<=u&&0<=n;u--,n--)if(o[u]!==l[n]){if(u!==1||n!==1)do if(u--,n--,0>n||o[u]!==l[n]){var s=`
`+o[u].replace(" at new "," at ");return e.displayName&&s.includes("<anonymous>")&&(s=s.replace("<anonymous>",e.displayName)),s}while(1<=u&&0<=n);break}}}finally{gu=!1,Error.prepareStackTrace=t}return(e=e?e.displayName||e.name:"")?cr(e):""}function mp(e){switch(e.tag){case 5:return cr(e.type);case 16:return cr("Lazy");case 13:return cr("Suspense");case 19:return cr("SuspenseList");case 0:case 2:case 15:return e=xu(e.type,!1),e;case 11:return e=xu(e.type.render,!1),e;case 1:return e=xu(e.type,!0),e;default:return""}}function Nu(e){if(e==null)return null;if(typeof e=="function")return e.displayName||e.name||null;if(typeof e=="string")return e;switch(e){case nt:return"Fragment";case ut:return"Portal";case qu:return"Profiler";case On:return"StrictMode";case Hu:return"Suspense";case Uu:return"SuspenseList"}if(typeof e=="object")switch(e.$$typeof){case yi:return(e.displayName||"Context")+".Consumer";case Li:return(e._context.displayName||"Context")+".Provider";case En:var a=e.render;return e=e.displayName,e||(e=a.displayName||a.name||"",e=e!==""?"ForwardRef("+e+")":"ForwardRef"),e;case Rn:return a=e.displayName||null,a!==null?a:Nu(e.type)||"Memo";case pa:a=e._payload,e=e._init;try{return Nu(e(a))}catch{}}return null}function hp(e){var a=e.type;switch(e.tag){case 24:return"Cache";case 9:return(a.displayName||"Context")+".Consumer";case 10:return(a._context.displayName||"Context")+".Provider";case 18:return"DehydratedFragment";case 11:return e=a.render,e=e.displayName||e.name||"",a.displayName||(e!==""?"ForwardRef("+e+")":"ForwardRef");case 7:return"Fragment";case 5:return a;case 4:return"Portal";case 3:return"Root";case 6:return"Text";case 16:return Nu(a);case 8:return a===On?"StrictMode":"Mode";case 22:return"Offscreen";case 12:return"Profiler";case 21:return"Scope";case 13:return"Suspense";case 19:return"SuspenseList";case 25:return"TracingMarker";case 1:case 0:case 17:case 2:case 14:case 15:if(typeof a=="function")return a.displayName||a.name||null;if(typeof a=="string")return a}return null}function Aa(e){switch(typeof e){case"boolean":case"number":case"string":case"undefined":return e;case"object":return e;default:return""}}function vi(e){var a=e.type;return(e=e.nodeName)&&e.toLowerCase()==="input"&&(a==="checkbox"||a==="radio")}function gp(e){var a=vi(e)?"checked":"value",t=Object.getOwnPropertyDescriptor(e.constructor.prototype,a),r=""+e[a];if(!e.hasOwnProperty(a)&&typeof t<"u"&&typeof t.get=="function"&&typeof t.set=="function"){var o=t.get,l=t.set;return Object.defineProperty(e,a,{configurable:!0,get:function(){return o.call(this)},set:function(u){r=""+u,l.call(this,u)}}),Object.defineProperty(e,a,{enumerable:t.enumerable}),{getValue:function(){return r},setValue:function(u){r=""+u},stopTracking:function(){e._valueTracker=null,delete e[a]}}}}function Oo(e){e._valueTracker||(e._valueTracker=gp(e))}function Ci(e){if(!e)return!1;var a=e._valueTracker;if(!a)return!0;var t=a.getValue(),r="";return e&&(r=vi(e)?e.checked?"true":"false":e.value),e=r,e!==t?(a.setValue(e),!0):!1}function nl(e){if(e=e||(typeof document<"u"?document:void 0),typeof e>"u")return null;try{return e.activeElement||e.body}catch{return e.body}}function _u(e,a){var t=a.checked;return j({},a,{defaultChecked:void 0,defaultValue:void 0,value:void 0,checked:t??e._wrapperState.initialChecked})}function md(e,a){var t=a.defaultValue==null?"":a.defaultValue,r=a.checked!=null?a.checked:a.defaultChecked;t=Aa(a.value!=null?a.value:t),e._wrapperState={initialChecked:r,initialValue:t,controlled:a.type==="checkbox"||a.type==="radio"?a.checked!=null:a.value!=null}}function Si(e,a){a=a.checked,a!=null&&Tn(e,"checked",a,!1)}function Vu(e,a){Si(e,a);var t=Aa(a.value),r=a.type;if(t!=null)r==="number"?(t===0&&e.value===""||e.value!=t)&&(e.value=""+t):e.value!==""+t&&(e.value=""+t);else if(r==="submit"||r==="reset"){e.removeAttribute("value");return}a.hasOwnProperty("value")?Wu(e,a.type,t):a.hasOwnProperty("defaultValue")&&Wu(e,a.type,Aa(a.defaultValue)),a.checked==null&&a.defaultChecked!=null&&(e.defaultChecked=!!a.defaultChecked)}function hd(e,a,t){if(a.hasOwnProperty("value")||a.hasOwnProperty("defaultValue")){var r=a.type;if(!(r!=="submit"&&r!=="reset"||a.value!==void 0&&a.value!==null))return;a=""+e._wrapperState.initialValue,t||a===e.value||(e.value=a),e.defaultValue=a}t=e.name,t!==""&&(e.name=""),e.defaultChecked=!!e._wrapperState.initialChecked,t!==""&&(e.name=t)}function Wu(e,a,t){(a!=="number"||nl(e.ownerDocument)!==e)&&(t==null?e.defaultValue=""+e._wrapperState.initialValue:e.defaultValue!==""+t&&(e.defaultValue=""+t))}var pr=Array.isArray;function Lt(e,a,t,r){if(e=e.options,a){a={};for(var o=0;o<t.length;o++)a["$"+t[o]]=!0;for(t=0;t<e.length;t++)o=a.hasOwnProperty("$"+e[t].value),e[t].selected!==o&&(e[t].selected=o),o&&r&&(e[t].defaultSelected=!0)}else{for(t=""+Aa(t),a=null,o=0;o<e.length;o++){if(e[o].value===t){e[o].selected=!0,r&&(e[o].defaultSelected=!0);return}a!==null||e[o].disabled||(a=e[o])}a!==null&&(a.selected=!0)}}function Gu(e,a){if(a.dangerouslySetInnerHTML!=null)throw Error(y(91));return j({},a,{value:void 0,defaultValue:void 0,children:""+e._wrapperState.initialValue})}function gd(e,a){var t=a.value;if(t==null){if(t=a.children,a=a.defaultValue,t!=null){if(a!=null)throw Error(y(92));if(pr(t)){if(1<t.length)throw Error(y(93));t=t[0]}a=t}a==null&&(a=""),t=a}e._wrapperState={initialValue:Aa(t)}}function wi(e,a){var t=Aa(a.value),r=Aa(a.defaultValue);t!=null&&(t=""+t,t!==e.value&&(e.value=t),a.defaultValue==null&&e.defaultValue!==t&&(e.defaultValue=t)),r!=null&&(e.defaultValue=""+r)}function xd(e){var a=e.textContent;a===e._wrapperState.initialValue&&a!==""&&a!==null&&(e.value=a)}function ki(e){switch(e){case"svg":return"http://www.w3.org/2000/svg";case"math":return"http://www.w3.org/1998/Math/MathML";default:return"http://www.w3.org/1999/xhtml"}}function Xu(e,a){return e==null||e==="http://www.w3.org/1999/xhtml"?ki(a):e==="http://www.w3.org/2000/svg"&&a==="foreignObject"?"http://www.w3.org/1999/xhtml":e}var Eo,Pi=(function(e){return typeof MSApp<"u"&&MSApp.execUnsafeLocalFunction?function(a,t,r,o){MSApp.execUnsafeLocalFunction(function(){return e(a,t,r,o)})}:e})(function(e,a){if(e.namespaceURI!=="http://www.w3.org/2000/svg"||"innerHTML"in e)e.innerHTML=a;else{for(Eo=Eo||document.createElement("div"),Eo.innerHTML="<svg>"+a.valueOf().toString()+"</svg>",a=Eo.firstChild;e.firstChild;)e.removeChild(e.firstChild);for(;a.firstChild;)e.appendChild(a.firstChild)}});function Pr(e,a){if(a){var t=e.firstChild;if(t&&t===e.lastChild&&t.nodeType===3){t.nodeValue=a;return}}e.textContent=a}var gr={animationIterationCount:!0,aspectRatio:!0,borderImageOutset:!0,borderImageSlice:!0,borderImageWidth:!0,boxFlex:!0,boxFlexGroup:!0,boxOrdinalGroup:!0,columnCount:!0,columns:!0,flex:!0,flexGrow:!0,flexPositive:!0,flexShrink:!0,flexNegative:!0,flexOrder:!0,gridArea:!0,gridRow:!0,gridRowEnd:!0,gridRowSpan:!0,gridRowStart:!0,gridColumn:!0,gridColumnEnd:!0,gridColumnSpan:!0,gridColumnStart:!0,fontWeight:!0,lineClamp:!0,lineHeight:!0,opacity:!0,order:!0,orphans:!0,tabSize:!0,widows:!0,zIndex:!0,zoom:!0,fillOpacity:!0,floodOpacity:!0,stopOpacity:!0,strokeDasharray:!0,strokeDashoffset:!0,strokeMiterlimit:!0,strokeOpacity:!0,strokeWidth:!0},xp=["Webkit","ms","Moz","O"];Object.keys(gr).forEach(function(e){xp.forEach(function(a){a=a+e.charAt(0).toUpperCase()+e.substring(1),gr[a]=gr[e]})});function Ai(e,a,t){return a==null||typeof a=="boolean"||a===""?"":t||typeof a!="number"||a===0||gr.hasOwnProperty(e)&&gr[e]?(""+a).trim():a+"px"}function Mi(e,a){e=e.style;for(var t in a)if(a.hasOwnProperty(t)){var r=t.indexOf("--")===0,o=Ai(t,a[t],r);t==="float"&&(t="cssFloat"),r?e.setProperty(t,o):e[t]=o}}var Lp=j({menuitem:!0},{area:!0,base:!0,br:!0,col:!0,embed:!0,hr:!0,img:!0,input:!0,keygen:!0,link:!0,meta:!0,param:!0,source:!0,track:!0,wbr:!0});function ju(e,a){if(a){if(Lp[e]&&(a.children!=null||a.dangerouslySetInnerHTML!=null))throw Error(y(137,e));if(a.dangerouslySetInnerHTML!=null){if(a.children!=null)throw Error(y(60));if(typeof a.dangerouslySetInnerHTML!="object"||!("__html"in a.dangerouslySetInnerHTML))throw Error(y(61))}if(a.style!=null&&typeof a.style!="object")throw Error(y(62))}}function Ku(e,a){if(e.indexOf("-")===-1)return typeof a.is=="string";switch(e){case"annotation-xml":case"color-profile":case"font-face":case"font-face-src":case"font-face-uri":case"font-face-format":case"font-face-name":case"missing-glyph":return!1;default:return!0}}var Yu=null;function zn(e){return e=e.target||e.srcElement||window,e.correspondingUseElement&&(e=e.correspondingUseElement),e.nodeType===3?e.parentNode:e}var Zu=null,yt=null,It=null;function Ld(e){if(e=Wr(e)){if(typeof Zu!="function")throw Error(y(280));var a=e.stateNode;a&&(a=Rl(a),Zu(e.stateNode,e.type,a))}}function Di(e){yt?It?It.push(e):It=[e]:yt=e}function Fi(){if(yt){var e=yt,a=It;if(It=yt=null,Ld(e),a)for(e=0;e<a.length;e++)Ld(a[e])}}function Bi(e,a){return e(a)}function Ti(){}var Lu=!1;function Oi(e,a,t){if(Lu)return e(a,t);Lu=!0;try{return Bi(e,a,t)}finally{Lu=!1,(yt!==null||It!==null)&&(Ti(),Fi())}}function Ar(e,a){var t=e.stateNode;if(t===null)return null;var r=Rl(t);if(r===null)return null;t=r[a];e:switch(a){case"onClick":case"onClickCapture":case"onDoubleClick":case"onDoubleClickCapture":case"onMouseDown":case"onMouseDownCapture":case"onMouseMove":case"onMouseMoveCapture":case"onMouseUp":case"onMouseUpCapture":case"onMouseEnter":(r=!r.disabled)||(e=e.type,r=!(e==="button"||e==="input"||e==="select"||e==="textarea")),e=!r;break e;default:e=!1}if(e)return null;if(t&&typeof t!="function")throw Error(y(231,a,typeof t));return t}var Qu=!1;if(ra)try{ot={},Object.defineProperty(ot,"passive",{get:function(){Qu=!0}}),window.addEventListener("test",ot,ot),window.removeEventListener("test",ot,ot)}catch{Qu=!1}var ot;function yp(e,a,t,r,o,l,u,n,s){var f=Array.prototype.slice.call(arguments,3);try{a.apply(t,f)}catch(g){this.onError(g)}}var xr=!1,sl=null,dl=!1,$u=null,Ip={onError:function(e){xr=!0,sl=e}};function vp(e,a,t,r,o,l,u,n,s){xr=!1,sl=null,yp.apply(Ip,arguments)}function Cp(e,a,t,r,o,l,u,n,s){if(vp.apply(this,arguments),xr){if(xr){var f=sl;xr=!1,sl=null}else throw Error(y(198));dl||(dl=!0,$u=f)}}function $a(e){var a=e,t=e;if(e.alternate)for(;a.return;)a=a.return;else{e=a;do a=e,(a.flags&4098)!==0&&(t=a.return),e=a.return;while(e)}return a.tag===3?t:null}function Ei(e){if(e.tag===13){var a=e.memoizedState;if(a===null&&(e=e.alternate,e!==null&&(a=e.memoizedState)),a!==null)return a.dehydrated}return null}function yd(e){if($a(e)!==e)throw Error(y(188))}function Sp(e){var a=e.alternate;if(!a){if(a=$a(e),a===null)throw Error(y(188));return a!==e?null:e}for(var t=e,r=a;;){var o=t.return;if(o===null)break;var l=o.alternate;if(l===null){if(r=o.return,r!==null){t=r;continue}break}if(o.child===l.child){for(l=o.child;l;){if(l===t)return yd(o),e;if(l===r)return yd(o),a;l=l.sibling}throw Error(y(188))}if(t.return!==r.return)t=o,r=l;else{for(var u=!1,n=o.child;n;){if(n===t){u=!0,t=o,r=l;break}if(n===r){u=!0,r=o,t=l;break}n=n.sibling}if(!u){for(n=l.child;n;){if(n===t){u=!0,t=l,r=o;break}if(n===r){u=!0,r=l,t=o;break}n=n.sibling}if(!u)throw Error(y(189))}}if(t.alternate!==r)throw Error(y(190))}if(t.tag!==3)throw Error(y(188));return t.stateNode.current===t?e:a}function Ri(e){return e=Sp(e),e!==null?zi(e):null}function zi(e){if(e.tag===5||e.tag===6)return e;for(e=e.child;e!==null;){var a=zi(e);if(a!==null)return a;e=e.sibling}return null}var bi=ke.unstable_scheduleCallback,Id=ke.unstable_cancelCallback,wp=ke.unstable_shouldYield,kp=ke.unstable_requestPaint,Z=ke.unstable_now,Pp=ke.unstable_getCurrentPriorityLevel,bn=ke.unstable_ImmediatePriority,qi=ke.unstable_UserBlockingPriority,il=ke.unstable_NormalPriority,Ap=ke.unstable_LowPriority,Hi=ke.unstable_IdlePriority,Bl=null,Ye=null;function Mp(e){if(Ye&&typeof Ye.onCommitFiberRoot=="function")try{Ye.onCommitFiberRoot(Bl,e,void 0,(e.current.flags&128)===128)}catch{}}var Ne=Math.clz32?Math.clz32:Bp,Dp=Math.log,Fp=Math.LN2;function Bp(e){return e>>>=0,e===0?32:31-(Dp(e)/Fp|0)|0}var Ro=64,zo=4194304;function mr(e){switch(e&-e){case 1:return 1;case 2:return 2;case 4:return 4;case 8:return 8;case 16:return 16;case 32:return 32;case 64:case 128:case 256:case 512:case 1024:case 2048:case 4096:case 8192:case 16384:case 32768:case 65536:case 131072:case 262144:case 524288:case 1048576:case 2097152:return e&4194240;case 4194304:case 8388608:case 16777216:case 33554432:case 67108864:return e&130023424;case 134217728:return 134217728;case 268435456:return 268435456;case 536870912:return 536870912;case 1073741824:return 1073741824;default:return e}}function fl(e,a){var t=e.pendingLanes;if(t===0)return 0;var r=0,o=e.suspendedLanes,l=e.pingedLanes,u=t&268435455;if(u!==0){var n=u&~o;n!==0?r=mr(n):(l&=u,l!==0&&(r=mr(l)))}else u=t&~o,u!==0?r=mr(u):l!==0&&(r=mr(l));if(r===0)return 0;if(a!==0&&a!==r&&(a&o)===0&&(o=r&-r,l=a&-a,o>=l||o===16&&(l&4194240)!==0))return a;if((r&4)!==0&&(r|=t&16),a=e.entangledLanes,a!==0)for(e=e.entanglements,a&=r;0<a;)t=31-Ne(a),o=1<<t,r|=e[t],a&=~o;return r}function Tp(e,a){switch(e){case 1:case 2:case 4:return a+250;case 8:case 16:case 32:case 64:case 128:case 256:case 512:case 1024:case 2048:case 4096:case 8192:case 16384:case 32768:case 65536:case 131072:case 262144:case 524288:case 1048576:case 2097152:return a+5e3;case 4194304:case 8388608:case 16777216:case 33554432:case 67108864:return-1;case 134217728:case 268435456:case 536870912:case 1073741824:return-1;default:return-1}}function Op(e,a){for(var t=e.suspendedLanes,r=e.pingedLanes,o=e.expirationTimes,l=e.pendingLanes;0<l;){var u=31-Ne(l),n=1<<u,s=o[u];s===-1?((n&t)===0||(n&r)!==0)&&(o[u]=Tp(n,a)):s<=a&&(e.expiredLanes|=n),l&=~n}}function Ju(e){return e=e.pendingLanes&-1073741825,e!==0?e:e&1073741824?1073741824:0}function Ui(){var e=Ro;return Ro<<=1,(Ro&4194240)===0&&(Ro=64),e}function yu(e){for(var a=[],t=0;31>t;t++)a.push(e);return a}function _r(e,a,t){e.pendingLanes|=a,a!==536870912&&(e.suspendedLanes=0,e.pingedLanes=0),e=e.eventTimes,a=31-Ne(a),e[a]=t}function Ep(e,a){var t=e.pendingLanes&~a;e.pendingLanes=a,e.suspendedLanes=0,e.pingedLanes=0,e.expiredLanes&=a,e.mutableReadLanes&=a,e.entangledLanes&=a,a=e.entanglements;var r=e.eventTimes;for(e=e.expirationTimes;0<t;){var o=31-Ne(t),l=1<<o;a[o]=0,r[o]=-1,e[o]=-1,t&=~l}}function qn(e,a){var t=e.entangledLanes|=a;for(e=e.entanglements;t;){var r=31-Ne(t),o=1<<r;o&a|e[r]&a&&(e[r]|=a),t&=~o}}var b=0;function Ni(e){return e&=-e,1<e?4<e?(e&268435455)!==0?16:536870912:4:1}var _i,Hn,Vi,Wi,Gi,en=!1,bo=[],ya=null,Ia=null,va=null,Mr=new Map,Dr=new Map,ha=[],Rp="mousedown mouseup touchcancel touchend touchstart auxclick dblclick pointercancel pointerdown pointerup dragend dragstart drop compositionend compositionstart keydown keypress keyup input textInput copy cut paste click change contextmenu reset submit".split(" ");function vd(e,a){switch(e){case"focusin":case"focusout":ya=null;break;case"dragenter":case"dragleave":Ia=null;break;case"mouseover":case"mouseout":va=null;break;case"pointerover":case"pointerout":Mr.delete(a.pointerId);break;case"gotpointercapture":case"lostpointercapture":Dr.delete(a.pointerId)}}function lr(e,a,t,r,o,l){return e===null||e.nativeEvent!==l?(e={blockedOn:a,domEventName:t,eventSystemFlags:r,nativeEvent:l,targetContainers:[o]},a!==null&&(a=Wr(a),a!==null&&Hn(a)),e):(e.eventSystemFlags|=r,a=e.targetContainers,o!==null&&a.indexOf(o)===-1&&a.push(o),e)}function zp(e,a,t,r,o){switch(a){case"focusin":return ya=lr(ya,e,a,t,r,o),!0;case"dragenter":return Ia=lr(Ia,e,a,t,r,o),!0;case"mouseover":return va=lr(va,e,a,t,r,o),!0;case"pointerover":var l=o.pointerId;return Mr.set(l,lr(Mr.get(l)||null,e,a,t,r,o)),!0;case"gotpointercapture":return l=o.pointerId,Dr.set(l,lr(Dr.get(l)||null,e,a,t,r,o)),!0}return!1}function Xi(e){var a=Na(e.target);if(a!==null){var t=$a(a);if(t!==null){if(a=t.tag,a===13){if(a=Ei(t),a!==null){e.blockedOn=a,Gi(e.priority,function(){Vi(t)});return}}else if(a===3&&t.stateNode.current.memoizedState.isDehydrated){e.blockedOn=t.tag===3?t.stateNode.containerInfo:null;return}}}e.blockedOn=null}function Qo(e){if(e.blockedOn!==null)return!1;for(var a=e.targetContainers;0<a.length;){var t=an(e.domEventName,e.eventSystemFlags,a[0],e.nativeEvent);if(t===null){t=e.nativeEvent;var r=new t.constructor(t.type,t);Yu=r,t.target.dispatchEvent(r),Yu=null}else return a=Wr(t),a!==null&&Hn(a),e.blockedOn=t,!1;a.shift()}return!0}function Cd(e,a,t){Qo(e)&&t.delete(a)}function bp(){en=!1,ya!==null&&Qo(ya)&&(ya=null),Ia!==null&&Qo(Ia)&&(Ia=null),va!==null&&Qo(va)&&(va=null),Mr.forEach(Cd),Dr.forEach(Cd)}function ur(e,a){e.blockedOn===a&&(e.blockedOn=null,en||(en=!0,ke.unstable_scheduleCallback(ke.unstable_NormalPriority,bp)))}function Fr(e){function a(o){return ur(o,e)}if(0<bo.length){ur(bo[0],e);for(var t=1;t<bo.length;t++){var r=bo[t];r.blockedOn===e&&(r.blockedOn=null)}}for(ya!==null&&ur(ya,e),Ia!==null&&ur(Ia,e),va!==null&&ur(va,e),Mr.forEach(a),Dr.forEach(a),t=0;t<ha.length;t++)r=ha[t],r.blockedOn===e&&(r.blockedOn=null);for(;0<ha.length&&(t=ha[0],t.blockedOn===null);)Xi(t),t.blockedOn===null&&ha.shift()}var vt=na.ReactCurrentBatchConfig,cl=!0;function qp(e,a,t,r){var o=b,l=vt.transition;vt.transition=null;try{b=1,Un(e,a,t,r)}finally{b=o,vt.transition=l}}function Hp(e,a,t,r){var o=b,l=vt.transition;vt.transition=null;try{b=4,Un(e,a,t,r)}finally{b=o,vt.transition=l}}function Un(e,a,t,r){if(cl){var o=an(e,a,t,r);if(o===null)Pu(e,a,r,pl,t),vd(e,r);else if(zp(o,e,a,t,r))r.stopPropagation();else if(vd(e,r),a&4&&-1<Rp.indexOf(e)){for(;o!==null;){var l=Wr(o);if(l!==null&&_i(l),l=an(e,a,t,r),l===null&&Pu(e,a,r,pl,t),l===o)break;o=l}o!==null&&r.stopPropagation()}else Pu(e,a,r,null,t)}}var pl=null;function an(e,a,t,r){if(pl=null,e=zn(r),e=Na(e),e!==null)if(a=$a(e),a===null)e=null;else if(t=a.tag,t===13){if(e=Ei(a),e!==null)return e;e=null}else if(t===3){if(a.stateNode.current.memoizedState.isDehydrated)return a.tag===3?a.stateNode.containerInfo:null;e=null}else a!==e&&(e=null);return pl=e,null}function ji(e){switch(e){case"cancel":case"click":case"close":case"contextmenu":case"copy":case"cut":case"auxclick":case"dblclick":case"dragend":case"dragstart":case"drop":case"focusin":case"focusout":case"input":case"invalid":case"keydown":case"keypress":case"keyup":case"mousedown":case"mouseup":case"paste":case"pause":case"play":case"pointercancel":case"pointerdown":case"pointerup":case"ratechange":case"reset":case"resize":case"seeked":case"submit":case"touchcancel":case"touchend":case"touchstart":case"volumechange":case"change":case"selectionchange":case"textInput":case"compositionstart":case"compositionend":case"compositionupdate":case"beforeblur":case"afterblur":case"beforeinput":case"blur":case"fullscreenchange":case"focus":case"hashchange":case"popstate":case"select":case"selectstart":return 1;case"drag":case"dragenter":case"dragexit":case"dragleave":case"dragover":case"mousemove":case"mouseout":case"mouseover":case"pointermove":case"pointerout":case"pointerover":case"scroll":case"toggle":case"touchmove":case"wheel":case"mouseenter":case"mouseleave":case"pointerenter":case"pointerleave":return 4;case"message":switch(Pp()){case bn:return 1;case qi:return 4;case il:case Ap:return 16;case Hi:return 536870912;default:return 16}default:return 16}}var xa=null,Nn=null,$o=null;function Ki(){if($o)return $o;var e,a=Nn,t=a.length,r,o="value"in xa?xa.value:xa.textContent,l=o.length;for(e=0;e<t&&a[e]===o[e];e++);var u=t-e;for(r=1;r<=u&&a[t-r]===o[l-r];r++);return $o=o.slice(e,1<r?1-r:void 0)}function Jo(e){var a=e.keyCode;return"charCode"in e?(e=e.charCode,e===0&&a===13&&(e=13)):e=a,e===10&&(e=13),32<=e||e===13?e:0}function qo(){return!0}function Sd(){return!1}function Pe(e){function a(t,r,o,l,u){this._reactName=t,this._targetInst=o,this.type=r,this.nativeEvent=l,this.target=u,this.currentTarget=null;for(var n in e)e.hasOwnProperty(n)&&(t=e[n],this[n]=t?t(l):l[n]);return this.isDefaultPrevented=(l.defaultPrevented!=null?l.defaultPrevented:l.returnValue===!1)?qo:Sd,this.isPropagationStopped=Sd,this}return j(a.prototype,{preventDefault:function(){this.defaultPrevented=!0;var t=this.nativeEvent;t&&(t.preventDefault?t.preventDefault():typeof t.returnValue!="unknown"&&(t.returnValue=!1),this.isDefaultPrevented=qo)},stopPropagation:function(){var t=this.nativeEvent;t&&(t.stopPropagation?t.stopPropagation():typeof t.cancelBubble!="unknown"&&(t.cancelBubble=!0),this.isPropagationStopped=qo)},persist:function(){},isPersistent:qo}),a}var Bt={eventPhase:0,bubbles:0,cancelable:0,timeStamp:function(e){return e.timeStamp||Date.now()},defaultPrevented:0,isTrusted:0},_n=Pe(Bt),Vr=j({},Bt,{view:0,detail:0}),Up=Pe(Vr),Iu,vu,nr,Tl=j({},Vr,{screenX:0,screenY:0,clientX:0,clientY:0,pageX:0,pageY:0,ctrlKey:0,shiftKey:0,altKey:0,metaKey:0,getModifierState:Vn,button:0,buttons:0,relatedTarget:function(e){return e.relatedTarget===void 0?e.fromElement===e.srcElement?e.toElement:e.fromElement:e.relatedTarget},movementX:function(e){return"movementX"in e?e.movementX:(e!==nr&&(nr&&e.type==="mousemove"?(Iu=e.screenX-nr.screenX,vu=e.screenY-nr.screenY):vu=Iu=0,nr=e),Iu)},movementY:function(e){return"movementY"in e?e.movementY:vu}}),wd=Pe(Tl),Np=j({},Tl,{dataTransfer:0}),_p=Pe(Np),Vp=j({},Vr,{relatedTarget:0}),Cu=Pe(Vp),Wp=j({},Bt,{animationName:0,elapsedTime:0,pseudoElement:0}),Gp=Pe(Wp),Xp=j({},Bt,{clipboardData:function(e){return"clipboardData"in e?e.clipboardData:window.clipboardData}}),jp=Pe(Xp),Kp=j({},Bt,{data:0}),kd=Pe(Kp),Yp={Esc:"Escape",Spacebar:" ",Left:"ArrowLeft",Up:"ArrowUp",Right:"ArrowRight",Down:"ArrowDown",Del:"Delete",Win:"OS",Menu:"ContextMenu",Apps:"ContextMenu",Scroll:"ScrollLock",MozPrintableKey:"Unidentified"},Zp={8:"Backspace",9:"Tab",12:"Clear",13:"Enter",16:"Shift",17:"Control",18:"Alt",19:"Pause",20:"CapsLock",27:"Escape",32:" ",33:"PageUp",34:"PageDown",35:"End",36:"Home",37:"ArrowLeft",38:"ArrowUp",39:"ArrowRight",40:"ArrowDown",45:"Insert",46:"Delete",112:"F1",113:"F2",114:"F3",115:"F4",116:"F5",117:"F6",118:"F7",119:"F8",120:"F9",121:"F10",122:"F11",123:"F12",144:"NumLock",145:"ScrollLock",224:"Meta"},Qp={Alt:"altKey",Control:"ctrlKey",Meta:"metaKey",Shift:"shiftKey"};function $p(e){var a=this.nativeEvent;return a.getModifierState?a.getModifierState(e):(e=Qp[e])?!!a[e]:!1}function Vn(){return $p}var Jp=j({},Vr,{key:function(e){if(e.key){var a=Yp[e.key]||e.key;if(a!=="Unidentified")return a}return e.type==="keypress"?(e=Jo(e),e===13?"Enter":String.fromCharCode(e)):e.type==="keydown"||e.type==="keyup"?Zp[e.keyCode]||"Unidentified":""},code:0,location:0,ctrlKey:0,shiftKey:0,altKey:0,metaKey:0,repeat:0,locale:0,getModifierState:Vn,charCode:function(e){return e.type==="keypress"?Jo(e):0},keyCode:function(e){return e.type==="keydown"||e.type==="keyup"?e.keyCode:0},which:function(e){return e.type==="keypress"?Jo(e):e.type==="keydown"||e.type==="keyup"?e.keyCode:0}}),em=Pe(Jp),am=j({},Tl,{pointerId:0,width:0,height:0,pressure:0,tangentialPressure:0,tiltX:0,tiltY:0,twist:0,pointerType:0,isPrimary:0}),Pd=Pe(am),tm=j({},Vr,{touches:0,targetTouches:0,changedTouches:0,altKey:0,metaKey:0,ctrlKey:0,shiftKey:0,getModifierState:Vn}),rm=Pe(tm),om=j({},Bt,{propertyName:0,elapsedTime:0,pseudoElement:0}),lm=Pe(om),um=j({},Tl,{deltaX:function(e){return"deltaX"in e?e.deltaX:"wheelDeltaX"in e?-e.wheelDeltaX:0},deltaY:function(e){return"deltaY"in e?e.deltaY:"wheelDeltaY"in e?-e.wheelDeltaY:"wheelDelta"in e?-e.wheelDelta:0},deltaZ:0,deltaMode:0}),nm=Pe(um),sm=[9,13,27,32],Wn=ra&&"CompositionEvent"in window,Lr=null;ra&&"documentMode"in document&&(Lr=document.documentMode);var dm=ra&&"TextEvent"in window&&!Lr,Yi=ra&&(!Wn||Lr&&8<Lr&&11>=Lr),Ad=" ",Md=!1;function Zi(e,a){switch(e){case"keyup":return sm.indexOf(a.keyCode)!==-1;case"keydown":return a.keyCode!==229;case"keypress":case"mousedown":case"focusout":return!0;default:return!1}}function Qi(e){return e=e.detail,typeof e=="object"&&"data"in e?e.data:null}var st=!1;function im(e,a){switch(e){case"compositionend":return Qi(a);case"keypress":return a.which!==32?null:(Md=!0,Ad);case"textInput":return e=a.data,e===Ad&&Md?null:e;default:return null}}function fm(e,a){if(st)return e==="compositionend"||!Wn&&Zi(e,a)?(e=Ki(),$o=Nn=xa=null,st=!1,e):null;switch(e){case"paste":return null;case"keypress":if(!(a.ctrlKey||a.altKey||a.metaKey)||a.ctrlKey&&a.altKey){if(a.char&&1<a.char.length)return a.char;if(a.which)return String.fromCharCode(a.which)}return null;case"compositionend":return Yi&&a.locale!=="ko"?null:a.data;default:return null}}var cm={color:!0,date:!0,datetime:!0,"datetime-local":!0,email:!0,month:!0,number:!0,password:!0,range:!0,search:!0,tel:!0,text:!0,time:!0,url:!0,week:!0};function Dd(e){var a=e&&e.nodeName&&e.nodeName.toLowerCase();return a==="input"?!!cm[e.type]:a==="textarea"}function $i(e,a,t,r){Di(r),a=ml(a,"onChange"),0<a.length&&(t=new _n("onChange","change",null,t,r),e.push({event:t,listeners:a}))}var yr=null,Br=null;function pm(e){df(e,0)}function Ol(e){var a=ft(e);if(Ci(a))return e}function mm(e,a){if(e==="change")return a}var Ji=!1;ra&&(ra?(Uo="oninput"in document,Uo||(Su=document.createElement("div"),Su.setAttribute("oninput","return;"),Uo=typeof Su.oninput=="function"),Ho=Uo):Ho=!1,Ji=Ho&&(!document.documentMode||9<document.documentMode));var Ho,Uo,Su;function Fd(){yr&&(yr.detachEvent("onpropertychange",ef),Br=yr=null)}function ef(e){if(e.propertyName==="value"&&Ol(Br)){var a=[];$i(a,Br,e,zn(e)),Oi(pm,a)}}function hm(e,a,t){e==="focusin"?(Fd(),yr=a,Br=t,yr.attachEvent("onpropertychange",ef)):e==="focusout"&&Fd()}function gm(e){if(e==="selectionchange"||e==="keyup"||e==="keydown")return Ol(Br)}function xm(e,a){if(e==="click")return Ol(a)}function Lm(e,a){if(e==="input"||e==="change")return Ol(a)}function ym(e,a){return e===a&&(e!==0||1/e===1/a)||e!==e&&a!==a}var Ve=typeof Object.is=="function"?Object.is:ym;function Tr(e,a){if(Ve(e,a))return!0;if(typeof e!="object"||e===null||typeof a!="object"||a===null)return!1;var t=Object.keys(e),r=Object.keys(a);if(t.length!==r.length)return!1;for(r=0;r<t.length;r++){var o=t[r];if(!bu.call(a,o)||!Ve(e[o],a[o]))return!1}return!0}function Bd(e){for(;e&&e.firstChild;)e=e.firstChild;return e}function Td(e,a){var t=Bd(e);e=0;for(var r;t;){if(t.nodeType===3){if(r=e+t.textContent.length,e<=a&&r>=a)return{node:t,offset:a-e};e=r}e:{for(;t;){if(t.nextSibling){t=t.nextSibling;break e}t=t.parentNode}t=void 0}t=Bd(t)}}function af(e,a){return e&&a?e===a?!0:e&&e.nodeType===3?!1:a&&a.nodeType===3?af(e,a.parentNode):"contains"in e?e.contains(a):e.compareDocumentPosition?!!(e.compareDocumentPosition(a)&16):!1:!1}function tf(){for(var e=window,a=nl();a instanceof e.HTMLIFrameElement;){try{var t=typeof a.contentWindow.location.href=="string"}catch{t=!1}if(t)e=a.contentWindow;else break;a=nl(e.document)}return a}function Gn(e){var a=e&&e.nodeName&&e.nodeName.toLowerCase();return a&&(a==="input"&&(e.type==="text"||e.type==="search"||e.type==="tel"||e.type==="url"||e.type==="password")||a==="textarea"||e.contentEditable==="true")}function Im(e){var a=tf(),t=e.focusedElem,r=e.selectionRange;if(a!==t&&t&&t.ownerDocument&&af(t.ownerDocument.documentElement,t)){if(r!==null&&Gn(t)){if(a=r.start,e=r.end,e===void 0&&(e=a),"selectionStart"in t)t.selectionStart=a,t.selectionEnd=Math.min(e,t.value.length);else if(e=(a=t.ownerDocument||document)&&a.defaultView||window,e.getSelection){e=e.getSelection();var o=t.textContent.length,l=Math.min(r.start,o);r=r.end===void 0?l:Math.min(r.end,o),!e.extend&&l>r&&(o=r,r=l,l=o),o=Td(t,l);var u=Td(t,r);o&&u&&(e.rangeCount!==1||e.anchorNode!==o.node||e.anchorOffset!==o.offset||e.focusNode!==u.node||e.focusOffset!==u.offset)&&(a=a.createRange(),a.setStart(o.node,o.offset),e.removeAllRanges(),l>r?(e.addRange(a),e.extend(u.node,u.offset)):(a.setEnd(u.node,u.offset),e.addRange(a)))}}for(a=[],e=t;e=e.parentNode;)e.nodeType===1&&a.push({element:e,left:e.scrollLeft,top:e.scrollTop});for(typeof t.focus=="function"&&t.focus(),t=0;t<a.length;t++)e=a[t],e.element.scrollLeft=e.left,e.element.scrollTop=e.top}}var vm=ra&&"documentMode"in document&&11>=document.documentMode,dt=null,tn=null,Ir=null,rn=!1;function Od(e,a,t){var r=t.window===t?t.document:t.nodeType===9?t:t.ownerDocument;rn||dt==null||dt!==nl(r)||(r=dt,"selectionStart"in r&&Gn(r)?r={start:r.selectionStart,end:r.selectionEnd}:(r=(r.ownerDocument&&r.ownerDocument.defaultView||window).getSelection(),r={anchorNode:r.anchorNode,anchorOffset:r.anchorOffset,focusNode:r.focusNode,focusOffset:r.focusOffset}),Ir&&Tr(Ir,r)||(Ir=r,r=ml(tn,"onSelect"),0<r.length&&(a=new _n("onSelect","select",null,a,t),e.push({event:a,listeners:r}),a.target=dt)))}function No(e,a){var t={};return t[e.toLowerCase()]=a.toLowerCase(),t["Webkit"+e]="webkit"+a,t["Moz"+e]="moz"+a,t}var it={animationend:No("Animation","AnimationEnd"),animationiteration:No("Animation","AnimationIteration"),animationstart:No("Animation","AnimationStart"),transitionend:No("Transition","TransitionEnd")},wu={},rf={};ra&&(rf=document.createElement("div").style,"AnimationEvent"in window||(delete it.animationend.animation,delete it.animationiteration.animation,delete it.animationstart.animation),"TransitionEvent"in window||delete it.transitionend.transition);function El(e){if(wu[e])return wu[e];if(!it[e])return e;var a=it[e],t;for(t in a)if(a.hasOwnProperty(t)&&t in rf)return wu[e]=a[t];return e}var of=El("animationend"),lf=El("animationiteration"),uf=El("animationstart"),nf=El("transitionend"),sf=new Map,Ed="abort auxClick cancel canPlay canPlayThrough click close contextMenu copy cut drag dragEnd dragEnter dragExit dragLeave dragOver dragStart drop durationChange emptied encrypted ended error gotPointerCapture input invalid keyDown keyPress keyUp load loadedData loadedMetadata loadStart lostPointerCapture mouseDown mouseMove mouseOut mouseOver mouseUp paste pause play playing pointerCancel pointerDown pointerMove pointerOut pointerOver pointerUp progress rateChange reset resize seeked seeking stalled submit suspend timeUpdate touchCancel touchEnd touchStart volumeChange scroll toggle touchMove waiting wheel".split(" ");function Da(e,a){sf.set(e,a),Qa(a,[e])}for(_o=0;_o<Ed.length;_o++)Vo=Ed[_o],Rd=Vo.toLowerCase(),zd=Vo[0].toUpperCase()+Vo.slice(1),Da(Rd,"on"+zd);var Vo,Rd,zd,_o;Da(of,"onAnimationEnd");Da(lf,"onAnimationIteration");Da(uf,"onAnimationStart");Da("dblclick","onDoubleClick");Da("focusin","onFocus");Da("focusout","onBlur");Da(nf,"onTransitionEnd");wt("onMouseEnter",["mouseout","mouseover"]);wt("onMouseLeave",["mouseout","mouseover"]);wt("onPointerEnter",["pointerout","pointerover"]);wt("onPointerLeave",["pointerout","pointerover"]);Qa("onChange","change click focusin focusout input keydown keyup selectionchange".split(" "));Qa("onSelect","focusout contextmenu dragend focusin keydown keyup mousedown mouseup selectionchange".split(" "));Qa("onBeforeInput",["compositionend","keypress","textInput","paste"]);Qa("onCompositionEnd","compositionend focusout keydown keypress keyup mousedown".split(" "));Qa("onCompositionStart","compositionstart focusout keydown keypress keyup mousedown".split(" "));Qa("onCompositionUpdate","compositionupdate focusout keydown keypress keyup mousedown".split(" "));var hr="abort canplay canplaythrough durationchange emptied encrypted ended error loadeddata loadedmetadata loadstart pause play playing progress ratechange resize seeked seeking stalled suspend timeupdate volumechange waiting".split(" "),Cm=new Set("cancel close invalid load scroll toggle".split(" ").concat(hr));function bd(e,a,t){var r=e.type||"unknown-event";e.currentTarget=t,Cp(r,a,void 0,e),e.currentTarget=null}function df(e,a){a=(a&4)!==0;for(var t=0;t<e.length;t++){var r=e[t],o=r.event;r=r.listeners;e:{var l=void 0;if(a)for(var u=r.length-1;0<=u;u--){var n=r[u],s=n.instance,f=n.currentTarget;if(n=n.listener,s!==l&&o.isPropagationStopped())break e;bd(o,n,f),l=s}else for(u=0;u<r.length;u++){if(n=r[u],s=n.instance,f=n.currentTarget,n=n.listener,s!==l&&o.isPropagationStopped())break e;bd(o,n,f),l=s}}}if(dl)throw e=$u,dl=!1,$u=null,e}function N(e,a){var t=a[sn];t===void 0&&(t=a[sn]=new Set);var r=e+"__bubble";t.has(r)||(ff(a,e,2,!1),t.add(r))}function ku(e,a,t){var r=0;a&&(r|=4),ff(t,e,r,a)}var Wo="_reactListening"+Math.random().toString(36).slice(2);function Or(e){if(!e[Wo]){e[Wo]=!0,xi.forEach(function(t){t!=="selectionchange"&&(Cm.has(t)||ku(t,!1,e),ku(t,!0,e))});var a=e.nodeType===9?e:e.ownerDocument;a===null||a[Wo]||(a[Wo]=!0,ku("selectionchange",!1,a))}}function ff(e,a,t,r){switch(ji(a)){case 1:var o=qp;break;case 4:o=Hp;break;default:o=Un}t=o.bind(null,a,t,e),o=void 0,!Qu||a!=="touchstart"&&a!=="touchmove"&&a!=="wheel"||(o=!0),r?o!==void 0?e.addEventListener(a,t,{capture:!0,passive:o}):e.addEventListener(a,t,!0):o!==void 0?e.addEventListener(a,t,{passive:o}):e.addEventListener(a,t,!1)}function Pu(e,a,t,r,o){var l=r;if((a&1)===0&&(a&2)===0&&r!==null)e:for(;;){if(r===null)return;var u=r.tag;if(u===3||u===4){var n=r.stateNode.containerInfo;if(n===o||n.nodeType===8&&n.parentNode===o)break;if(u===4)for(u=r.return;u!==null;){var s=u.tag;if((s===3||s===4)&&(s=u.stateNode.containerInfo,s===o||s.nodeType===8&&s.parentNode===o))return;u=u.return}for(;n!==null;){if(u=Na(n),u===null)return;if(s=u.tag,s===5||s===6){r=l=u;continue e}n=n.parentNode}}r=r.return}Oi(function(){var f=l,g=zn(t),x=[];e:{var h=sf.get(e);if(h!==void 0){var C=_n,I=e;switch(e){case"keypress":if(Jo(t)===0)break e;case"keydown":case"keyup":C=em;break;case"focusin":I="focus",C=Cu;break;case"focusout":I="blur",C=Cu;break;case"beforeblur":case"afterblur":C=Cu;break;case"click":if(t.button===2)break e;case"auxclick":case"dblclick":case"mousedown":case"mousemove":case"mouseup":case"mouseout":case"mouseover":case"contextmenu":C=wd;break;case"drag":case"dragend":case"dragenter":case"dragexit":case"dragleave":case"dragover":case"dragstart":case"drop":C=_p;break;case"touchcancel":case"touchend":case"touchmove":case"touchstart":C=rm;break;case of:case lf:case uf:C=Gp;break;case nf:C=lm;break;case"scroll":C=Up;break;case"wheel":C=nm;break;case"copy":case"cut":case"paste":C=jp;break;case"gotpointercapture":case"lostpointercapture":case"pointercancel":case"pointerdown":case"pointermove":case"pointerout":case"pointerover":case"pointerup":C=Pd}var S=(a&4)!==0,R=!S&&e==="scroll",c=S?h!==null?h+"Capture":null:h;S=[];for(var i=f,p;i!==null;){p=i;var L=p.stateNode;if(p.tag===5&&L!==null&&(p=L,c!==null&&(L=Ar(i,c),L!=null&&S.push(Er(i,L,p)))),R)break;i=i.return}0<S.length&&(h=new C(h,I,null,t,g),x.push({event:h,listeners:S}))}}if((a&7)===0){e:{if(h=e==="mouseover"||e==="pointerover",C=e==="mouseout"||e==="pointerout",h&&t!==Yu&&(I=t.relatedTarget||t.fromElement)&&(Na(I)||I[oa]))break e;if((C||h)&&(h=g.window===g?g:(h=g.ownerDocument)?h.defaultView||h.parentWindow:window,C?(I=t.relatedTarget||t.toElement,C=f,I=I?Na(I):null,I!==null&&(R=$a(I),I!==R||I.tag!==5&&I.tag!==6)&&(I=null)):(C=null,I=f),C!==I)){if(S=wd,L="onMouseLeave",c="onMouseEnter",i="mouse",(e==="pointerout"||e==="pointerover")&&(S=Pd,L="onPointerLeave",c="onPointerEnter",i="pointer"),R=C==null?h:ft(C),p=I==null?h:ft(I),h=new S(L,i+"leave",C,t,g),h.target=R,h.relatedTarget=p,L=null,Na(g)===f&&(S=new S(c,i+"enter",I,t,g),S.target=p,S.relatedTarget=R,L=S),R=L,C&&I)a:{for(S=C,c=I,i=0,p=S;p;p=lt(p))i++;for(p=0,L=c;L;L=lt(L))p++;for(;0<i-p;)S=lt(S),i--;for(;0<p-i;)c=lt(c),p--;for(;i--;){if(S===c||c!==null&&S===c.alternate)break a;S=lt(S),c=lt(c)}S=null}else S=null;C!==null&&qd(x,h,C,S,!1),I!==null&&R!==null&&qd(x,R,I,S,!0)}}e:{if(h=f?ft(f):window,C=h.nodeName&&h.nodeName.toLowerCase(),C==="select"||C==="input"&&h.type==="file")var P=mm;else if(Dd(h))if(Ji)P=Lm;else{P=gm;var M=hm}else(C=h.nodeName)&&C.toLowerCase()==="input"&&(h.type==="checkbox"||h.type==="radio")&&(P=xm);if(P&&(P=P(e,f))){$i(x,P,t,g);break e}M&&M(e,h,f),e==="focusout"&&(M=h._wrapperState)&&M.controlled&&h.type==="number"&&Wu(h,"number",h.value)}switch(M=f?ft(f):window,e){case"focusin":(Dd(M)||M.contentEditable==="true")&&(dt=M,tn=f,Ir=null);break;case"focusout":Ir=tn=dt=null;break;case"mousedown":rn=!0;break;case"contextmenu":case"mouseup":case"dragend":rn=!1,Od(x,t,g);break;case"selectionchange":if(vm)break;case"keydown":case"keyup":Od(x,t,g)}var D;if(Wn)e:{switch(e){case"compositionstart":var F="onCompositionStart";break e;case"compositionend":F="onCompositionEnd";break e;case"compositionupdate":F="onCompositionUpdate";break e}F=void 0}else st?Zi(e,t)&&(F="onCompositionEnd"):e==="keydown"&&t.keyCode===229&&(F="onCompositionStart");F&&(Yi&&t.locale!=="ko"&&(st||F!=="onCompositionStart"?F==="onCompositionEnd"&&st&&(D=Ki()):(xa=g,Nn="value"in xa?xa.value:xa.textContent,st=!0)),M=ml(f,F),0<M.length&&(F=new kd(F,e,null,t,g),x.push({event:F,listeners:M}),D?F.data=D:(D=Qi(t),D!==null&&(F.data=D)))),(D=dm?im(e,t):fm(e,t))&&(f=ml(f,"onBeforeInput"),0<f.length&&(g=new kd("onBeforeInput","beforeinput",null,t,g),x.push({event:g,listeners:f}),g.data=D))}df(x,a)})}function Er(e,a,t){return{instance:e,listener:a,currentTarget:t}}function ml(e,a){for(var t=a+"Capture",r=[];e!==null;){var o=e,l=o.stateNode;o.tag===5&&l!==null&&(o=l,l=Ar(e,t),l!=null&&r.unshift(Er(e,l,o)),l=Ar(e,a),l!=null&&r.push(Er(e,l,o))),e=e.return}return r}function lt(e){if(e===null)return null;do e=e.return;while(e&&e.tag!==5);return e||null}function qd(e,a,t,r,o){for(var l=a._reactName,u=[];t!==null&&t!==r;){var n=t,s=n.alternate,f=n.stateNode;if(s!==null&&s===r)break;n.tag===5&&f!==null&&(n=f,o?(s=Ar(t,l),s!=null&&u.unshift(Er(t,s,n))):o||(s=Ar(t,l),s!=null&&u.push(Er(t,s,n)))),t=t.return}u.length!==0&&e.push({event:a,listeners:u})}var Sm=/\r\n?/g,wm=/\u0000|\uFFFD/g;function Hd(e){return(typeof e=="string"?e:""+e).replace(Sm,`
`).replace(wm,"")}function Go(e,a,t){if(a=Hd(a),Hd(e)!==a&&t)throw Error(y(425))}function hl(){}var on=null,ln=null;function un(e,a){return e==="textarea"||e==="noscript"||typeof a.children=="string"||typeof a.children=="number"||typeof a.dangerouslySetInnerHTML=="object"&&a.dangerouslySetInnerHTML!==null&&a.dangerouslySetInnerHTML.__html!=null}var nn=typeof setTimeout=="function"?setTimeout:void 0,km=typeof clearTimeout=="function"?clearTimeout:void 0,Ud=typeof Promise=="function"?Promise:void 0,Pm=typeof queueMicrotask=="function"?queueMicrotask:typeof Ud<"u"?function(e){return Ud.resolve(null).then(e).catch(Am)}:nn;function Am(e){setTimeout(function(){throw e})}function Au(e,a){var t=a,r=0;do{var o=t.nextSibling;if(e.removeChild(t),o&&o.nodeType===8)if(t=o.data,t==="/$"){if(r===0){e.removeChild(o),Fr(a);return}r--}else t!=="$"&&t!=="$?"&&t!=="$!"||r++;t=o}while(t);Fr(a)}function Ca(e){for(;e!=null;e=e.nextSibling){var a=e.nodeType;if(a===1||a===3)break;if(a===8){if(a=e.data,a==="$"||a==="$!"||a==="$?")break;if(a==="/$")return null}}return e}function Nd(e){e=e.previousSibling;for(var a=0;e;){if(e.nodeType===8){var t=e.data;if(t==="$"||t==="$!"||t==="$?"){if(a===0)return e;a--}else t==="/$"&&a++}e=e.previousSibling}return null}var Tt=Math.random().toString(36).slice(2),Ke="__reactFiber$"+Tt,Rr="__reactProps$"+Tt,oa="__reactContainer$"+Tt,sn="__reactEvents$"+Tt,Mm="__reactListeners$"+Tt,Dm="__reactHandles$"+Tt;function Na(e){var a=e[Ke];if(a)return a;for(var t=e.parentNode;t;){if(a=t[oa]||t[Ke]){if(t=a.alternate,a.child!==null||t!==null&&t.child!==null)for(e=Nd(e);e!==null;){if(t=e[Ke])return t;e=Nd(e)}return a}e=t,t=e.parentNode}return null}function Wr(e){return e=e[Ke]||e[oa],!e||e.tag!==5&&e.tag!==6&&e.tag!==13&&e.tag!==3?null:e}function ft(e){if(e.tag===5||e.tag===6)return e.stateNode;throw Error(y(33))}function Rl(e){return e[Rr]||null}var dn=[],ct=-1;function Fa(e){return{current:e}}function _(e){0>ct||(e.current=dn[ct],dn[ct]=null,ct--)}function U(e,a){ct++,dn[ct]=e.current,e.current=a}var Ma={},fe=Fa(Ma),Le=Fa(!1),Xa=Ma;function kt(e,a){var t=e.type.contextTypes;if(!t)return Ma;var r=e.stateNode;if(r&&r.__reactInternalMemoizedUnmaskedChildContext===a)return r.__reactInternalMemoizedMaskedChildContext;var o={},l;for(l in t)o[l]=a[l];return r&&(e=e.stateNode,e.__reactInternalMemoizedUnmaskedChildContext=a,e.__reactInternalMemoizedMaskedChildContext=o),o}function ye(e){return e=e.childContextTypes,e!=null}function gl(){_(Le),_(fe)}function _d(e,a,t){if(fe.current!==Ma)throw Error(y(168));U(fe,a),U(Le,t)}function cf(e,a,t){var r=e.stateNode;if(a=a.childContextTypes,typeof r.getChildContext!="function")return t;r=r.getChildContext();for(var o in r)if(!(o in a))throw Error(y(108,hp(e)||"Unknown",o));return j({},t,r)}function xl(e){return e=(e=e.stateNode)&&e.__reactInternalMemoizedMergedChildContext||Ma,Xa=fe.current,U(fe,e),U(Le,Le.current),!0}function Vd(e,a,t){var r=e.stateNode;if(!r)throw Error(y(169));t?(e=cf(e,a,Xa),r.__reactInternalMemoizedMergedChildContext=e,_(Le),_(fe),U(fe,e)):_(Le),U(Le,t)}var Je=null,zl=!1,Mu=!1;function pf(e){Je===null?Je=[e]:Je.push(e)}function Fm(e){zl=!0,pf(e)}function Ba(){if(!Mu&&Je!==null){Mu=!0;var e=0,a=b;try{var t=Je;for(b=1;e<t.length;e++){var r=t[e];do r=r(!0);while(r!==null)}Je=null,zl=!1}catch(o){throw Je!==null&&(Je=Je.slice(e+1)),bi(bn,Ba),o}finally{b=a,Mu=!1}}return null}var pt=[],mt=0,Ll=null,yl=0,De=[],Fe=0,ja=null,ea=1,aa="";function Ha(e,a){pt[mt++]=yl,pt[mt++]=Ll,Ll=e,yl=a}function mf(e,a,t){De[Fe++]=ea,De[Fe++]=aa,De[Fe++]=ja,ja=e;var r=ea;e=aa;var o=32-Ne(r)-1;r&=~(1<<o),t+=1;var l=32-Ne(a)+o;if(30<l){var u=o-o%5;l=(r&(1<<u)-1).toString(32),r>>=u,o-=u,ea=1<<32-Ne(a)+o|t<<o|r,aa=l+e}else ea=1<<l|t<<o|r,aa=e}function Xn(e){e.return!==null&&(Ha(e,1),mf(e,1,0))}function jn(e){for(;e===Ll;)Ll=pt[--mt],pt[mt]=null,yl=pt[--mt],pt[mt]=null;for(;e===ja;)ja=De[--Fe],De[Fe]=null,aa=De[--Fe],De[Fe]=null,ea=De[--Fe],De[Fe]=null}var we=null,Se=null,V=!1,Ue=null;function hf(e,a){var t=Be(5,null,null,0);t.elementType="DELETED",t.stateNode=a,t.return=e,a=e.deletions,a===null?(e.deletions=[t],e.flags|=16):a.push(t)}function Wd(e,a){switch(e.tag){case 5:var t=e.type;return a=a.nodeType!==1||t.toLowerCase()!==a.nodeName.toLowerCase()?null:a,a!==null?(e.stateNode=a,we=e,Se=Ca(a.firstChild),!0):!1;case 6:return a=e.pendingProps===""||a.nodeType!==3?null:a,a!==null?(e.stateNode=a,we=e,Se=null,!0):!1;case 13:return a=a.nodeType!==8?null:a,a!==null?(t=ja!==null?{id:ea,overflow:aa}:null,e.memoizedState={dehydrated:a,treeContext:t,retryLane:1073741824},t=Be(18,null,null,0),t.stateNode=a,t.return=e,e.child=t,we=e,Se=null,!0):!1;default:return!1}}function fn(e){return(e.mode&1)!==0&&(e.flags&128)===0}function cn(e){if(V){var a=Se;if(a){var t=a;if(!Wd(e,a)){if(fn(e))throw Error(y(418));a=Ca(t.nextSibling);var r=we;a&&Wd(e,a)?hf(r,t):(e.flags=e.flags&-4097|2,V=!1,we=e)}}else{if(fn(e))throw Error(y(418));e.flags=e.flags&-4097|2,V=!1,we=e}}}function Gd(e){for(e=e.return;e!==null&&e.tag!==5&&e.tag!==3&&e.tag!==13;)e=e.return;we=e}function Xo(e){if(e!==we)return!1;if(!V)return Gd(e),V=!0,!1;var a;if((a=e.tag!==3)&&!(a=e.tag!==5)&&(a=e.type,a=a!=="head"&&a!=="body"&&!un(e.type,e.memoizedProps)),a&&(a=Se)){if(fn(e))throw gf(),Error(y(418));for(;a;)hf(e,a),a=Ca(a.nextSibling)}if(Gd(e),e.tag===13){if(e=e.memoizedState,e=e!==null?e.dehydrated:null,!e)throw Error(y(317));e:{for(e=e.nextSibling,a=0;e;){if(e.nodeType===8){var t=e.data;if(t==="/$"){if(a===0){Se=Ca(e.nextSibling);break e}a--}else t!=="$"&&t!=="$!"&&t!=="$?"||a++}e=e.nextSibling}Se=null}}else Se=we?Ca(e.stateNode.nextSibling):null;return!0}function gf(){for(var e=Se;e;)e=Ca(e.nextSibling)}function Pt(){Se=we=null,V=!1}function Kn(e){Ue===null?Ue=[e]:Ue.push(e)}var Bm=na.ReactCurrentBatchConfig;function sr(e,a,t){if(e=t.ref,e!==null&&typeof e!="function"&&typeof e!="object"){if(t._owner){if(t=t._owner,t){if(t.tag!==1)throw Error(y(309));var r=t.stateNode}if(!r)throw Error(y(147,e));var o=r,l=""+e;return a!==null&&a.ref!==null&&typeof a.ref=="function"&&a.ref._stringRef===l?a.ref:(a=function(u){var n=o.refs;u===null?delete n[l]:n[l]=u},a._stringRef=l,a)}if(typeof e!="string")throw Error(y(284));if(!t._owner)throw Error(y(290,e))}return e}function jo(e,a){throw e=Object.prototype.toString.call(a),Error(y(31,e==="[object Object]"?"object with keys {"+Object.keys(a).join(", ")+"}":e))}function Xd(e){var a=e._init;return a(e._payload)}function xf(e){function a(c,i){if(e){var p=c.deletions;p===null?(c.deletions=[i],c.flags|=16):p.push(i)}}function t(c,i){if(!e)return null;for(;i!==null;)a(c,i),i=i.sibling;return null}function r(c,i){for(c=new Map;i!==null;)i.key!==null?c.set(i.key,i):c.set(i.index,i),i=i.sibling;return c}function o(c,i){return c=Pa(c,i),c.index=0,c.sibling=null,c}function l(c,i,p){return c.index=p,e?(p=c.alternate,p!==null?(p=p.index,p<i?(c.flags|=2,i):p):(c.flags|=2,i)):(c.flags|=1048576,i)}function u(c){return e&&c.alternate===null&&(c.flags|=2),c}function n(c,i,p,L){return i===null||i.tag!==6?(i=Ru(p,c.mode,L),i.return=c,i):(i=o(i,p),i.return=c,i)}function s(c,i,p,L){var P=p.type;return P===nt?g(c,i,p.props.children,L,p.key):i!==null&&(i.elementType===P||typeof P=="object"&&P!==null&&P.$$typeof===pa&&Xd(P)===i.type)?(L=o(i,p.props),L.ref=sr(c,i,p),L.return=c,L):(L=ul(p.type,p.key,p.props,null,c.mode,L),L.ref=sr(c,i,p),L.return=c,L)}function f(c,i,p,L){return i===null||i.tag!==4||i.stateNode.containerInfo!==p.containerInfo||i.stateNode.implementation!==p.implementation?(i=zu(p,c.mode,L),i.return=c,i):(i=o(i,p.children||[]),i.return=c,i)}function g(c,i,p,L,P){return i===null||i.tag!==7?(i=Ga(p,c.mode,L,P),i.return=c,i):(i=o(i,p),i.return=c,i)}function x(c,i,p){if(typeof i=="string"&&i!==""||typeof i=="number")return i=Ru(""+i,c.mode,p),i.return=c,i;if(typeof i=="object"&&i!==null){switch(i.$$typeof){case To:return p=ul(i.type,i.key,i.props,null,c.mode,p),p.ref=sr(c,null,i),p.return=c,p;case ut:return i=zu(i,c.mode,p),i.return=c,i;case pa:var L=i._init;return x(c,L(i._payload),p)}if(pr(i)||or(i))return i=Ga(i,c.mode,p,null),i.return=c,i;jo(c,i)}return null}function h(c,i,p,L){var P=i!==null?i.key:null;if(typeof p=="string"&&p!==""||typeof p=="number")return P!==null?null:n(c,i,""+p,L);if(typeof p=="object"&&p!==null){switch(p.$$typeof){case To:return p.key===P?s(c,i,p,L):null;case ut:return p.key===P?f(c,i,p,L):null;case pa:return P=p._init,h(c,i,P(p._payload),L)}if(pr(p)||or(p))return P!==null?null:g(c,i,p,L,null);jo(c,p)}return null}function C(c,i,p,L,P){if(typeof L=="string"&&L!==""||typeof L=="number")return c=c.get(p)||null,n(i,c,""+L,P);if(typeof L=="object"&&L!==null){switch(L.$$typeof){case To:return c=c.get(L.key===null?p:L.key)||null,s(i,c,L,P);case ut:return c=c.get(L.key===null?p:L.key)||null,f(i,c,L,P);case pa:var M=L._init;return C(c,i,p,M(L._payload),P)}if(pr(L)||or(L))return c=c.get(p)||null,g(i,c,L,P,null);jo(i,L)}return null}function I(c,i,p,L){for(var P=null,M=null,D=i,F=i=0,Y=null;D!==null&&F<p.length;F++){D.index>F?(Y=D,D=null):Y=D.sibling;var T=h(c,D,p[F],L);if(T===null){D===null&&(D=Y);break}e&&D&&T.alternate===null&&a(c,D),i=l(T,i,F),M===null?P=T:M.sibling=T,M=T,D=Y}if(F===p.length)return t(c,D),V&&Ha(c,F),P;if(D===null){for(;F<p.length;F++)D=x(c,p[F],L),D!==null&&(i=l(D,i,F),M===null?P=D:M.sibling=D,M=D);return V&&Ha(c,F),P}for(D=r(c,D);F<p.length;F++)Y=C(D,c,F,p[F],L),Y!==null&&(e&&Y.alternate!==null&&D.delete(Y.key===null?F:Y.key),i=l(Y,i,F),M===null?P=Y:M.sibling=Y,M=Y);return e&&D.forEach(function(ue){return a(c,ue)}),V&&Ha(c,F),P}function S(c,i,p,L){var P=or(p);if(typeof P!="function")throw Error(y(150));if(p=P.call(p),p==null)throw Error(y(151));for(var M=P=null,D=i,F=i=0,Y=null,T=p.next();D!==null&&!T.done;F++,T=p.next()){D.index>F?(Y=D,D=null):Y=D.sibling;var ue=h(c,D,T.value,L);if(ue===null){D===null&&(D=Y);break}e&&D&&ue.alternate===null&&a(c,D),i=l(ue,i,F),M===null?P=ue:M.sibling=ue,M=ue,D=Y}if(T.done)return t(c,D),V&&Ha(c,F),P;if(D===null){for(;!T.done;F++,T=p.next())T=x(c,T.value,L),T!==null&&(i=l(T,i,F),M===null?P=T:M.sibling=T,M=T);return V&&Ha(c,F),P}for(D=r(c,D);!T.done;F++,T=p.next())T=C(D,c,F,T.value,L),T!==null&&(e&&T.alternate!==null&&D.delete(T.key===null?F:T.key),i=l(T,i,F),M===null?P=T:M.sibling=T,M=T);return e&&D.forEach(function(at){return a(c,at)}),V&&Ha(c,F),P}function R(c,i,p,L){if(typeof p=="object"&&p!==null&&p.type===nt&&p.key===null&&(p=p.props.children),typeof p=="object"&&p!==null){switch(p.$$typeof){case To:e:{for(var P=p.key,M=i;M!==null;){if(M.key===P){if(P=p.type,P===nt){if(M.tag===7){t(c,M.sibling),i=o(M,p.props.children),i.return=c,c=i;break e}}else if(M.elementType===P||typeof P=="object"&&P!==null&&P.$$typeof===pa&&Xd(P)===M.type){t(c,M.sibling),i=o(M,p.props),i.ref=sr(c,M,p),i.return=c,c=i;break e}t(c,M);break}else a(c,M);M=M.sibling}p.type===nt?(i=Ga(p.props.children,c.mode,L,p.key),i.return=c,c=i):(L=ul(p.type,p.key,p.props,null,c.mode,L),L.ref=sr(c,i,p),L.return=c,c=L)}return u(c);case ut:e:{for(M=p.key;i!==null;){if(i.key===M)if(i.tag===4&&i.stateNode.containerInfo===p.containerInfo&&i.stateNode.implementation===p.implementation){t(c,i.sibling),i=o(i,p.children||[]),i.return=c,c=i;break e}else{t(c,i);break}else a(c,i);i=i.sibling}i=zu(p,c.mode,L),i.return=c,c=i}return u(c);case pa:return M=p._init,R(c,i,M(p._payload),L)}if(pr(p))return I(c,i,p,L);if(or(p))return S(c,i,p,L);jo(c,p)}return typeof p=="string"&&p!==""||typeof p=="number"?(p=""+p,i!==null&&i.tag===6?(t(c,i.sibling),i=o(i,p),i.return=c,c=i):(t(c,i),i=Ru(p,c.mode,L),i.return=c,c=i),u(c)):t(c,i)}return R}var At=xf(!0),Lf=xf(!1),Il=Fa(null),vl=null,ht=null,Yn=null;function Zn(){Yn=ht=vl=null}function Qn(e){var a=Il.current;_(Il),e._currentValue=a}function pn(e,a,t){for(;e!==null;){var r=e.alternate;if((e.childLanes&a)!==a?(e.childLanes|=a,r!==null&&(r.childLanes|=a)):r!==null&&(r.childLanes&a)!==a&&(r.childLanes|=a),e===t)break;e=e.return}}function Ct(e,a){vl=e,Yn=ht=null,e=e.dependencies,e!==null&&e.firstContext!==null&&((e.lanes&a)!==0&&(xe=!0),e.firstContext=null)}function Oe(e){var a=e._currentValue;if(Yn!==e)if(e={context:e,memoizedValue:a,next:null},ht===null){if(vl===null)throw Error(y(308));ht=e,vl.dependencies={lanes:0,firstContext:e}}else ht=ht.next=e;return a}var _a=null;function $n(e){_a===null?_a=[e]:_a.push(e)}function yf(e,a,t,r){var o=a.interleaved;return o===null?(t.next=t,$n(a)):(t.next=o.next,o.next=t),a.interleaved=t,la(e,r)}function la(e,a){e.lanes|=a;var t=e.alternate;for(t!==null&&(t.lanes|=a),t=e,e=e.return;e!==null;)e.childLanes|=a,t=e.alternate,t!==null&&(t.childLanes|=a),t=e,e=e.return;return t.tag===3?t.stateNode:null}var ma=!1;function Jn(e){e.updateQueue={baseState:e.memoizedState,firstBaseUpdate:null,lastBaseUpdate:null,shared:{pending:null,interleaved:null,lanes:0},effects:null}}function If(e,a){e=e.updateQueue,a.updateQueue===e&&(a.updateQueue={baseState:e.baseState,firstBaseUpdate:e.firstBaseUpdate,lastBaseUpdate:e.lastBaseUpdate,shared:e.shared,effects:e.effects})}function ta(e,a){return{eventTime:e,lane:a,tag:0,payload:null,callback:null,next:null}}function Sa(e,a,t){var r=e.updateQueue;if(r===null)return null;if(r=r.shared,(E&2)!==0){var o=r.pending;return o===null?a.next=a:(a.next=o.next,o.next=a),r.pending=a,la(e,t)}return o=r.interleaved,o===null?(a.next=a,$n(r)):(a.next=o.next,o.next=a),r.interleaved=a,la(e,t)}function el(e,a,t){if(a=a.updateQueue,a!==null&&(a=a.shared,(t&4194240)!==0)){var r=a.lanes;r&=e.pendingLanes,t|=r,a.lanes=t,qn(e,t)}}function jd(e,a){var t=e.updateQueue,r=e.alternate;if(r!==null&&(r=r.updateQueue,t===r)){var o=null,l=null;if(t=t.firstBaseUpdate,t!==null){do{var u={eventTime:t.eventTime,lane:t.lane,tag:t.tag,payload:t.payload,callback:t.callback,next:null};l===null?o=l=u:l=l.next=u,t=t.next}while(t!==null);l===null?o=l=a:l=l.next=a}else o=l=a;t={baseState:r.baseState,firstBaseUpdate:o,lastBaseUpdate:l,shared:r.shared,effects:r.effects},e.updateQueue=t;return}e=t.lastBaseUpdate,e===null?t.firstBaseUpdate=a:e.next=a,t.lastBaseUpdate=a}function Cl(e,a,t,r){var o=e.updateQueue;ma=!1;var l=o.firstBaseUpdate,u=o.lastBaseUpdate,n=o.shared.pending;if(n!==null){o.shared.pending=null;var s=n,f=s.next;s.next=null,u===null?l=f:u.next=f,u=s;var g=e.alternate;g!==null&&(g=g.updateQueue,n=g.lastBaseUpdate,n!==u&&(n===null?g.firstBaseUpdate=f:n.next=f,g.lastBaseUpdate=s))}if(l!==null){var x=o.baseState;u=0,g=f=s=null,n=l;do{var h=n.lane,C=n.eventTime;if((r&h)===h){g!==null&&(g=g.next={eventTime:C,lane:0,tag:n.tag,payload:n.payload,callback:n.callback,next:null});e:{var I=e,S=n;switch(h=a,C=t,S.tag){case 1:if(I=S.payload,typeof I=="function"){x=I.call(C,x,h);break e}x=I;break e;case 3:I.flags=I.flags&-65537|128;case 0:if(I=S.payload,h=typeof I=="function"?I.call(C,x,h):I,h==null)break e;x=j({},x,h);break e;case 2:ma=!0}}n.callback!==null&&n.lane!==0&&(e.flags|=64,h=o.effects,h===null?o.effects=[n]:h.push(n))}else C={eventTime:C,lane:h,tag:n.tag,payload:n.payload,callback:n.callback,next:null},g===null?(f=g=C,s=x):g=g.next=C,u|=h;if(n=n.next,n===null){if(n=o.shared.pending,n===null)break;h=n,n=h.next,h.next=null,o.lastBaseUpdate=h,o.shared.pending=null}}while(!0);if(g===null&&(s=x),o.baseState=s,o.firstBaseUpdate=f,o.lastBaseUpdate=g,a=o.shared.interleaved,a!==null){o=a;do u|=o.lane,o=o.next;while(o!==a)}else l===null&&(o.shared.lanes=0);Ya|=u,e.lanes=u,e.memoizedState=x}}function Kd(e,a,t){if(e=a.effects,a.effects=null,e!==null)for(a=0;a<e.length;a++){var r=e[a],o=r.callback;if(o!==null){if(r.callback=null,r=t,typeof o!="function")throw Error(y(191,o));o.call(r)}}}var Gr={},Ze=Fa(Gr),zr=Fa(Gr),br=Fa(Gr);function Va(e){if(e===Gr)throw Error(y(174));return e}function es(e,a){switch(U(br,a),U(zr,e),U(Ze,Gr),e=a.nodeType,e){case 9:case 11:a=(a=a.documentElement)?a.namespaceURI:Xu(null,"");break;default:e=e===8?a.parentNode:a,a=e.namespaceURI||null,e=e.tagName,a=Xu(a,e)}_(Ze),U(Ze,a)}function Mt(){_(Ze),_(zr),_(br)}function vf(e){Va(br.current);var a=Va(Ze.current),t=Xu(a,e.type);a!==t&&(U(zr,e),U(Ze,t))}function as(e){zr.current===e&&(_(Ze),_(zr))}var G=Fa(0);function Sl(e){for(var a=e;a!==null;){if(a.tag===13){var t=a.memoizedState;if(t!==null&&(t=t.dehydrated,t===null||t.data==="$?"||t.data==="$!"))return a}else if(a.tag===19&&a.memoizedProps.revealOrder!==void 0){if((a.flags&128)!==0)return a}else if(a.child!==null){a.child.return=a,a=a.child;continue}if(a===e)break;for(;a.sibling===null;){if(a.return===null||a.return===e)return null;a=a.return}a.sibling.return=a.return,a=a.sibling}return null}var Du=[];function ts(){for(var e=0;e<Du.length;e++)Du[e]._workInProgressVersionPrimary=null;Du.length=0}var al=na.ReactCurrentDispatcher,Fu=na.ReactCurrentBatchConfig,Ka=0,X=null,$=null,ee=null,wl=!1,vr=!1,qr=0,Tm=0;function se(){throw Error(y(321))}function rs(e,a){if(a===null)return!1;for(var t=0;t<a.length&&t<e.length;t++)if(!Ve(e[t],a[t]))return!1;return!0}function os(e,a,t,r,o,l){if(Ka=l,X=a,a.memoizedState=null,a.updateQueue=null,a.lanes=0,al.current=e===null||e.memoizedState===null?zm:bm,e=t(r,o),vr){l=0;do{if(vr=!1,qr=0,25<=l)throw Error(y(301));l+=1,ee=$=null,a.updateQueue=null,al.current=qm,e=t(r,o)}while(vr)}if(al.current=kl,a=$!==null&&$.next!==null,Ka=0,ee=$=X=null,wl=!1,a)throw Error(y(300));return e}function ls(){var e=qr!==0;return qr=0,e}function je(){var e={memoizedState:null,baseState:null,baseQueue:null,queue:null,next:null};return ee===null?X.memoizedState=ee=e:ee=ee.next=e,ee}function Ee(){if($===null){var e=X.alternate;e=e!==null?e.memoizedState:null}else e=$.next;var a=ee===null?X.memoizedState:ee.next;if(a!==null)ee=a,$=e;else{if(e===null)throw Error(y(310));$=e,e={memoizedState:$.memoizedState,baseState:$.baseState,baseQueue:$.baseQueue,queue:$.queue,next:null},ee===null?X.memoizedState=ee=e:ee=ee.next=e}return ee}function Hr(e,a){return typeof a=="function"?a(e):a}function Bu(e){var a=Ee(),t=a.queue;if(t===null)throw Error(y(311));t.lastRenderedReducer=e;var r=$,o=r.baseQueue,l=t.pending;if(l!==null){if(o!==null){var u=o.next;o.next=l.next,l.next=u}r.baseQueue=o=l,t.pending=null}if(o!==null){l=o.next,r=r.baseState;var n=u=null,s=null,f=l;do{var g=f.lane;if((Ka&g)===g)s!==null&&(s=s.next={lane:0,action:f.action,hasEagerState:f.hasEagerState,eagerState:f.eagerState,next:null}),r=f.hasEagerState?f.eagerState:e(r,f.action);else{var x={lane:g,action:f.action,hasEagerState:f.hasEagerState,eagerState:f.eagerState,next:null};s===null?(n=s=x,u=r):s=s.next=x,X.lanes|=g,Ya|=g}f=f.next}while(f!==null&&f!==l);s===null?u=r:s.next=n,Ve(r,a.memoizedState)||(xe=!0),a.memoizedState=r,a.baseState=u,a.baseQueue=s,t.lastRenderedState=r}if(e=t.interleaved,e!==null){o=e;do l=o.lane,X.lanes|=l,Ya|=l,o=o.next;while(o!==e)}else o===null&&(t.lanes=0);return[a.memoizedState,t.dispatch]}function Tu(e){var a=Ee(),t=a.queue;if(t===null)throw Error(y(311));t.lastRenderedReducer=e;var r=t.dispatch,o=t.pending,l=a.memoizedState;if(o!==null){t.pending=null;var u=o=o.next;do l=e(l,u.action),u=u.next;while(u!==o);Ve(l,a.memoizedState)||(xe=!0),a.memoizedState=l,a.baseQueue===null&&(a.baseState=l),t.lastRenderedState=l}return[l,r]}function Cf(){}function Sf(e,a){var t=X,r=Ee(),o=a(),l=!Ve(r.memoizedState,o);if(l&&(r.memoizedState=o,xe=!0),r=r.queue,us(Pf.bind(null,t,r,e),[e]),r.getSnapshot!==a||l||ee!==null&&ee.memoizedState.tag&1){if(t.flags|=2048,Ur(9,kf.bind(null,t,r,o,a),void 0,null),ae===null)throw Error(y(349));(Ka&30)!==0||wf(t,a,o)}return o}function wf(e,a,t){e.flags|=16384,e={getSnapshot:a,value:t},a=X.updateQueue,a===null?(a={lastEffect:null,stores:null},X.updateQueue=a,a.stores=[e]):(t=a.stores,t===null?a.stores=[e]:t.push(e))}function kf(e,a,t,r){a.value=t,a.getSnapshot=r,Af(a)&&Mf(e)}function Pf(e,a,t){return t(function(){Af(a)&&Mf(e)})}function Af(e){var a=e.getSnapshot;e=e.value;try{var t=a();return!Ve(e,t)}catch{return!0}}function Mf(e){var a=la(e,1);a!==null&&_e(a,e,1,-1)}function Yd(e){var a=je();return typeof e=="function"&&(e=e()),a.memoizedState=a.baseState=e,e={pending:null,interleaved:null,lanes:0,dispatch:null,lastRenderedReducer:Hr,lastRenderedState:e},a.queue=e,e=e.dispatch=Rm.bind(null,X,e),[a.memoizedState,e]}function Ur(e,a,t,r){return e={tag:e,create:a,destroy:t,deps:r,next:null},a=X.updateQueue,a===null?(a={lastEffect:null,stores:null},X.updateQueue=a,a.lastEffect=e.next=e):(t=a.lastEffect,t===null?a.lastEffect=e.next=e:(r=t.next,t.next=e,e.next=r,a.lastEffect=e)),e}function Df(){return Ee().memoizedState}function tl(e,a,t,r){var o=je();X.flags|=e,o.memoizedState=Ur(1|a,t,void 0,r===void 0?null:r)}function bl(e,a,t,r){var o=Ee();r=r===void 0?null:r;var l=void 0;if($!==null){var u=$.memoizedState;if(l=u.destroy,r!==null&&rs(r,u.deps)){o.memoizedState=Ur(a,t,l,r);return}}X.flags|=e,o.memoizedState=Ur(1|a,t,l,r)}function Zd(e,a){return tl(8390656,8,e,a)}function us(e,a){return bl(2048,8,e,a)}function Ff(e,a){return bl(4,2,e,a)}function Bf(e,a){return bl(4,4,e,a)}function Tf(e,a){if(typeof a=="function")return e=e(),a(e),function(){a(null)};if(a!=null)return e=e(),a.current=e,function(){a.current=null}}function Of(e,a,t){return t=t!=null?t.concat([e]):null,bl(4,4,Tf.bind(null,a,e),t)}function ns(){}function Ef(e,a){var t=Ee();a=a===void 0?null:a;var r=t.memoizedState;return r!==null&&a!==null&&rs(a,r[1])?r[0]:(t.memoizedState=[e,a],e)}function Rf(e,a){var t=Ee();a=a===void 0?null:a;var r=t.memoizedState;return r!==null&&a!==null&&rs(a,r[1])?r[0]:(e=e(),t.memoizedState=[e,a],e)}function zf(e,a,t){return(Ka&21)===0?(e.baseState&&(e.baseState=!1,xe=!0),e.memoizedState=t):(Ve(t,a)||(t=Ui(),X.lanes|=t,Ya|=t,e.baseState=!0),a)}function Om(e,a){var t=b;b=t!==0&&4>t?t:4,e(!0);var r=Fu.transition;Fu.transition={};try{e(!1),a()}finally{b=t,Fu.transition=r}}function bf(){return Ee().memoizedState}function Em(e,a,t){var r=ka(e);if(t={lane:r,action:t,hasEagerState:!1,eagerState:null,next:null},qf(e))Hf(a,t);else if(t=yf(e,a,t,r),t!==null){var o=me();_e(t,e,r,o),Uf(t,a,r)}}function Rm(e,a,t){var r=ka(e),o={lane:r,action:t,hasEagerState:!1,eagerState:null,next:null};if(qf(e))Hf(a,o);else{var l=e.alternate;if(e.lanes===0&&(l===null||l.lanes===0)&&(l=a.lastRenderedReducer,l!==null))try{var u=a.lastRenderedState,n=l(u,t);if(o.hasEagerState=!0,o.eagerState=n,Ve(n,u)){var s=a.interleaved;s===null?(o.next=o,$n(a)):(o.next=s.next,s.next=o),a.interleaved=o;return}}catch{}finally{}t=yf(e,a,o,r),t!==null&&(o=me(),_e(t,e,r,o),Uf(t,a,r))}}function qf(e){var a=e.alternate;return e===X||a!==null&&a===X}function Hf(e,a){vr=wl=!0;var t=e.pending;t===null?a.next=a:(a.next=t.next,t.next=a),e.pending=a}function Uf(e,a,t){if((t&4194240)!==0){var r=a.lanes;r&=e.pendingLanes,t|=r,a.lanes=t,qn(e,t)}}var kl={readContext:Oe,useCallback:se,useContext:se,useEffect:se,useImperativeHandle:se,useInsertionEffect:se,useLayoutEffect:se,useMemo:se,useReducer:se,useRef:se,useState:se,useDebugValue:se,useDeferredValue:se,useTransition:se,useMutableSource:se,useSyncExternalStore:se,useId:se,unstable_isNewReconciler:!1},zm={readContext:Oe,useCallback:function(e,a){return je().memoizedState=[e,a===void 0?null:a],e},useContext:Oe,useEffect:Zd,useImperativeHandle:function(e,a,t){return t=t!=null?t.concat([e]):null,tl(4194308,4,Tf.bind(null,a,e),t)},useLayoutEffect:function(e,a){return tl(4194308,4,e,a)},useInsertionEffect:function(e,a){return tl(4,2,e,a)},useMemo:function(e,a){var t=je();return a=a===void 0?null:a,e=e(),t.memoizedState=[e,a],e},useReducer:function(e,a,t){var r=je();return a=t!==void 0?t(a):a,r.memoizedState=r.baseState=a,e={pending:null,interleaved:null,lanes:0,dispatch:null,lastRenderedReducer:e,lastRenderedState:a},r.queue=e,e=e.dispatch=Em.bind(null,X,e),[r.memoizedState,e]},useRef:function(e){var a=je();return e={current:e},a.memoizedState=e},useState:Yd,useDebugValue:ns,useDeferredValue:function(e){return je().memoizedState=e},useTransition:function(){var e=Yd(!1),a=e[0];return e=Om.bind(null,e[1]),je().memoizedState=e,[a,e]},useMutableSource:function(){},useSyncExternalStore:function(e,a,t){var r=X,o=je();if(V){if(t===void 0)throw Error(y(407));t=t()}else{if(t=a(),ae===null)throw Error(y(349));(Ka&30)!==0||wf(r,a,t)}o.memoizedState=t;var l={value:t,getSnapshot:a};return o.queue=l,Zd(Pf.bind(null,r,l,e),[e]),r.flags|=2048,Ur(9,kf.bind(null,r,l,t,a),void 0,null),t},useId:function(){var e=je(),a=ae.identifierPrefix;if(V){var t=aa,r=ea;t=(r&~(1<<32-Ne(r)-1)).toString(32)+t,a=":"+a+"R"+t,t=qr++,0<t&&(a+="H"+t.toString(32)),a+=":"}else t=Tm++,a=":"+a+"r"+t.toString(32)+":";return e.memoizedState=a},unstable_isNewReconciler:!1},bm={readContext:Oe,useCallback:Ef,useContext:Oe,useEffect:us,useImperativeHandle:Of,useInsertionEffect:Ff,useLayoutEffect:Bf,useMemo:Rf,useReducer:Bu,useRef:Df,useState:function(){return Bu(Hr)},useDebugValue:ns,useDeferredValue:function(e){var a=Ee();return zf(a,$.memoizedState,e)},useTransition:function(){var e=Bu(Hr)[0],a=Ee().memoizedState;return[e,a]},useMutableSource:Cf,useSyncExternalStore:Sf,useId:bf,unstable_isNewReconciler:!1},qm={readContext:Oe,useCallback:Ef,useContext:Oe,useEffect:us,useImperativeHandle:Of,useInsertionEffect:Ff,useLayoutEffect:Bf,useMemo:Rf,useReducer:Tu,useRef:Df,useState:function(){return Tu(Hr)},useDebugValue:ns,useDeferredValue:function(e){var a=Ee();return $===null?a.memoizedState=e:zf(a,$.memoizedState,e)},useTransition:function(){var e=Tu(Hr)[0],a=Ee().memoizedState;return[e,a]},useMutableSource:Cf,useSyncExternalStore:Sf,useId:bf,unstable_isNewReconciler:!1};function qe(e,a){if(e&&e.defaultProps){a=j({},a),e=e.defaultProps;for(var t in e)a[t]===void 0&&(a[t]=e[t]);return a}return a}function mn(e,a,t,r){a=e.memoizedState,t=t(r,a),t=t==null?a:j({},a,t),e.memoizedState=t,e.lanes===0&&(e.updateQueue.baseState=t)}var ql={isMounted:function(e){return(e=e._reactInternals)?$a(e)===e:!1},enqueueSetState:function(e,a,t){e=e._reactInternals;var r=me(),o=ka(e),l=ta(r,o);l.payload=a,t!=null&&(l.callback=t),a=Sa(e,l,o),a!==null&&(_e(a,e,o,r),el(a,e,o))},enqueueReplaceState:function(e,a,t){e=e._reactInternals;var r=me(),o=ka(e),l=ta(r,o);l.tag=1,l.payload=a,t!=null&&(l.callback=t),a=Sa(e,l,o),a!==null&&(_e(a,e,o,r),el(a,e,o))},enqueueForceUpdate:function(e,a){e=e._reactInternals;var t=me(),r=ka(e),o=ta(t,r);o.tag=2,a!=null&&(o.callback=a),a=Sa(e,o,r),a!==null&&(_e(a,e,r,t),el(a,e,r))}};function Qd(e,a,t,r,o,l,u){return e=e.stateNode,typeof e.shouldComponentUpdate=="function"?e.shouldComponentUpdate(r,l,u):a.prototype&&a.prototype.isPureReactComponent?!Tr(t,r)||!Tr(o,l):!0}function Nf(e,a,t){var r=!1,o=Ma,l=a.contextType;return typeof l=="object"&&l!==null?l=Oe(l):(o=ye(a)?Xa:fe.current,r=a.contextTypes,l=(r=r!=null)?kt(e,o):Ma),a=new a(t,l),e.memoizedState=a.state!==null&&a.state!==void 0?a.state:null,a.updater=ql,e.stateNode=a,a._reactInternals=e,r&&(e=e.stateNode,e.__reactInternalMemoizedUnmaskedChildContext=o,e.__reactInternalMemoizedMaskedChildContext=l),a}function $d(e,a,t,r){e=a.state,typeof a.componentWillReceiveProps=="function"&&a.componentWillReceiveProps(t,r),typeof a.UNSAFE_componentWillReceiveProps=="function"&&a.UNSAFE_componentWillReceiveProps(t,r),a.state!==e&&ql.enqueueReplaceState(a,a.state,null)}function hn(e,a,t,r){var o=e.stateNode;o.props=t,o.state=e.memoizedState,o.refs={},Jn(e);var l=a.contextType;typeof l=="object"&&l!==null?o.context=Oe(l):(l=ye(a)?Xa:fe.current,o.context=kt(e,l)),o.state=e.memoizedState,l=a.getDerivedStateFromProps,typeof l=="function"&&(mn(e,a,l,t),o.state=e.memoizedState),typeof a.getDerivedStateFromProps=="function"||typeof o.getSnapshotBeforeUpdate=="function"||typeof o.UNSAFE_componentWillMount!="function"&&typeof o.componentWillMount!="function"||(a=o.state,typeof o.componentWillMount=="function"&&o.componentWillMount(),typeof o.UNSAFE_componentWillMount=="function"&&o.UNSAFE_componentWillMount(),a!==o.state&&ql.enqueueReplaceState(o,o.state,null),Cl(e,t,o,r),o.state=e.memoizedState),typeof o.componentDidMount=="function"&&(e.flags|=4194308)}function Dt(e,a){try{var t="",r=a;do t+=mp(r),r=r.return;while(r);var o=t}catch(l){o=`
Error generating stack: `+l.message+`
`+l.stack}return{value:e,source:a,stack:o,digest:null}}function Ou(e,a,t){return{value:e,source:null,stack:t??null,digest:a??null}}function gn(e,a){try{console.error(a.value)}catch(t){setTimeout(function(){throw t})}}var Hm=typeof WeakMap=="function"?WeakMap:Map;function _f(e,a,t){t=ta(-1,t),t.tag=3,t.payload={element:null};var r=a.value;return t.callback=function(){Al||(Al=!0,Pn=r),gn(e,a)},t}function Vf(e,a,t){t=ta(-1,t),t.tag=3;var r=e.type.getDerivedStateFromError;if(typeof r=="function"){var o=a.value;t.payload=function(){return r(o)},t.callback=function(){gn(e,a)}}var l=e.stateNode;return l!==null&&typeof l.componentDidCatch=="function"&&(t.callback=function(){gn(e,a),typeof r!="function"&&(wa===null?wa=new Set([this]):wa.add(this));var u=a.stack;this.componentDidCatch(a.value,{componentStack:u!==null?u:""})}),t}function Jd(e,a,t){var r=e.pingCache;if(r===null){r=e.pingCache=new Hm;var o=new Set;r.set(a,o)}else o=r.get(a),o===void 0&&(o=new Set,r.set(a,o));o.has(t)||(o.add(t),e=Jm.bind(null,e,a,t),a.then(e,e))}function ei(e){do{var a;if((a=e.tag===13)&&(a=e.memoizedState,a=a!==null?a.dehydrated!==null:!0),a)return e;e=e.return}while(e!==null);return null}function ai(e,a,t,r,o){return(e.mode&1)===0?(e===a?e.flags|=65536:(e.flags|=128,t.flags|=131072,t.flags&=-52805,t.tag===1&&(t.alternate===null?t.tag=17:(a=ta(-1,1),a.tag=2,Sa(t,a,1))),t.lanes|=1),e):(e.flags|=65536,e.lanes=o,e)}var Um=na.ReactCurrentOwner,xe=!1;function pe(e,a,t,r){a.child=e===null?Lf(a,null,t,r):At(a,e.child,t,r)}function ti(e,a,t,r,o){t=t.render;var l=a.ref;return Ct(a,o),r=os(e,a,t,r,l,o),t=ls(),e!==null&&!xe?(a.updateQueue=e.updateQueue,a.flags&=-2053,e.lanes&=~o,ua(e,a,o)):(V&&t&&Xn(a),a.flags|=1,pe(e,a,r,o),a.child)}function ri(e,a,t,r,o){if(e===null){var l=t.type;return typeof l=="function"&&!hs(l)&&l.defaultProps===void 0&&t.compare===null&&t.defaultProps===void 0?(a.tag=15,a.type=l,Wf(e,a,l,r,o)):(e=ul(t.type,null,r,a,a.mode,o),e.ref=a.ref,e.return=a,a.child=e)}if(l=e.child,(e.lanes&o)===0){var u=l.memoizedProps;if(t=t.compare,t=t!==null?t:Tr,t(u,r)&&e.ref===a.ref)return ua(e,a,o)}return a.flags|=1,e=Pa(l,r),e.ref=a.ref,e.return=a,a.child=e}function Wf(e,a,t,r,o){if(e!==null){var l=e.memoizedProps;if(Tr(l,r)&&e.ref===a.ref)if(xe=!1,a.pendingProps=r=l,(e.lanes&o)!==0)(e.flags&131072)!==0&&(xe=!0);else return a.lanes=e.lanes,ua(e,a,o)}return xn(e,a,t,r,o)}function Gf(e,a,t){var r=a.pendingProps,o=r.children,l=e!==null?e.memoizedState:null;if(r.mode==="hidden")if((a.mode&1)===0)a.memoizedState={baseLanes:0,cachePool:null,transitions:null},U(xt,Ce),Ce|=t;else{if((t&1073741824)===0)return e=l!==null?l.baseLanes|t:t,a.lanes=a.childLanes=1073741824,a.memoizedState={baseLanes:e,cachePool:null,transitions:null},a.updateQueue=null,U(xt,Ce),Ce|=e,null;a.memoizedState={baseLanes:0,cachePool:null,transitions:null},r=l!==null?l.baseLanes:t,U(xt,Ce),Ce|=r}else l!==null?(r=l.baseLanes|t,a.memoizedState=null):r=t,U(xt,Ce),Ce|=r;return pe(e,a,o,t),a.child}function Xf(e,a){var t=a.ref;(e===null&&t!==null||e!==null&&e.ref!==t)&&(a.flags|=512,a.flags|=2097152)}function xn(e,a,t,r,o){var l=ye(t)?Xa:fe.current;return l=kt(a,l),Ct(a,o),t=os(e,a,t,r,l,o),r=ls(),e!==null&&!xe?(a.updateQueue=e.updateQueue,a.flags&=-2053,e.lanes&=~o,ua(e,a,o)):(V&&r&&Xn(a),a.flags|=1,pe(e,a,t,o),a.child)}function oi(e,a,t,r,o){if(ye(t)){var l=!0;xl(a)}else l=!1;if(Ct(a,o),a.stateNode===null)rl(e,a),Nf(a,t,r),hn(a,t,r,o),r=!0;else if(e===null){var u=a.stateNode,n=a.memoizedProps;u.props=n;var s=u.context,f=t.contextType;typeof f=="object"&&f!==null?f=Oe(f):(f=ye(t)?Xa:fe.current,f=kt(a,f));var g=t.getDerivedStateFromProps,x=typeof g=="function"||typeof u.getSnapshotBeforeUpdate=="function";x||typeof u.UNSAFE_componentWillReceiveProps!="function"&&typeof u.componentWillReceiveProps!="function"||(n!==r||s!==f)&&$d(a,u,r,f),ma=!1;var h=a.memoizedState;u.state=h,Cl(a,r,u,o),s=a.memoizedState,n!==r||h!==s||Le.current||ma?(typeof g=="function"&&(mn(a,t,g,r),s=a.memoizedState),(n=ma||Qd(a,t,n,r,h,s,f))?(x||typeof u.UNSAFE_componentWillMount!="function"&&typeof u.componentWillMount!="function"||(typeof u.componentWillMount=="function"&&u.componentWillMount(),typeof u.UNSAFE_componentWillMount=="function"&&u.UNSAFE_componentWillMount()),typeof u.componentDidMount=="function"&&(a.flags|=4194308)):(typeof u.componentDidMount=="function"&&(a.flags|=4194308),a.memoizedProps=r,a.memoizedState=s),u.props=r,u.state=s,u.context=f,r=n):(typeof u.componentDidMount=="function"&&(a.flags|=4194308),r=!1)}else{u=a.stateNode,If(e,a),n=a.memoizedProps,f=a.type===a.elementType?n:qe(a.type,n),u.props=f,x=a.pendingProps,h=u.context,s=t.contextType,typeof s=="object"&&s!==null?s=Oe(s):(s=ye(t)?Xa:fe.current,s=kt(a,s));var C=t.getDerivedStateFromProps;(g=typeof C=="function"||typeof u.getSnapshotBeforeUpdate=="function")||typeof u.UNSAFE_componentWillReceiveProps!="function"&&typeof u.componentWillReceiveProps!="function"||(n!==x||h!==s)&&$d(a,u,r,s),ma=!1,h=a.memoizedState,u.state=h,Cl(a,r,u,o);var I=a.memoizedState;n!==x||h!==I||Le.current||ma?(typeof C=="function"&&(mn(a,t,C,r),I=a.memoizedState),(f=ma||Qd(a,t,f,r,h,I,s)||!1)?(g||typeof u.UNSAFE_componentWillUpdate!="function"&&typeof u.componentWillUpdate!="function"||(typeof u.componentWillUpdate=="function"&&u.componentWillUpdate(r,I,s),typeof u.UNSAFE_componentWillUpdate=="function"&&u.UNSAFE_componentWillUpdate(r,I,s)),typeof u.componentDidUpdate=="function"&&(a.flags|=4),typeof u.getSnapshotBeforeUpdate=="function"&&(a.flags|=1024)):(typeof u.componentDidUpdate!="function"||n===e.memoizedProps&&h===e.memoizedState||(a.flags|=4),typeof u.getSnapshotBeforeUpdate!="function"||n===e.memoizedProps&&h===e.memoizedState||(a.flags|=1024),a.memoizedProps=r,a.memoizedState=I),u.props=r,u.state=I,u.context=s,r=f):(typeof u.componentDidUpdate!="function"||n===e.memoizedProps&&h===e.memoizedState||(a.flags|=4),typeof u.getSnapshotBeforeUpdate!="function"||n===e.memoizedProps&&h===e.memoizedState||(a.flags|=1024),r=!1)}return Ln(e,a,t,r,l,o)}function Ln(e,a,t,r,o,l){Xf(e,a);var u=(a.flags&128)!==0;if(!r&&!u)return o&&Vd(a,t,!1),ua(e,a,l);r=a.stateNode,Um.current=a;var n=u&&typeof t.getDerivedStateFromError!="function"?null:r.render();return a.flags|=1,e!==null&&u?(a.child=At(a,e.child,null,l),a.child=At(a,null,n,l)):pe(e,a,n,l),a.memoizedState=r.state,o&&Vd(a,t,!0),a.child}function jf(e){var a=e.stateNode;a.pendingContext?_d(e,a.pendingContext,a.pendingContext!==a.context):a.context&&_d(e,a.context,!1),es(e,a.containerInfo)}function li(e,a,t,r,o){return Pt(),Kn(o),a.flags|=256,pe(e,a,t,r),a.child}var yn={dehydrated:null,treeContext:null,retryLane:0};function In(e){return{baseLanes:e,cachePool:null,transitions:null}}function Kf(e,a,t){var r=a.pendingProps,o=G.current,l=!1,u=(a.flags&128)!==0,n;if((n=u)||(n=e!==null&&e.memoizedState===null?!1:(o&2)!==0),n?(l=!0,a.flags&=-129):(e===null||e.memoizedState!==null)&&(o|=1),U(G,o&1),e===null)return cn(a),e=a.memoizedState,e!==null&&(e=e.dehydrated,e!==null)?((a.mode&1)===0?a.lanes=1:e.data==="$!"?a.lanes=8:a.lanes=1073741824,null):(u=r.children,e=r.fallback,l?(r=a.mode,l=a.child,u={mode:"hidden",children:u},(r&1)===0&&l!==null?(l.childLanes=0,l.pendingProps=u):l=Nl(u,r,0,null),e=Ga(e,r,t,null),l.return=a,e.return=a,l.sibling=e,a.child=l,a.child.memoizedState=In(t),a.memoizedState=yn,e):ss(a,u));if(o=e.memoizedState,o!==null&&(n=o.dehydrated,n!==null))return Nm(e,a,u,r,n,o,t);if(l){l=r.fallback,u=a.mode,o=e.child,n=o.sibling;var s={mode:"hidden",children:r.children};return(u&1)===0&&a.child!==o?(r=a.child,r.childLanes=0,r.pendingProps=s,a.deletions=null):(r=Pa(o,s),r.subtreeFlags=o.subtreeFlags&14680064),n!==null?l=Pa(n,l):(l=Ga(l,u,t,null),l.flags|=2),l.return=a,r.return=a,r.sibling=l,a.child=r,r=l,l=a.child,u=e.child.memoizedState,u=u===null?In(t):{baseLanes:u.baseLanes|t,cachePool:null,transitions:u.transitions},l.memoizedState=u,l.childLanes=e.childLanes&~t,a.memoizedState=yn,r}return l=e.child,e=l.sibling,r=Pa(l,{mode:"visible",children:r.children}),(a.mode&1)===0&&(r.lanes=t),r.return=a,r.sibling=null,e!==null&&(t=a.deletions,t===null?(a.deletions=[e],a.flags|=16):t.push(e)),a.child=r,a.memoizedState=null,r}function ss(e,a){return a=Nl({mode:"visible",children:a},e.mode,0,null),a.return=e,e.child=a}function Ko(e,a,t,r){return r!==null&&Kn(r),At(a,e.child,null,t),e=ss(a,a.pendingProps.children),e.flags|=2,a.memoizedState=null,e}function Nm(e,a,t,r,o,l,u){if(t)return a.flags&256?(a.flags&=-257,r=Ou(Error(y(422))),Ko(e,a,u,r)):a.memoizedState!==null?(a.child=e.child,a.flags|=128,null):(l=r.fallback,o=a.mode,r=Nl({mode:"visible",children:r.children},o,0,null),l=Ga(l,o,u,null),l.flags|=2,r.return=a,l.return=a,r.sibling=l,a.child=r,(a.mode&1)!==0&&At(a,e.child,null,u),a.child.memoizedState=In(u),a.memoizedState=yn,l);if((a.mode&1)===0)return Ko(e,a,u,null);if(o.data==="$!"){if(r=o.nextSibling&&o.nextSibling.dataset,r)var n=r.dgst;return r=n,l=Error(y(419)),r=Ou(l,r,void 0),Ko(e,a,u,r)}if(n=(u&e.childLanes)!==0,xe||n){if(r=ae,r!==null){switch(u&-u){case 4:o=2;break;case 16:o=8;break;case 64:case 128:case 256:case 512:case 1024:case 2048:case 4096:case 8192:case 16384:case 32768:case 65536:case 131072:case 262144:case 524288:case 1048576:case 2097152:case 4194304:case 8388608:case 16777216:case 33554432:case 67108864:o=32;break;case 536870912:o=268435456;break;default:o=0}o=(o&(r.suspendedLanes|u))!==0?0:o,o!==0&&o!==l.retryLane&&(l.retryLane=o,la(e,o),_e(r,e,o,-1))}return ms(),r=Ou(Error(y(421))),Ko(e,a,u,r)}return o.data==="$?"?(a.flags|=128,a.child=e.child,a=eh.bind(null,e),o._reactRetry=a,null):(e=l.treeContext,Se=Ca(o.nextSibling),we=a,V=!0,Ue=null,e!==null&&(De[Fe++]=ea,De[Fe++]=aa,De[Fe++]=ja,ea=e.id,aa=e.overflow,ja=a),a=ss(a,r.children),a.flags|=4096,a)}function ui(e,a,t){e.lanes|=a;var r=e.alternate;r!==null&&(r.lanes|=a),pn(e.return,a,t)}function Eu(e,a,t,r,o){var l=e.memoizedState;l===null?e.memoizedState={isBackwards:a,rendering:null,renderingStartTime:0,last:r,tail:t,tailMode:o}:(l.isBackwards=a,l.rendering=null,l.renderingStartTime=0,l.last=r,l.tail=t,l.tailMode=o)}function Yf(e,a,t){var r=a.pendingProps,o=r.revealOrder,l=r.tail;if(pe(e,a,r.children,t),r=G.current,(r&2)!==0)r=r&1|2,a.flags|=128;else{if(e!==null&&(e.flags&128)!==0)e:for(e=a.child;e!==null;){if(e.tag===13)e.memoizedState!==null&&ui(e,t,a);else if(e.tag===19)ui(e,t,a);else if(e.child!==null){e.child.return=e,e=e.child;continue}if(e===a)break e;for(;e.sibling===null;){if(e.return===null||e.return===a)break e;e=e.return}e.sibling.return=e.return,e=e.sibling}r&=1}if(U(G,r),(a.mode&1)===0)a.memoizedState=null;else switch(o){case"forwards":for(t=a.child,o=null;t!==null;)e=t.alternate,e!==null&&Sl(e)===null&&(o=t),t=t.sibling;t=o,t===null?(o=a.child,a.child=null):(o=t.sibling,t.sibling=null),Eu(a,!1,o,t,l);break;case"backwards":for(t=null,o=a.child,a.child=null;o!==null;){if(e=o.alternate,e!==null&&Sl(e)===null){a.child=o;break}e=o.sibling,o.sibling=t,t=o,o=e}Eu(a,!0,t,null,l);break;case"together":Eu(a,!1,null,null,void 0);break;default:a.memoizedState=null}return a.child}function rl(e,a){(a.mode&1)===0&&e!==null&&(e.alternate=null,a.alternate=null,a.flags|=2)}function ua(e,a,t){if(e!==null&&(a.dependencies=e.dependencies),Ya|=a.lanes,(t&a.childLanes)===0)return null;if(e!==null&&a.child!==e.child)throw Error(y(153));if(a.child!==null){for(e=a.child,t=Pa(e,e.pendingProps),a.child=t,t.return=a;e.sibling!==null;)e=e.sibling,t=t.sibling=Pa(e,e.pendingProps),t.return=a;t.sibling=null}return a.child}function _m(e,a,t){switch(a.tag){case 3:jf(a),Pt();break;case 5:vf(a);break;case 1:ye(a.type)&&xl(a);break;case 4:es(a,a.stateNode.containerInfo);break;case 10:var r=a.type._context,o=a.memoizedProps.value;U(Il,r._currentValue),r._currentValue=o;break;case 13:if(r=a.memoizedState,r!==null)return r.dehydrated!==null?(U(G,G.current&1),a.flags|=128,null):(t&a.child.childLanes)!==0?Kf(e,a,t):(U(G,G.current&1),e=ua(e,a,t),e!==null?e.sibling:null);U(G,G.current&1);break;case 19:if(r=(t&a.childLanes)!==0,(e.flags&128)!==0){if(r)return Yf(e,a,t);a.flags|=128}if(o=a.memoizedState,o!==null&&(o.rendering=null,o.tail=null,o.lastEffect=null),U(G,G.current),r)break;return null;case 22:case 23:return a.lanes=0,Gf(e,a,t)}return ua(e,a,t)}var Zf,vn,Qf,$f;Zf=function(e,a){for(var t=a.child;t!==null;){if(t.tag===5||t.tag===6)e.appendChild(t.stateNode);else if(t.tag!==4&&t.child!==null){t.child.return=t,t=t.child;continue}if(t===a)break;for(;t.sibling===null;){if(t.return===null||t.return===a)return;t=t.return}t.sibling.return=t.return,t=t.sibling}};vn=function(){};Qf=function(e,a,t,r){var o=e.memoizedProps;if(o!==r){e=a.stateNode,Va(Ze.current);var l=null;switch(t){case"input":o=_u(e,o),r=_u(e,r),l=[];break;case"select":o=j({},o,{value:void 0}),r=j({},r,{value:void 0}),l=[];break;case"textarea":o=Gu(e,o),r=Gu(e,r),l=[];break;default:typeof o.onClick!="function"&&typeof r.onClick=="function"&&(e.onclick=hl)}ju(t,r);var u;t=null;for(f in o)if(!r.hasOwnProperty(f)&&o.hasOwnProperty(f)&&o[f]!=null)if(f==="style"){var n=o[f];for(u in n)n.hasOwnProperty(u)&&(t||(t={}),t[u]="")}else f!=="dangerouslySetInnerHTML"&&f!=="children"&&f!=="suppressContentEditableWarning"&&f!=="suppressHydrationWarning"&&f!=="autoFocus"&&(kr.hasOwnProperty(f)?l||(l=[]):(l=l||[]).push(f,null));for(f in r){var s=r[f];if(n=o?.[f],r.hasOwnProperty(f)&&s!==n&&(s!=null||n!=null))if(f==="style")if(n){for(u in n)!n.hasOwnProperty(u)||s&&s.hasOwnProperty(u)||(t||(t={}),t[u]="");for(u in s)s.hasOwnProperty(u)&&n[u]!==s[u]&&(t||(t={}),t[u]=s[u])}else t||(l||(l=[]),l.push(f,t)),t=s;else f==="dangerouslySetInnerHTML"?(s=s?s.__html:void 0,n=n?n.__html:void 0,s!=null&&n!==s&&(l=l||[]).push(f,s)):f==="children"?typeof s!="string"&&typeof s!="number"||(l=l||[]).push(f,""+s):f!=="suppressContentEditableWarning"&&f!=="suppressHydrationWarning"&&(kr.hasOwnProperty(f)?(s!=null&&f==="onScroll"&&N("scroll",e),l||n===s||(l=[])):(l=l||[]).push(f,s))}t&&(l=l||[]).push("style",t);var f=l;(a.updateQueue=f)&&(a.flags|=4)}};$f=function(e,a,t,r){t!==r&&(a.flags|=4)};function dr(e,a){if(!V)switch(e.tailMode){case"hidden":a=e.tail;for(var t=null;a!==null;)a.alternate!==null&&(t=a),a=a.sibling;t===null?e.tail=null:t.sibling=null;break;case"collapsed":t=e.tail;for(var r=null;t!==null;)t.alternate!==null&&(r=t),t=t.sibling;r===null?a||e.tail===null?e.tail=null:e.tail.sibling=null:r.sibling=null}}function de(e){var a=e.alternate!==null&&e.alternate.child===e.child,t=0,r=0;if(a)for(var o=e.child;o!==null;)t|=o.lanes|o.childLanes,r|=o.subtreeFlags&14680064,r|=o.flags&14680064,o.return=e,o=o.sibling;else for(o=e.child;o!==null;)t|=o.lanes|o.childLanes,r|=o.subtreeFlags,r|=o.flags,o.return=e,o=o.sibling;return e.subtreeFlags|=r,e.childLanes=t,a}function Vm(e,a,t){var r=a.pendingProps;switch(jn(a),a.tag){case 2:case 16:case 15:case 0:case 11:case 7:case 8:case 12:case 9:case 14:return de(a),null;case 1:return ye(a.type)&&gl(),de(a),null;case 3:return r=a.stateNode,Mt(),_(Le),_(fe),ts(),r.pendingContext&&(r.context=r.pendingContext,r.pendingContext=null),(e===null||e.child===null)&&(Xo(a)?a.flags|=4:e===null||e.memoizedState.isDehydrated&&(a.flags&256)===0||(a.flags|=1024,Ue!==null&&(Dn(Ue),Ue=null))),vn(e,a),de(a),null;case 5:as(a);var o=Va(br.current);if(t=a.type,e!==null&&a.stateNode!=null)Qf(e,a,t,r,o),e.ref!==a.ref&&(a.flags|=512,a.flags|=2097152);else{if(!r){if(a.stateNode===null)throw Error(y(166));return de(a),null}if(e=Va(Ze.current),Xo(a)){r=a.stateNode,t=a.type;var l=a.memoizedProps;switch(r[Ke]=a,r[Rr]=l,e=(a.mode&1)!==0,t){case"dialog":N("cancel",r),N("close",r);break;case"iframe":case"object":case"embed":N("load",r);break;case"video":case"audio":for(o=0;o<hr.length;o++)N(hr[o],r);break;case"source":N("error",r);break;case"img":case"image":case"link":N("error",r),N("load",r);break;case"details":N("toggle",r);break;case"input":md(r,l),N("invalid",r);break;case"select":r._wrapperState={wasMultiple:!!l.multiple},N("invalid",r);break;case"textarea":gd(r,l),N("invalid",r)}ju(t,l),o=null;for(var u in l)if(l.hasOwnProperty(u)){var n=l[u];u==="children"?typeof n=="string"?r.textContent!==n&&(l.suppressHydrationWarning!==!0&&Go(r.textContent,n,e),o=["children",n]):typeof n=="number"&&r.textContent!==""+n&&(l.suppressHydrationWarning!==!0&&Go(r.textContent,n,e),o=["children",""+n]):kr.hasOwnProperty(u)&&n!=null&&u==="onScroll"&&N("scroll",r)}switch(t){case"input":Oo(r),hd(r,l,!0);break;case"textarea":Oo(r),xd(r);break;case"select":case"option":break;default:typeof l.onClick=="function"&&(r.onclick=hl)}r=o,a.updateQueue=r,r!==null&&(a.flags|=4)}else{u=o.nodeType===9?o:o.ownerDocument,e==="http://www.w3.org/1999/xhtml"&&(e=ki(t)),e==="http://www.w3.org/1999/xhtml"?t==="script"?(e=u.createElement("div"),e.innerHTML="<script><\/script>",e=e.removeChild(e.firstChild)):typeof r.is=="string"?e=u.createElement(t,{is:r.is}):(e=u.createElement(t),t==="select"&&(u=e,r.multiple?u.multiple=!0:r.size&&(u.size=r.size))):e=u.createElementNS(e,t),e[Ke]=a,e[Rr]=r,Zf(e,a,!1,!1),a.stateNode=e;e:{switch(u=Ku(t,r),t){case"dialog":N("cancel",e),N("close",e),o=r;break;case"iframe":case"object":case"embed":N("load",e),o=r;break;case"video":case"audio":for(o=0;o<hr.length;o++)N(hr[o],e);o=r;break;case"source":N("error",e),o=r;break;case"img":case"image":case"link":N("error",e),N("load",e),o=r;break;case"details":N("toggle",e),o=r;break;case"input":md(e,r),o=_u(e,r),N("invalid",e);break;case"option":o=r;break;case"select":e._wrapperState={wasMultiple:!!r.multiple},o=j({},r,{value:void 0}),N("invalid",e);break;case"textarea":gd(e,r),o=Gu(e,r),N("invalid",e);break;default:o=r}ju(t,o),n=o;for(l in n)if(n.hasOwnProperty(l)){var s=n[l];l==="style"?Mi(e,s):l==="dangerouslySetInnerHTML"?(s=s?s.__html:void 0,s!=null&&Pi(e,s)):l==="children"?typeof s=="string"?(t!=="textarea"||s!=="")&&Pr(e,s):typeof s=="number"&&Pr(e,""+s):l!=="suppressContentEditableWarning"&&l!=="suppressHydrationWarning"&&l!=="autoFocus"&&(kr.hasOwnProperty(l)?s!=null&&l==="onScroll"&&N("scroll",e):s!=null&&Tn(e,l,s,u))}switch(t){case"input":Oo(e),hd(e,r,!1);break;case"textarea":Oo(e),xd(e);break;case"option":r.value!=null&&e.setAttribute("value",""+Aa(r.value));break;case"select":e.multiple=!!r.multiple,l=r.value,l!=null?Lt(e,!!r.multiple,l,!1):r.defaultValue!=null&&Lt(e,!!r.multiple,r.defaultValue,!0);break;default:typeof o.onClick=="function"&&(e.onclick=hl)}switch(t){case"button":case"input":case"select":case"textarea":r=!!r.autoFocus;break e;case"img":r=!0;break e;default:r=!1}}r&&(a.flags|=4)}a.ref!==null&&(a.flags|=512,a.flags|=2097152)}return de(a),null;case 6:if(e&&a.stateNode!=null)$f(e,a,e.memoizedProps,r);else{if(typeof r!="string"&&a.stateNode===null)throw Error(y(166));if(t=Va(br.current),Va(Ze.current),Xo(a)){if(r=a.stateNode,t=a.memoizedProps,r[Ke]=a,(l=r.nodeValue!==t)&&(e=we,e!==null))switch(e.tag){case 3:Go(r.nodeValue,t,(e.mode&1)!==0);break;case 5:e.memoizedProps.suppressHydrationWarning!==!0&&Go(r.nodeValue,t,(e.mode&1)!==0)}l&&(a.flags|=4)}else r=(t.nodeType===9?t:t.ownerDocument).createTextNode(r),r[Ke]=a,a.stateNode=r}return de(a),null;case 13:if(_(G),r=a.memoizedState,e===null||e.memoizedState!==null&&e.memoizedState.dehydrated!==null){if(V&&Se!==null&&(a.mode&1)!==0&&(a.flags&128)===0)gf(),Pt(),a.flags|=98560,l=!1;else if(l=Xo(a),r!==null&&r.dehydrated!==null){if(e===null){if(!l)throw Error(y(318));if(l=a.memoizedState,l=l!==null?l.dehydrated:null,!l)throw Error(y(317));l[Ke]=a}else Pt(),(a.flags&128)===0&&(a.memoizedState=null),a.flags|=4;de(a),l=!1}else Ue!==null&&(Dn(Ue),Ue=null),l=!0;if(!l)return a.flags&65536?a:null}return(a.flags&128)!==0?(a.lanes=t,a):(r=r!==null,r!==(e!==null&&e.memoizedState!==null)&&r&&(a.child.flags|=8192,(a.mode&1)!==0&&(e===null||(G.current&1)!==0?J===0&&(J=3):ms())),a.updateQueue!==null&&(a.flags|=4),de(a),null);case 4:return Mt(),vn(e,a),e===null&&Or(a.stateNode.containerInfo),de(a),null;case 10:return Qn(a.type._context),de(a),null;case 17:return ye(a.type)&&gl(),de(a),null;case 19:if(_(G),l=a.memoizedState,l===null)return de(a),null;if(r=(a.flags&128)!==0,u=l.rendering,u===null)if(r)dr(l,!1);else{if(J!==0||e!==null&&(e.flags&128)!==0)for(e=a.child;e!==null;){if(u=Sl(e),u!==null){for(a.flags|=128,dr(l,!1),r=u.updateQueue,r!==null&&(a.updateQueue=r,a.flags|=4),a.subtreeFlags=0,r=t,t=a.child;t!==null;)l=t,e=r,l.flags&=14680066,u=l.alternate,u===null?(l.childLanes=0,l.lanes=e,l.child=null,l.subtreeFlags=0,l.memoizedProps=null,l.memoizedState=null,l.updateQueue=null,l.dependencies=null,l.stateNode=null):(l.childLanes=u.childLanes,l.lanes=u.lanes,l.child=u.child,l.subtreeFlags=0,l.deletions=null,l.memoizedProps=u.memoizedProps,l.memoizedState=u.memoizedState,l.updateQueue=u.updateQueue,l.type=u.type,e=u.dependencies,l.dependencies=e===null?null:{lanes:e.lanes,firstContext:e.firstContext}),t=t.sibling;return U(G,G.current&1|2),a.child}e=e.sibling}l.tail!==null&&Z()>Ft&&(a.flags|=128,r=!0,dr(l,!1),a.lanes=4194304)}else{if(!r)if(e=Sl(u),e!==null){if(a.flags|=128,r=!0,t=e.updateQueue,t!==null&&(a.updateQueue=t,a.flags|=4),dr(l,!0),l.tail===null&&l.tailMode==="hidden"&&!u.alternate&&!V)return de(a),null}else 2*Z()-l.renderingStartTime>Ft&&t!==1073741824&&(a.flags|=128,r=!0,dr(l,!1),a.lanes=4194304);l.isBackwards?(u.sibling=a.child,a.child=u):(t=l.last,t!==null?t.sibling=u:a.child=u,l.last=u)}return l.tail!==null?(a=l.tail,l.rendering=a,l.tail=a.sibling,l.renderingStartTime=Z(),a.sibling=null,t=G.current,U(G,r?t&1|2:t&1),a):(de(a),null);case 22:case 23:return ps(),r=a.memoizedState!==null,e!==null&&e.memoizedState!==null!==r&&(a.flags|=8192),r&&(a.mode&1)!==0?(Ce&1073741824)!==0&&(de(a),a.subtreeFlags&6&&(a.flags|=8192)):de(a),null;case 24:return null;case 25:return null}throw Error(y(156,a.tag))}function Wm(e,a){switch(jn(a),a.tag){case 1:return ye(a.type)&&gl(),e=a.flags,e&65536?(a.flags=e&-65537|128,a):null;case 3:return Mt(),_(Le),_(fe),ts(),e=a.flags,(e&65536)!==0&&(e&128)===0?(a.flags=e&-65537|128,a):null;case 5:return as(a),null;case 13:if(_(G),e=a.memoizedState,e!==null&&e.dehydrated!==null){if(a.alternate===null)throw Error(y(340));Pt()}return e=a.flags,e&65536?(a.flags=e&-65537|128,a):null;case 19:return _(G),null;case 4:return Mt(),null;case 10:return Qn(a.type._context),null;case 22:case 23:return ps(),null;case 24:return null;default:return null}}var Yo=!1,ie=!1,Gm=typeof WeakSet=="function"?WeakSet:Set,k=null;function gt(e,a){var t=e.ref;if(t!==null)if(typeof t=="function")try{t(null)}catch(r){K(e,a,r)}else t.current=null}function Cn(e,a,t){try{t()}catch(r){K(e,a,r)}}var ni=!1;function Xm(e,a){if(on=cl,e=tf(),Gn(e)){if("selectionStart"in e)var t={start:e.selectionStart,end:e.selectionEnd};else e:{t=(t=e.ownerDocument)&&t.defaultView||window;var r=t.getSelection&&t.getSelection();if(r&&r.rangeCount!==0){t=r.anchorNode;var o=r.anchorOffset,l=r.focusNode;r=r.focusOffset;try{t.nodeType,l.nodeType}catch{t=null;break e}var u=0,n=-1,s=-1,f=0,g=0,x=e,h=null;a:for(;;){for(var C;x!==t||o!==0&&x.nodeType!==3||(n=u+o),x!==l||r!==0&&x.nodeType!==3||(s=u+r),x.nodeType===3&&(u+=x.nodeValue.length),(C=x.firstChild)!==null;)h=x,x=C;for(;;){if(x===e)break a;if(h===t&&++f===o&&(n=u),h===l&&++g===r&&(s=u),(C=x.nextSibling)!==null)break;x=h,h=x.parentNode}x=C}t=n===-1||s===-1?null:{start:n,end:s}}else t=null}t=t||{start:0,end:0}}else t=null;for(ln={focusedElem:e,selectionRange:t},cl=!1,k=a;k!==null;)if(a=k,e=a.child,(a.subtreeFlags&1028)!==0&&e!==null)e.return=a,k=e;else for(;k!==null;){a=k;try{var I=a.alternate;if((a.flags&1024)!==0)switch(a.tag){case 0:case 11:case 15:break;case 1:if(I!==null){var S=I.memoizedProps,R=I.memoizedState,c=a.stateNode,i=c.getSnapshotBeforeUpdate(a.elementType===a.type?S:qe(a.type,S),R);c.__reactInternalSnapshotBeforeUpdate=i}break;case 3:var p=a.stateNode.containerInfo;p.nodeType===1?p.textContent="":p.nodeType===9&&p.documentElement&&p.removeChild(p.documentElement);break;case 5:case 6:case 4:case 17:break;default:throw Error(y(163))}}catch(L){K(a,a.return,L)}if(e=a.sibling,e!==null){e.return=a.return,k=e;break}k=a.return}return I=ni,ni=!1,I}function Cr(e,a,t){var r=a.updateQueue;if(r=r!==null?r.lastEffect:null,r!==null){var o=r=r.next;do{if((o.tag&e)===e){var l=o.destroy;o.destroy=void 0,l!==void 0&&Cn(a,t,l)}o=o.next}while(o!==r)}}function Hl(e,a){if(a=a.updateQueue,a=a!==null?a.lastEffect:null,a!==null){var t=a=a.next;do{if((t.tag&e)===e){var r=t.create;t.destroy=r()}t=t.next}while(t!==a)}}function Sn(e){var a=e.ref;if(a!==null){var t=e.stateNode;switch(e.tag){case 5:e=t;break;default:e=t}typeof a=="function"?a(e):a.current=e}}function Jf(e){var a=e.alternate;a!==null&&(e.alternate=null,Jf(a)),e.child=null,e.deletions=null,e.sibling=null,e.tag===5&&(a=e.stateNode,a!==null&&(delete a[Ke],delete a[Rr],delete a[sn],delete a[Mm],delete a[Dm])),e.stateNode=null,e.return=null,e.dependencies=null,e.memoizedProps=null,e.memoizedState=null,e.pendingProps=null,e.stateNode=null,e.updateQueue=null}function ec(e){return e.tag===5||e.tag===3||e.tag===4}function si(e){e:for(;;){for(;e.sibling===null;){if(e.return===null||ec(e.return))return null;e=e.return}for(e.sibling.return=e.return,e=e.sibling;e.tag!==5&&e.tag!==6&&e.tag!==18;){if(e.flags&2||e.child===null||e.tag===4)continue e;e.child.return=e,e=e.child}if(!(e.flags&2))return e.stateNode}}function wn(e,a,t){var r=e.tag;if(r===5||r===6)e=e.stateNode,a?t.nodeType===8?t.parentNode.insertBefore(e,a):t.insertBefore(e,a):(t.nodeType===8?(a=t.parentNode,a.insertBefore(e,t)):(a=t,a.appendChild(e)),t=t._reactRootContainer,t!=null||a.onclick!==null||(a.onclick=hl));else if(r!==4&&(e=e.child,e!==null))for(wn(e,a,t),e=e.sibling;e!==null;)wn(e,a,t),e=e.sibling}function kn(e,a,t){var r=e.tag;if(r===5||r===6)e=e.stateNode,a?t.insertBefore(e,a):t.appendChild(e);else if(r!==4&&(e=e.child,e!==null))for(kn(e,a,t),e=e.sibling;e!==null;)kn(e,a,t),e=e.sibling}var re=null,He=!1;function ca(e,a,t){for(t=t.child;t!==null;)ac(e,a,t),t=t.sibling}function ac(e,a,t){if(Ye&&typeof Ye.onCommitFiberUnmount=="function")try{Ye.onCommitFiberUnmount(Bl,t)}catch{}switch(t.tag){case 5:ie||gt(t,a);case 6:var r=re,o=He;re=null,ca(e,a,t),re=r,He=o,re!==null&&(He?(e=re,t=t.stateNode,e.nodeType===8?e.parentNode.removeChild(t):e.removeChild(t)):re.removeChild(t.stateNode));break;case 18:re!==null&&(He?(e=re,t=t.stateNode,e.nodeType===8?Au(e.parentNode,t):e.nodeType===1&&Au(e,t),Fr(e)):Au(re,t.stateNode));break;case 4:r=re,o=He,re=t.stateNode.containerInfo,He=!0,ca(e,a,t),re=r,He=o;break;case 0:case 11:case 14:case 15:if(!ie&&(r=t.updateQueue,r!==null&&(r=r.lastEffect,r!==null))){o=r=r.next;do{var l=o,u=l.destroy;l=l.tag,u!==void 0&&((l&2)!==0||(l&4)!==0)&&Cn(t,a,u),o=o.next}while(o!==r)}ca(e,a,t);break;case 1:if(!ie&&(gt(t,a),r=t.stateNode,typeof r.componentWillUnmount=="function"))try{r.props=t.memoizedProps,r.state=t.memoizedState,r.componentWillUnmount()}catch(n){K(t,a,n)}ca(e,a,t);break;case 21:ca(e,a,t);break;case 22:t.mode&1?(ie=(r=ie)||t.memoizedState!==null,ca(e,a,t),ie=r):ca(e,a,t);break;default:ca(e,a,t)}}function di(e){var a=e.updateQueue;if(a!==null){e.updateQueue=null;var t=e.stateNode;t===null&&(t=e.stateNode=new Gm),a.forEach(function(r){var o=ah.bind(null,e,r);t.has(r)||(t.add(r),r.then(o,o))})}}function be(e,a){var t=a.deletions;if(t!==null)for(var r=0;r<t.length;r++){var o=t[r];try{var l=e,u=a,n=u;e:for(;n!==null;){switch(n.tag){case 5:re=n.stateNode,He=!1;break e;case 3:re=n.stateNode.containerInfo,He=!0;break e;case 4:re=n.stateNode.containerInfo,He=!0;break e}n=n.return}if(re===null)throw Error(y(160));ac(l,u,o),re=null,He=!1;var s=o.alternate;s!==null&&(s.return=null),o.return=null}catch(f){K(o,a,f)}}if(a.subtreeFlags&12854)for(a=a.child;a!==null;)tc(a,e),a=a.sibling}function tc(e,a){var t=e.alternate,r=e.flags;switch(e.tag){case 0:case 11:case 14:case 15:if(be(a,e),Xe(e),r&4){try{Cr(3,e,e.return),Hl(3,e)}catch(S){K(e,e.return,S)}try{Cr(5,e,e.return)}catch(S){K(e,e.return,S)}}break;case 1:be(a,e),Xe(e),r&512&&t!==null&&gt(t,t.return);break;case 5:if(be(a,e),Xe(e),r&512&&t!==null&&gt(t,t.return),e.flags&32){var o=e.stateNode;try{Pr(o,"")}catch(S){K(e,e.return,S)}}if(r&4&&(o=e.stateNode,o!=null)){var l=e.memoizedProps,u=t!==null?t.memoizedProps:l,n=e.type,s=e.updateQueue;if(e.updateQueue=null,s!==null)try{n==="input"&&l.type==="radio"&&l.name!=null&&Si(o,l),Ku(n,u);var f=Ku(n,l);for(u=0;u<s.length;u+=2){var g=s[u],x=s[u+1];g==="style"?Mi(o,x):g==="dangerouslySetInnerHTML"?Pi(o,x):g==="children"?Pr(o,x):Tn(o,g,x,f)}switch(n){case"input":Vu(o,l);break;case"textarea":wi(o,l);break;case"select":var h=o._wrapperState.wasMultiple;o._wrapperState.wasMultiple=!!l.multiple;var C=l.value;C!=null?Lt(o,!!l.multiple,C,!1):h!==!!l.multiple&&(l.defaultValue!=null?Lt(o,!!l.multiple,l.defaultValue,!0):Lt(o,!!l.multiple,l.multiple?[]:"",!1))}o[Rr]=l}catch(S){K(e,e.return,S)}}break;case 6:if(be(a,e),Xe(e),r&4){if(e.stateNode===null)throw Error(y(162));o=e.stateNode,l=e.memoizedProps;try{o.nodeValue=l}catch(S){K(e,e.return,S)}}break;case 3:if(be(a,e),Xe(e),r&4&&t!==null&&t.memoizedState.isDehydrated)try{Fr(a.containerInfo)}catch(S){K(e,e.return,S)}break;case 4:be(a,e),Xe(e);break;case 13:be(a,e),Xe(e),o=e.child,o.flags&8192&&(l=o.memoizedState!==null,o.stateNode.isHidden=l,!l||o.alternate!==null&&o.alternate.memoizedState!==null||(fs=Z())),r&4&&di(e);break;case 22:if(g=t!==null&&t.memoizedState!==null,e.mode&1?(ie=(f=ie)||g,be(a,e),ie=f):be(a,e),Xe(e),r&8192){if(f=e.memoizedState!==null,(e.stateNode.isHidden=f)&&!g&&(e.mode&1)!==0)for(k=e,g=e.child;g!==null;){for(x=k=g;k!==null;){switch(h=k,C=h.child,h.tag){case 0:case 11:case 14:case 15:Cr(4,h,h.return);break;case 1:gt(h,h.return);var I=h.stateNode;if(typeof I.componentWillUnmount=="function"){r=h,t=h.return;try{a=r,I.props=a.memoizedProps,I.state=a.memoizedState,I.componentWillUnmount()}catch(S){K(r,t,S)}}break;case 5:gt(h,h.return);break;case 22:if(h.memoizedState!==null){fi(x);continue}}C!==null?(C.return=h,k=C):fi(x)}g=g.sibling}e:for(g=null,x=e;;){if(x.tag===5){if(g===null){g=x;try{o=x.stateNode,f?(l=o.style,typeof l.setProperty=="function"?l.setProperty("display","none","important"):l.display="none"):(n=x.stateNode,s=x.memoizedProps.style,u=s!=null&&s.hasOwnProperty("display")?s.display:null,n.style.display=Ai("display",u))}catch(S){K(e,e.return,S)}}}else if(x.tag===6){if(g===null)try{x.stateNode.nodeValue=f?"":x.memoizedProps}catch(S){K(e,e.return,S)}}else if((x.tag!==22&&x.tag!==23||x.memoizedState===null||x===e)&&x.child!==null){x.child.return=x,x=x.child;continue}if(x===e)break e;for(;x.sibling===null;){if(x.return===null||x.return===e)break e;g===x&&(g=null),x=x.return}g===x&&(g=null),x.sibling.return=x.return,x=x.sibling}}break;case 19:be(a,e),Xe(e),r&4&&di(e);break;case 21:break;default:be(a,e),Xe(e)}}function Xe(e){var a=e.flags;if(a&2){try{e:{for(var t=e.return;t!==null;){if(ec(t)){var r=t;break e}t=t.return}throw Error(y(160))}switch(r.tag){case 5:var o=r.stateNode;r.flags&32&&(Pr(o,""),r.flags&=-33);var l=si(e);kn(e,l,o);break;case 3:case 4:var u=r.stateNode.containerInfo,n=si(e);wn(e,n,u);break;default:throw Error(y(161))}}catch(s){K(e,e.return,s)}e.flags&=-3}a&4096&&(e.flags&=-4097)}function jm(e,a,t){k=e,rc(e,a,t)}function rc(e,a,t){for(var r=(e.mode&1)!==0;k!==null;){var o=k,l=o.child;if(o.tag===22&&r){var u=o.memoizedState!==null||Yo;if(!u){var n=o.alternate,s=n!==null&&n.memoizedState!==null||ie;n=Yo;var f=ie;if(Yo=u,(ie=s)&&!f)for(k=o;k!==null;)u=k,s=u.child,u.tag===22&&u.memoizedState!==null?ci(o):s!==null?(s.return=u,k=s):ci(o);for(;l!==null;)k=l,rc(l,a,t),l=l.sibling;k=o,Yo=n,ie=f}ii(e,a,t)}else(o.subtreeFlags&8772)!==0&&l!==null?(l.return=o,k=l):ii(e,a,t)}}function ii(e){for(;k!==null;){var a=k;if((a.flags&8772)!==0){var t=a.alternate;try{if((a.flags&8772)!==0)switch(a.tag){case 0:case 11:case 15:ie||Hl(5,a);break;case 1:var r=a.stateNode;if(a.flags&4&&!ie)if(t===null)r.componentDidMount();else{var o=a.elementType===a.type?t.memoizedProps:qe(a.type,t.memoizedProps);r.componentDidUpdate(o,t.memoizedState,r.__reactInternalSnapshotBeforeUpdate)}var l=a.updateQueue;l!==null&&Kd(a,l,r);break;case 3:var u=a.updateQueue;if(u!==null){if(t=null,a.child!==null)switch(a.child.tag){case 5:t=a.child.stateNode;break;case 1:t=a.child.stateNode}Kd(a,u,t)}break;case 5:var n=a.stateNode;if(t===null&&a.flags&4){t=n;var s=a.memoizedProps;switch(a.type){case"button":case"input":case"select":case"textarea":s.autoFocus&&t.focus();break;case"img":s.src&&(t.src=s.src)}}break;case 6:break;case 4:break;case 12:break;case 13:if(a.memoizedState===null){var f=a.alternate;if(f!==null){var g=f.memoizedState;if(g!==null){var x=g.dehydrated;x!==null&&Fr(x)}}}break;case 19:case 17:case 21:case 22:case 23:case 25:break;default:throw Error(y(163))}ie||a.flags&512&&Sn(a)}catch(h){K(a,a.return,h)}}if(a===e){k=null;break}if(t=a.sibling,t!==null){t.return=a.return,k=t;break}k=a.return}}function fi(e){for(;k!==null;){var a=k;if(a===e){k=null;break}var t=a.sibling;if(t!==null){t.return=a.return,k=t;break}k=a.return}}function ci(e){for(;k!==null;){var a=k;try{switch(a.tag){case 0:case 11:case 15:var t=a.return;try{Hl(4,a)}catch(s){K(a,t,s)}break;case 1:var r=a.stateNode;if(typeof r.componentDidMount=="function"){var o=a.return;try{r.componentDidMount()}catch(s){K(a,o,s)}}var l=a.return;try{Sn(a)}catch(s){K(a,l,s)}break;case 5:var u=a.return;try{Sn(a)}catch(s){K(a,u,s)}}}catch(s){K(a,a.return,s)}if(a===e){k=null;break}var n=a.sibling;if(n!==null){n.return=a.return,k=n;break}k=a.return}}var Km=Math.ceil,Pl=na.ReactCurrentDispatcher,ds=na.ReactCurrentOwner,Te=na.ReactCurrentBatchConfig,E=0,ae=null,Q=null,oe=0,Ce=0,xt=Fa(0),J=0,Nr=null,Ya=0,Ul=0,is=0,Sr=null,ge=null,fs=0,Ft=1/0,$e=null,Al=!1,Pn=null,wa=null,Zo=!1,La=null,Ml=0,wr=0,An=null,ol=-1,ll=0;function me(){return(E&6)!==0?Z():ol!==-1?ol:ol=Z()}function ka(e){return(e.mode&1)===0?1:(E&2)!==0&&oe!==0?oe&-oe:Bm.transition!==null?(ll===0&&(ll=Ui()),ll):(e=b,e!==0||(e=window.event,e=e===void 0?16:ji(e.type)),e)}function _e(e,a,t,r){if(50<wr)throw wr=0,An=null,Error(y(185));_r(e,t,r),((E&2)===0||e!==ae)&&(e===ae&&((E&2)===0&&(Ul|=t),J===4&&ga(e,oe)),Ie(e,r),t===1&&E===0&&(a.mode&1)===0&&(Ft=Z()+500,zl&&Ba()))}function Ie(e,a){var t=e.callbackNode;Op(e,a);var r=fl(e,e===ae?oe:0);if(r===0)t!==null&&Id(t),e.callbackNode=null,e.callbackPriority=0;else if(a=r&-r,e.callbackPriority!==a){if(t!=null&&Id(t),a===1)e.tag===0?Fm(pi.bind(null,e)):pf(pi.bind(null,e)),Pm(function(){(E&6)===0&&Ba()}),t=null;else{switch(Ni(r)){case 1:t=bn;break;case 4:t=qi;break;case 16:t=il;break;case 536870912:t=Hi;break;default:t=il}t=fc(t,oc.bind(null,e))}e.callbackPriority=a,e.callbackNode=t}}function oc(e,a){if(ol=-1,ll=0,(E&6)!==0)throw Error(y(327));var t=e.callbackNode;if(St()&&e.callbackNode!==t)return null;var r=fl(e,e===ae?oe:0);if(r===0)return null;if((r&30)!==0||(r&e.expiredLanes)!==0||a)a=Dl(e,r);else{a=r;var o=E;E|=2;var l=uc();(ae!==e||oe!==a)&&($e=null,Ft=Z()+500,Wa(e,a));do try{Qm();break}catch(n){lc(e,n)}while(!0);Zn(),Pl.current=l,E=o,Q!==null?a=0:(ae=null,oe=0,a=J)}if(a!==0){if(a===2&&(o=Ju(e),o!==0&&(r=o,a=Mn(e,o))),a===1)throw t=Nr,Wa(e,0),ga(e,r),Ie(e,Z()),t;if(a===6)ga(e,r);else{if(o=e.current.alternate,(r&30)===0&&!Ym(o)&&(a=Dl(e,r),a===2&&(l=Ju(e),l!==0&&(r=l,a=Mn(e,l))),a===1))throw t=Nr,Wa(e,0),ga(e,r),Ie(e,Z()),t;switch(e.finishedWork=o,e.finishedLanes=r,a){case 0:case 1:throw Error(y(345));case 2:Ua(e,ge,$e);break;case 3:if(ga(e,r),(r&130023424)===r&&(a=fs+500-Z(),10<a)){if(fl(e,0)!==0)break;if(o=e.suspendedLanes,(o&r)!==r){me(),e.pingedLanes|=e.suspendedLanes&o;break}e.timeoutHandle=nn(Ua.bind(null,e,ge,$e),a);break}Ua(e,ge,$e);break;case 4:if(ga(e,r),(r&4194240)===r)break;for(a=e.eventTimes,o=-1;0<r;){var u=31-Ne(r);l=1<<u,u=a[u],u>o&&(o=u),r&=~l}if(r=o,r=Z()-r,r=(120>r?120:480>r?480:1080>r?1080:1920>r?1920:3e3>r?3e3:4320>r?4320:1960*Km(r/1960))-r,10<r){e.timeoutHandle=nn(Ua.bind(null,e,ge,$e),r);break}Ua(e,ge,$e);break;case 5:Ua(e,ge,$e);break;default:throw Error(y(329))}}}return Ie(e,Z()),e.callbackNode===t?oc.bind(null,e):null}function Mn(e,a){var t=Sr;return e.current.memoizedState.isDehydrated&&(Wa(e,a).flags|=256),e=Dl(e,a),e!==2&&(a=ge,ge=t,a!==null&&Dn(a)),e}function Dn(e){ge===null?ge=e:ge.push.apply(ge,e)}function Ym(e){for(var a=e;;){if(a.flags&16384){var t=a.updateQueue;if(t!==null&&(t=t.stores,t!==null))for(var r=0;r<t.length;r++){var o=t[r],l=o.getSnapshot;o=o.value;try{if(!Ve(l(),o))return!1}catch{return!1}}}if(t=a.child,a.subtreeFlags&16384&&t!==null)t.return=a,a=t;else{if(a===e)break;for(;a.sibling===null;){if(a.return===null||a.return===e)return!0;a=a.return}a.sibling.return=a.return,a=a.sibling}}return!0}function ga(e,a){for(a&=~is,a&=~Ul,e.suspendedLanes|=a,e.pingedLanes&=~a,e=e.expirationTimes;0<a;){var t=31-Ne(a),r=1<<t;e[t]=-1,a&=~r}}function pi(e){if((E&6)!==0)throw Error(y(327));St();var a=fl(e,0);if((a&1)===0)return Ie(e,Z()),null;var t=Dl(e,a);if(e.tag!==0&&t===2){var r=Ju(e);r!==0&&(a=r,t=Mn(e,r))}if(t===1)throw t=Nr,Wa(e,0),ga(e,a),Ie(e,Z()),t;if(t===6)throw Error(y(345));return e.finishedWork=e.current.alternate,e.finishedLanes=a,Ua(e,ge,$e),Ie(e,Z()),null}function cs(e,a){var t=E;E|=1;try{return e(a)}finally{E=t,E===0&&(Ft=Z()+500,zl&&Ba())}}function Za(e){La!==null&&La.tag===0&&(E&6)===0&&St();var a=E;E|=1;var t=Te.transition,r=b;try{if(Te.transition=null,b=1,e)return e()}finally{b=r,Te.transition=t,E=a,(E&6)===0&&Ba()}}function ps(){Ce=xt.current,_(xt)}function Wa(e,a){e.finishedWork=null,e.finishedLanes=0;var t=e.timeoutHandle;if(t!==-1&&(e.timeoutHandle=-1,km(t)),Q!==null)for(t=Q.return;t!==null;){var r=t;switch(jn(r),r.tag){case 1:r=r.type.childContextTypes,r!=null&&gl();break;case 3:Mt(),_(Le),_(fe),ts();break;case 5:as(r);break;case 4:Mt();break;case 13:_(G);break;case 19:_(G);break;case 10:Qn(r.type._context);break;case 22:case 23:ps()}t=t.return}if(ae=e,Q=e=Pa(e.current,null),oe=Ce=a,J=0,Nr=null,is=Ul=Ya=0,ge=Sr=null,_a!==null){for(a=0;a<_a.length;a++)if(t=_a[a],r=t.interleaved,r!==null){t.interleaved=null;var o=r.next,l=t.pending;if(l!==null){var u=l.next;l.next=o,r.next=u}t.pending=r}_a=null}return e}function lc(e,a){do{var t=Q;try{if(Zn(),al.current=kl,wl){for(var r=X.memoizedState;r!==null;){var o=r.queue;o!==null&&(o.pending=null),r=r.next}wl=!1}if(Ka=0,ee=$=X=null,vr=!1,qr=0,ds.current=null,t===null||t.return===null){J=1,Nr=a,Q=null;break}e:{var l=e,u=t.return,n=t,s=a;if(a=oe,n.flags|=32768,s!==null&&typeof s=="object"&&typeof s.then=="function"){var f=s,g=n,x=g.tag;if((g.mode&1)===0&&(x===0||x===11||x===15)){var h=g.alternate;h?(g.updateQueue=h.updateQueue,g.memoizedState=h.memoizedState,g.lanes=h.lanes):(g.updateQueue=null,g.memoizedState=null)}var C=ei(u);if(C!==null){C.flags&=-257,ai(C,u,n,l,a),C.mode&1&&Jd(l,f,a),a=C,s=f;var I=a.updateQueue;if(I===null){var S=new Set;S.add(s),a.updateQueue=S}else I.add(s);break e}else{if((a&1)===0){Jd(l,f,a),ms();break e}s=Error(y(426))}}else if(V&&n.mode&1){var R=ei(u);if(R!==null){(R.flags&65536)===0&&(R.flags|=256),ai(R,u,n,l,a),Kn(Dt(s,n));break e}}l=s=Dt(s,n),J!==4&&(J=2),Sr===null?Sr=[l]:Sr.push(l),l=u;do{switch(l.tag){case 3:l.flags|=65536,a&=-a,l.lanes|=a;var c=_f(l,s,a);jd(l,c);break e;case 1:n=s;var i=l.type,p=l.stateNode;if((l.flags&128)===0&&(typeof i.getDerivedStateFromError=="function"||p!==null&&typeof p.componentDidCatch=="function"&&(wa===null||!wa.has(p)))){l.flags|=65536,a&=-a,l.lanes|=a;var L=Vf(l,n,a);jd(l,L);break e}}l=l.return}while(l!==null)}sc(t)}catch(P){a=P,Q===t&&t!==null&&(Q=t=t.return);continue}break}while(!0)}function uc(){var e=Pl.current;return Pl.current=kl,e===null?kl:e}function ms(){(J===0||J===3||J===2)&&(J=4),ae===null||(Ya&268435455)===0&&(Ul&268435455)===0||ga(ae,oe)}function Dl(e,a){var t=E;E|=2;var r=uc();(ae!==e||oe!==a)&&($e=null,Wa(e,a));do try{Zm();break}catch(o){lc(e,o)}while(!0);if(Zn(),E=t,Pl.current=r,Q!==null)throw Error(y(261));return ae=null,oe=0,J}function Zm(){for(;Q!==null;)nc(Q)}function Qm(){for(;Q!==null&&!wp();)nc(Q)}function nc(e){var a=ic(e.alternate,e,Ce);e.memoizedProps=e.pendingProps,a===null?sc(e):Q=a,ds.current=null}function sc(e){var a=e;do{var t=a.alternate;if(e=a.return,(a.flags&32768)===0){if(t=Vm(t,a,Ce),t!==null){Q=t;return}}else{if(t=Wm(t,a),t!==null){t.flags&=32767,Q=t;return}if(e!==null)e.flags|=32768,e.subtreeFlags=0,e.deletions=null;else{J=6,Q=null;return}}if(a=a.sibling,a!==null){Q=a;return}Q=a=e}while(a!==null);J===0&&(J=5)}function Ua(e,a,t){var r=b,o=Te.transition;try{Te.transition=null,b=1,$m(e,a,t,r)}finally{Te.transition=o,b=r}return null}function $m(e,a,t,r){do St();while(La!==null);if((E&6)!==0)throw Error(y(327));t=e.finishedWork;var o=e.finishedLanes;if(t===null)return null;if(e.finishedWork=null,e.finishedLanes=0,t===e.current)throw Error(y(177));e.callbackNode=null,e.callbackPriority=0;var l=t.lanes|t.childLanes;if(Ep(e,l),e===ae&&(Q=ae=null,oe=0),(t.subtreeFlags&2064)===0&&(t.flags&2064)===0||Zo||(Zo=!0,fc(il,function(){return St(),null})),l=(t.flags&15990)!==0,(t.subtreeFlags&15990)!==0||l){l=Te.transition,Te.transition=null;var u=b;b=1;var n=E;E|=4,ds.current=null,Xm(e,t),tc(t,e),Im(ln),cl=!!on,ln=on=null,e.current=t,jm(t,e,o),kp(),E=n,b=u,Te.transition=l}else e.current=t;if(Zo&&(Zo=!1,La=e,Ml=o),l=e.pendingLanes,l===0&&(wa=null),Mp(t.stateNode,r),Ie(e,Z()),a!==null)for(r=e.onRecoverableError,t=0;t<a.length;t++)o=a[t],r(o.value,{componentStack:o.stack,digest:o.digest});if(Al)throw Al=!1,e=Pn,Pn=null,e;return(Ml&1)!==0&&e.tag!==0&&St(),l=e.pendingLanes,(l&1)!==0?e===An?wr++:(wr=0,An=e):wr=0,Ba(),null}function St(){if(La!==null){var e=Ni(Ml),a=Te.transition,t=b;try{if(Te.transition=null,b=16>e?16:e,La===null)var r=!1;else{if(e=La,La=null,Ml=0,(E&6)!==0)throw Error(y(331));var o=E;for(E|=4,k=e.current;k!==null;){var l=k,u=l.child;if((k.flags&16)!==0){var n=l.deletions;if(n!==null){for(var s=0;s<n.length;s++){var f=n[s];for(k=f;k!==null;){var g=k;switch(g.tag){case 0:case 11:case 15:Cr(8,g,l)}var x=g.child;if(x!==null)x.return=g,k=x;else for(;k!==null;){g=k;var h=g.sibling,C=g.return;if(Jf(g),g===f){k=null;break}if(h!==null){h.return=C,k=h;break}k=C}}}var I=l.alternate;if(I!==null){var S=I.child;if(S!==null){I.child=null;do{var R=S.sibling;S.sibling=null,S=R}while(S!==null)}}k=l}}if((l.subtreeFlags&2064)!==0&&u!==null)u.return=l,k=u;else e:for(;k!==null;){if(l=k,(l.flags&2048)!==0)switch(l.tag){case 0:case 11:case 15:Cr(9,l,l.return)}var c=l.sibling;if(c!==null){c.return=l.return,k=c;break e}k=l.return}}var i=e.current;for(k=i;k!==null;){u=k;var p=u.child;if((u.subtreeFlags&2064)!==0&&p!==null)p.return=u,k=p;else e:for(u=i;k!==null;){if(n=k,(n.flags&2048)!==0)try{switch(n.tag){case 0:case 11:case 15:Hl(9,n)}}catch(P){K(n,n.return,P)}if(n===u){k=null;break e}var L=n.sibling;if(L!==null){L.return=n.return,k=L;break e}k=n.return}}if(E=o,Ba(),Ye&&typeof Ye.onPostCommitFiberRoot=="function")try{Ye.onPostCommitFiberRoot(Bl,e)}catch{}r=!0}return r}finally{b=t,Te.transition=a}}return!1}function mi(e,a,t){a=Dt(t,a),a=_f(e,a,1),e=Sa(e,a,1),a=me(),e!==null&&(_r(e,1,a),Ie(e,a))}function K(e,a,t){if(e.tag===3)mi(e,e,t);else for(;a!==null;){if(a.tag===3){mi(a,e,t);break}else if(a.tag===1){var r=a.stateNode;if(typeof a.type.getDerivedStateFromError=="function"||typeof r.componentDidCatch=="function"&&(wa===null||!wa.has(r))){e=Dt(t,e),e=Vf(a,e,1),a=Sa(a,e,1),e=me(),a!==null&&(_r(a,1,e),Ie(a,e));break}}a=a.return}}function Jm(e,a,t){var r=e.pingCache;r!==null&&r.delete(a),a=me(),e.pingedLanes|=e.suspendedLanes&t,ae===e&&(oe&t)===t&&(J===4||J===3&&(oe&130023424)===oe&&500>Z()-fs?Wa(e,0):is|=t),Ie(e,a)}function dc(e,a){a===0&&((e.mode&1)===0?a=1:(a=zo,zo<<=1,(zo&130023424)===0&&(zo=4194304)));var t=me();e=la(e,a),e!==null&&(_r(e,a,t),Ie(e,t))}function eh(e){var a=e.memoizedState,t=0;a!==null&&(t=a.retryLane),dc(e,t)}function ah(e,a){var t=0;switch(e.tag){case 13:var r=e.stateNode,o=e.memoizedState;o!==null&&(t=o.retryLane);break;case 19:r=e.stateNode;break;default:throw Error(y(314))}r!==null&&r.delete(a),dc(e,t)}var ic;ic=function(e,a,t){if(e!==null)if(e.memoizedProps!==a.pendingProps||Le.current)xe=!0;else{if((e.lanes&t)===0&&(a.flags&128)===0)return xe=!1,_m(e,a,t);xe=(e.flags&131072)!==0}else xe=!1,V&&(a.flags&1048576)!==0&&mf(a,yl,a.index);switch(a.lanes=0,a.tag){case 2:var r=a.type;rl(e,a),e=a.pendingProps;var o=kt(a,fe.current);Ct(a,t),o=os(null,a,r,e,o,t);var l=ls();return a.flags|=1,typeof o=="object"&&o!==null&&typeof o.render=="function"&&o.$$typeof===void 0?(a.tag=1,a.memoizedState=null,a.updateQueue=null,ye(r)?(l=!0,xl(a)):l=!1,a.memoizedState=o.state!==null&&o.state!==void 0?o.state:null,Jn(a),o.updater=ql,a.stateNode=o,o._reactInternals=a,hn(a,r,e,t),a=Ln(null,a,r,!0,l,t)):(a.tag=0,V&&l&&Xn(a),pe(null,a,o,t),a=a.child),a;case 16:r=a.elementType;e:{switch(rl(e,a),e=a.pendingProps,o=r._init,r=o(r._payload),a.type=r,o=a.tag=rh(r),e=qe(r,e),o){case 0:a=xn(null,a,r,e,t);break e;case 1:a=oi(null,a,r,e,t);break e;case 11:a=ti(null,a,r,e,t);break e;case 14:a=ri(null,a,r,qe(r.type,e),t);break e}throw Error(y(306,r,""))}return a;case 0:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:qe(r,o),xn(e,a,r,o,t);case 1:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:qe(r,o),oi(e,a,r,o,t);case 3:e:{if(jf(a),e===null)throw Error(y(387));r=a.pendingProps,l=a.memoizedState,o=l.element,If(e,a),Cl(a,r,null,t);var u=a.memoizedState;if(r=u.element,l.isDehydrated)if(l={element:r,isDehydrated:!1,cache:u.cache,pendingSuspenseBoundaries:u.pendingSuspenseBoundaries,transitions:u.transitions},a.updateQueue.baseState=l,a.memoizedState=l,a.flags&256){o=Dt(Error(y(423)),a),a=li(e,a,r,t,o);break e}else if(r!==o){o=Dt(Error(y(424)),a),a=li(e,a,r,t,o);break e}else for(Se=Ca(a.stateNode.containerInfo.firstChild),we=a,V=!0,Ue=null,t=Lf(a,null,r,t),a.child=t;t;)t.flags=t.flags&-3|4096,t=t.sibling;else{if(Pt(),r===o){a=ua(e,a,t);break e}pe(e,a,r,t)}a=a.child}return a;case 5:return vf(a),e===null&&cn(a),r=a.type,o=a.pendingProps,l=e!==null?e.memoizedProps:null,u=o.children,un(r,o)?u=null:l!==null&&un(r,l)&&(a.flags|=32),Xf(e,a),pe(e,a,u,t),a.child;case 6:return e===null&&cn(a),null;case 13:return Kf(e,a,t);case 4:return es(a,a.stateNode.containerInfo),r=a.pendingProps,e===null?a.child=At(a,null,r,t):pe(e,a,r,t),a.child;case 11:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:qe(r,o),ti(e,a,r,o,t);case 7:return pe(e,a,a.pendingProps,t),a.child;case 8:return pe(e,a,a.pendingProps.children,t),a.child;case 12:return pe(e,a,a.pendingProps.children,t),a.child;case 10:e:{if(r=a.type._context,o=a.pendingProps,l=a.memoizedProps,u=o.value,U(Il,r._currentValue),r._currentValue=u,l!==null)if(Ve(l.value,u)){if(l.children===o.children&&!Le.current){a=ua(e,a,t);break e}}else for(l=a.child,l!==null&&(l.return=a);l!==null;){var n=l.dependencies;if(n!==null){u=l.child;for(var s=n.firstContext;s!==null;){if(s.context===r){if(l.tag===1){s=ta(-1,t&-t),s.tag=2;var f=l.updateQueue;if(f!==null){f=f.shared;var g=f.pending;g===null?s.next=s:(s.next=g.next,g.next=s),f.pending=s}}l.lanes|=t,s=l.alternate,s!==null&&(s.lanes|=t),pn(l.return,t,a),n.lanes|=t;break}s=s.next}}else if(l.tag===10)u=l.type===a.type?null:l.child;else if(l.tag===18){if(u=l.return,u===null)throw Error(y(341));u.lanes|=t,n=u.alternate,n!==null&&(n.lanes|=t),pn(u,t,a),u=l.sibling}else u=l.child;if(u!==null)u.return=l;else for(u=l;u!==null;){if(u===a){u=null;break}if(l=u.sibling,l!==null){l.return=u.return,u=l;break}u=u.return}l=u}pe(e,a,o.children,t),a=a.child}return a;case 9:return o=a.type,r=a.pendingProps.children,Ct(a,t),o=Oe(o),r=r(o),a.flags|=1,pe(e,a,r,t),a.child;case 14:return r=a.type,o=qe(r,a.pendingProps),o=qe(r.type,o),ri(e,a,r,o,t);case 15:return Wf(e,a,a.type,a.pendingProps,t);case 17:return r=a.type,o=a.pendingProps,o=a.elementType===r?o:qe(r,o),rl(e,a),a.tag=1,ye(r)?(e=!0,xl(a)):e=!1,Ct(a,t),Nf(a,r,o),hn(a,r,o,t),Ln(null,a,r,!0,e,t);case 19:return Yf(e,a,t);case 22:return Gf(e,a,t)}throw Error(y(156,a.tag))};function fc(e,a){return bi(e,a)}function th(e,a,t,r){this.tag=e,this.key=t,this.sibling=this.child=this.return=this.stateNode=this.type=this.elementType=null,this.index=0,this.ref=null,this.pendingProps=a,this.dependencies=this.memoizedState=this.updateQueue=this.memoizedProps=null,this.mode=r,this.subtreeFlags=this.flags=0,this.deletions=null,this.childLanes=this.lanes=0,this.alternate=null}function Be(e,a,t,r){return new th(e,a,t,r)}function hs(e){return e=e.prototype,!(!e||!e.isReactComponent)}function rh(e){if(typeof e=="function")return hs(e)?1:0;if(e!=null){if(e=e.$$typeof,e===En)return 11;if(e===Rn)return 14}return 2}function Pa(e,a){var t=e.alternate;return t===null?(t=Be(e.tag,a,e.key,e.mode),t.elementType=e.elementType,t.type=e.type,t.stateNode=e.stateNode,t.alternate=e,e.alternate=t):(t.pendingProps=a,t.type=e.type,t.flags=0,t.subtreeFlags=0,t.deletions=null),t.flags=e.flags&14680064,t.childLanes=e.childLanes,t.lanes=e.lanes,t.child=e.child,t.memoizedProps=e.memoizedProps,t.memoizedState=e.memoizedState,t.updateQueue=e.updateQueue,a=e.dependencies,t.dependencies=a===null?null:{lanes:a.lanes,firstContext:a.firstContext},t.sibling=e.sibling,t.index=e.index,t.ref=e.ref,t}function ul(e,a,t,r,o,l){var u=2;if(r=e,typeof e=="function")hs(e)&&(u=1);else if(typeof e=="string")u=5;else e:switch(e){case nt:return Ga(t.children,o,l,a);case On:u=8,o|=8;break;case qu:return e=Be(12,t,a,o|2),e.elementType=qu,e.lanes=l,e;case Hu:return e=Be(13,t,a,o),e.elementType=Hu,e.lanes=l,e;case Uu:return e=Be(19,t,a,o),e.elementType=Uu,e.lanes=l,e;case Ii:return Nl(t,o,l,a);default:if(typeof e=="object"&&e!==null)switch(e.$$typeof){case Li:u=10;break e;case yi:u=9;break e;case En:u=11;break e;case Rn:u=14;break e;case pa:u=16,r=null;break e}throw Error(y(130,e==null?e:typeof e,""))}return a=Be(u,t,a,o),a.elementType=e,a.type=r,a.lanes=l,a}function Ga(e,a,t,r){return e=Be(7,e,r,a),e.lanes=t,e}function Nl(e,a,t,r){return e=Be(22,e,r,a),e.elementType=Ii,e.lanes=t,e.stateNode={isHidden:!1},e}function Ru(e,a,t){return e=Be(6,e,null,a),e.lanes=t,e}function zu(e,a,t){return a=Be(4,e.children!==null?e.children:[],e.key,a),a.lanes=t,a.stateNode={containerInfo:e.containerInfo,pendingChildren:null,implementation:e.implementation},a}function oh(e,a,t,r,o){this.tag=a,this.containerInfo=e,this.finishedWork=this.pingCache=this.current=this.pendingChildren=null,this.timeoutHandle=-1,this.callbackNode=this.pendingContext=this.context=null,this.callbackPriority=0,this.eventTimes=yu(0),this.expirationTimes=yu(-1),this.entangledLanes=this.finishedLanes=this.mutableReadLanes=this.expiredLanes=this.pingedLanes=this.suspendedLanes=this.pendingLanes=0,this.entanglements=yu(0),this.identifierPrefix=r,this.onRecoverableError=o,this.mutableSourceEagerHydrationData=null}function gs(e,a,t,r,o,l,u,n,s){return e=new oh(e,a,t,n,s),a===1?(a=1,l===!0&&(a|=8)):a=0,l=Be(3,null,null,a),e.current=l,l.stateNode=e,l.memoizedState={element:r,isDehydrated:t,cache:null,transitions:null,pendingSuspenseBoundaries:null},Jn(l),e}function lh(e,a,t){var r=3<arguments.length&&arguments[3]!==void 0?arguments[3]:null;return{$$typeof:ut,key:r==null?null:""+r,children:e,containerInfo:a,implementation:t}}function cc(e){if(!e)return Ma;e=e._reactInternals;e:{if($a(e)!==e||e.tag!==1)throw Error(y(170));var a=e;do{switch(a.tag){case 3:a=a.stateNode.context;break e;case 1:if(ye(a.type)){a=a.stateNode.__reactInternalMemoizedMergedChildContext;break e}}a=a.return}while(a!==null);throw Error(y(171))}if(e.tag===1){var t=e.type;if(ye(t))return cf(e,t,a)}return a}function pc(e,a,t,r,o,l,u,n,s){return e=gs(t,r,!0,e,o,l,u,n,s),e.context=cc(null),t=e.current,r=me(),o=ka(t),l=ta(r,o),l.callback=a??null,Sa(t,l,o),e.current.lanes=o,_r(e,o,r),Ie(e,r),e}function _l(e,a,t,r){var o=a.current,l=me(),u=ka(o);return t=cc(t),a.context===null?a.context=t:a.pendingContext=t,a=ta(l,u),a.payload={element:e},r=r===void 0?null:r,r!==null&&(a.callback=r),e=Sa(o,a,u),e!==null&&(_e(e,o,u,l),el(e,o,u)),u}function Fl(e){if(e=e.current,!e.child)return null;switch(e.child.tag){case 5:return e.child.stateNode;default:return e.child.stateNode}}function hi(e,a){if(e=e.memoizedState,e!==null&&e.dehydrated!==null){var t=e.retryLane;e.retryLane=t!==0&&t<a?t:a}}function xs(e,a){hi(e,a),(e=e.alternate)&&hi(e,a)}function uh(){return null}var mc=typeof reportError=="function"?reportError:function(e){console.error(e)};function Ls(e){this._internalRoot=e}Vl.prototype.render=Ls.prototype.render=function(e){var a=this._internalRoot;if(a===null)throw Error(y(409));_l(e,a,null,null)};Vl.prototype.unmount=Ls.prototype.unmount=function(){var e=this._internalRoot;if(e!==null){this._internalRoot=null;var a=e.containerInfo;Za(function(){_l(null,e,null,null)}),a[oa]=null}};function Vl(e){this._internalRoot=e}Vl.prototype.unstable_scheduleHydration=function(e){if(e){var a=Wi();e={blockedOn:null,target:e,priority:a};for(var t=0;t<ha.length&&a!==0&&a<ha[t].priority;t++);ha.splice(t,0,e),t===0&&Xi(e)}};function ys(e){return!(!e||e.nodeType!==1&&e.nodeType!==9&&e.nodeType!==11)}function Wl(e){return!(!e||e.nodeType!==1&&e.nodeType!==9&&e.nodeType!==11&&(e.nodeType!==8||e.nodeValue!==" react-mount-point-unstable "))}function gi(){}function nh(e,a,t,r,o){if(o){if(typeof r=="function"){var l=r;r=function(){var f=Fl(u);l.call(f)}}var u=pc(a,r,e,0,null,!1,!1,"",gi);return e._reactRootContainer=u,e[oa]=u.current,Or(e.nodeType===8?e.parentNode:e),Za(),u}for(;o=e.lastChild;)e.removeChild(o);if(typeof r=="function"){var n=r;r=function(){var f=Fl(s);n.call(f)}}var s=gs(e,0,!1,null,null,!1,!1,"",gi);return e._reactRootContainer=s,e[oa]=s.current,Or(e.nodeType===8?e.parentNode:e),Za(function(){_l(a,s,t,r)}),s}function Gl(e,a,t,r,o){var l=t._reactRootContainer;if(l){var u=l;if(typeof o=="function"){var n=o;o=function(){var s=Fl(u);n.call(s)}}_l(a,u,e,o)}else u=nh(t,a,e,o,r);return Fl(u)}_i=function(e){switch(e.tag){case 3:var a=e.stateNode;if(a.current.memoizedState.isDehydrated){var t=mr(a.pendingLanes);t!==0&&(qn(a,t|1),Ie(a,Z()),(E&6)===0&&(Ft=Z()+500,Ba()))}break;case 13:Za(function(){var r=la(e,1);if(r!==null){var o=me();_e(r,e,1,o)}}),xs(e,1)}};Hn=function(e){if(e.tag===13){var a=la(e,134217728);if(a!==null){var t=me();_e(a,e,134217728,t)}xs(e,134217728)}};Vi=function(e){if(e.tag===13){var a=ka(e),t=la(e,a);if(t!==null){var r=me();_e(t,e,a,r)}xs(e,a)}};Wi=function(){return b};Gi=function(e,a){var t=b;try{return b=e,a()}finally{b=t}};Zu=function(e,a,t){switch(a){case"input":if(Vu(e,t),a=t.name,t.type==="radio"&&a!=null){for(t=e;t.parentNode;)t=t.parentNode;for(t=t.querySelectorAll("input[name="+JSON.stringify(""+a)+'][type="radio"]'),a=0;a<t.length;a++){var r=t[a];if(r!==e&&r.form===e.form){var o=Rl(r);if(!o)throw Error(y(90));Ci(r),Vu(r,o)}}}break;case"textarea":wi(e,t);break;case"select":a=t.value,a!=null&&Lt(e,!!t.multiple,a,!1)}};Bi=cs;Ti=Za;var sh={usingClientEntryPoint:!1,Events:[Wr,ft,Rl,Di,Fi,cs]},ir={findFiberByHostInstance:Na,bundleType:0,version:"18.3.1",rendererPackageName:"react-dom"},dh={bundleType:ir.bundleType,version:ir.version,rendererPackageName:ir.rendererPackageName,rendererConfig:ir.rendererConfig,overrideHookState:null,overrideHookStateDeletePath:null,overrideHookStateRenamePath:null,overrideProps:null,overridePropsDeletePath:null,overridePropsRenamePath:null,setErrorHandler:null,setSuspenseHandler:null,scheduleUpdate:null,currentDispatcherRef:na.ReactCurrentDispatcher,findHostInstanceByFiber:function(e){return e=Ri(e),e===null?null:e.stateNode},findFiberByHostInstance:ir.findFiberByHostInstance||uh,findHostInstancesForRefresh:null,scheduleRefresh:null,scheduleRoot:null,setRefreshHandler:null,getCurrentFiber:null,reconcilerVersion:"18.3.1-next-f1338f8080-20240426"};if(typeof __REACT_DEVTOOLS_GLOBAL_HOOK__<"u"&&(fr=__REACT_DEVTOOLS_GLOBAL_HOOK__,!fr.isDisabled&&fr.supportsFiber))try{Bl=fr.inject(dh),Ye=fr}catch{}var fr;Ae.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED=sh;Ae.createPortal=function(e,a){var t=2<arguments.length&&arguments[2]!==void 0?arguments[2]:null;if(!ys(a))throw Error(y(200));return lh(e,a,null,t)};Ae.createRoot=function(e,a){if(!ys(e))throw Error(y(299));var t=!1,r="",o=mc;return a!=null&&(a.unstable_strictMode===!0&&(t=!0),a.identifierPrefix!==void 0&&(r=a.identifierPrefix),a.onRecoverableError!==void 0&&(o=a.onRecoverableError)),a=gs(e,1,!1,null,null,t,!1,r,o),e[oa]=a.current,Or(e.nodeType===8?e.parentNode:e),new Ls(a)};Ae.findDOMNode=function(e){if(e==null)return null;if(e.nodeType===1)return e;var a=e._reactInternals;if(a===void 0)throw typeof e.render=="function"?Error(y(188)):(e=Object.keys(e).join(","),Error(y(268,e)));return e=Ri(a),e=e===null?null:e.stateNode,e};Ae.flushSync=function(e){return Za(e)};Ae.hydrate=function(e,a,t){if(!Wl(a))throw Error(y(200));return Gl(null,e,a,!0,t)};Ae.hydrateRoot=function(e,a,t){if(!ys(e))throw Error(y(405));var r=t!=null&&t.hydratedSources||null,o=!1,l="",u=mc;if(t!=null&&(t.unstable_strictMode===!0&&(o=!0),t.identifierPrefix!==void 0&&(l=t.identifierPrefix),t.onRecoverableError!==void 0&&(u=t.onRecoverableError)),a=pc(a,null,e,1,t??null,o,!1,l,u),e[oa]=a.current,Or(e),r)for(e=0;e<r.length;e++)t=r[e],o=t._getVersion,o=o(t._source),a.mutableSourceEagerHydrationData==null?a.mutableSourceEagerHydrationData=[t,o]:a.mutableSourceEagerHydrationData.push(t,o);return new Vl(a)};Ae.render=function(e,a,t){if(!Wl(a))throw Error(y(200));return Gl(null,e,a,!1,t)};Ae.unmountComponentAtNode=function(e){if(!Wl(e))throw Error(y(40));return e._reactRootContainer?(Za(function(){Gl(null,null,e,!1,function(){e._reactRootContainer=null,e[oa]=null})}),!0):!1};Ae.unstable_batchedUpdates=cs;Ae.unstable_renderSubtreeIntoContainer=function(e,a,t,r){if(!Wl(t))throw Error(y(200));if(e==null||e._reactInternals===void 0)throw Error(y(38));return Gl(e,a,t,!1,r)};Ae.version="18.3.1-next-f1338f8080-20240426"});var Lc=ba((vh,xc)=>{"use strict";function gc(){if(!(typeof __REACT_DEVTOOLS_GLOBAL_HOOK__>"u"||typeof __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE!="function"))try{__REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE(gc)}catch(e){console.error(e)}}gc(),xc.exports=hc()});var Ic=ba(Is=>{"use strict";var yc=Lc();Is.createRoot=yc.createRoot,Is.hydrateRoot=yc.hydrateRoot;var Ch});var Hs="data:image/png;base64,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";var d=So(er()),Mc=So(Ic());var jl=So(er());/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var vc=e=>e.replace(/([a-z0-9])([A-Z])/g,"$1-$2").toLowerCase(),Xl=(...e)=>e.filter((a,t,r)=>!!a&&a.trim()!==""&&r.indexOf(a)===t).join(" ").trim();var Xr=So(er());/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Cc={xmlns:"http://www.w3.org/2000/svg",width:24,height:24,viewBox:"0 0 24 24",fill:"none",stroke:"currentColor",strokeWidth:2,strokeLinecap:"round",strokeLinejoin:"round"};/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Sc=(0,Xr.forwardRef)(({color:e="currentColor",size:a=24,strokeWidth:t=2,absoluteStrokeWidth:r,className:o="",children:l,iconNode:u,...n},s)=>(0,Xr.createElement)("svg",{ref:s,...Cc,width:a,height:a,stroke:e,strokeWidth:r?Number(t)*24/Number(a):t,className:Xl("lucide",o),...n},[...u.map(([f,g])=>(0,Xr.createElement)(f,g)),...Array.isArray(l)?l:[l]]));/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var w=(e,a)=>{let t=(0,jl.forwardRef)(({className:r,...o},l)=>(0,jl.createElement)(Sc,{ref:l,iconNode:a,className:Xl(`lucide-${vc(e)}`,r),...o}));return t.displayName=`${e}`,t};/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Ja=w("Album",[["rect",{width:"18",height:"18",x:"3",y:"3",rx:"2",ry:"2",key:"1m3agn"}],["polyline",{points:"11 3 11 11 14 8 17 11 17 3",key:"1wcwz3"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Ot=w("ArrowLeft",[["path",{d:"m12 19-7-7 7-7",key:"1l729n"}],["path",{d:"M19 12H5",key:"x3x0zl"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var jr=w("ArrowUpDown",[["path",{d:"m21 16-4 4-4-4",key:"f6ql7i"}],["path",{d:"M17 20V4",key:"1ejh1v"}],["path",{d:"m3 8 4-4 4 4",key:"11wl7u"}],["path",{d:"M7 4v16",key:"1glfcx"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Kr=w("CheckCheck",[["path",{d:"M18 6 7 17l-5-5",key:"116fxf"}],["path",{d:"m22 10-7.5 7.5L13 16",key:"ke71qq"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Yr=w("Check",[["path",{d:"M20 6 9 17l-5-5",key:"1gmf2c"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Zr=w("ChevronDown",[["path",{d:"m6 9 6 6 6-6",key:"qrunsl"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Qr=w("ChevronLeft",[["path",{d:"m15 18-6-6 6-6",key:"1wnfg3"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var $r=w("ChevronRight",[["path",{d:"m9 18 6-6-6-6",key:"mthhwq"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var sa=w("CircleCheck",[["circle",{cx:"12",cy:"12",r:"10",key:"1mglay"}],["path",{d:"m9 12 2 2 4-4",key:"dzmm74"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Et=w("Circle",[["circle",{cx:"12",cy:"12",r:"10",key:"1mglay"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Rt=w("Copy",[["rect",{width:"14",height:"14",x:"8",y:"8",rx:"2",ry:"2",key:"17jyea"}],["path",{d:"M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2",key:"zix9uf"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var zt=w("Download",[["path",{d:"M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4",key:"ih7n3h"}],["polyline",{points:"7 10 12 15 17 10",key:"2ggqvy"}],["line",{x1:"12",x2:"12",y1:"15",y2:"3",key:"1vk2je"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Jr=w("Film",[["rect",{width:"18",height:"18",x:"3",y:"3",rx:"2",key:"afitv7"}],["path",{d:"M7 3v18",key:"bbkbws"}],["path",{d:"M3 7.5h4",key:"zfgn84"}],["path",{d:"M3 12h18",key:"1i2n21"}],["path",{d:"M3 16.5h4",key:"1230mu"}],["path",{d:"M17 3v18",key:"in4fa5"}],["path",{d:"M17 7.5h4",key:"myr1c1"}],["path",{d:"M17 16.5h4",key:"go4c1d"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var bt=w("FolderInput",[["path",{d:"M2 9V5a2 2 0 0 1 2-2h3.9a2 2 0 0 1 1.69.9l.81 1.2a2 2 0 0 0 1.67.9H20a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2v-1",key:"fm4g5t"}],["path",{d:"M2 13h10",key:"pgb2dq"}],["path",{d:"m9 16 3-3-3-3",key:"6m91ic"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var eo=w("FolderPlus",[["path",{d:"M12 10v6",key:"1bos4e"}],["path",{d:"M9 13h6",key:"1uhe8q"}],["path",{d:"M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2Z",key:"1kt360"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var et=w("Heart",[["path",{d:"M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z",key:"c3ymky"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var ao=w("ImageOff",[["line",{x1:"2",x2:"22",y1:"2",y2:"22",key:"a6p6uj"}],["path",{d:"M10.41 10.41a2 2 0 1 1-2.83-2.83",key:"1bzlo9"}],["line",{x1:"13.5",x2:"6",y1:"13.5",y2:"21",key:"1q0aeu"}],["line",{x1:"18",x2:"21",y1:"12",y2:"15",key:"5mozeu"}],["path",{d:"M3.59 3.59A1.99 1.99 0 0 0 3 5v14a2 2 0 0 0 2 2h14c.55 0 1.052-.22 1.41-.59",key:"mmje98"}],["path",{d:"M21 15V5a2 2 0 0 0-2-2H9",key:"43el77"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var to=w("Image",[["rect",{width:"18",height:"18",x:"3",y:"3",rx:"2",ry:"2",key:"1m3agn"}],["circle",{cx:"9",cy:"9",r:"2",key:"af1f0g"}],["path",{d:"m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21",key:"1xmnt7"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var qt=w("Images",[["path",{d:"M18 22H4a2 2 0 0 1-2-2V6",key:"pblm9e"}],["path",{d:"m22 13-1.296-1.296a2.41 2.41 0 0 0-3.408 0L11 18",key:"nf6bnh"}],["circle",{cx:"12",cy:"8",r:"2",key:"1822b1"}],["rect",{width:"16",height:"16",x:"6",y:"2",rx:"2",key:"12espp"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var ro=w("Info",[["circle",{cx:"12",cy:"12",r:"10",key:"1mglay"}],["path",{d:"M12 16v-4",key:"1dtifu"}],["path",{d:"M12 8h.01",key:"e9boi3"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var oo=w("LayoutGrid",[["rect",{width:"7",height:"7",x:"3",y:"3",rx:"1",key:"1g98yp"}],["rect",{width:"7",height:"7",x:"14",y:"3",rx:"1",key:"6d4xhi"}],["rect",{width:"7",height:"7",x:"14",y:"14",rx:"1",key:"nxv5o0"}],["rect",{width:"7",height:"7",x:"3",y:"14",rx:"1",key:"1bb6yr"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Ht=w("LogOut",[["path",{d:"M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4",key:"1uf3rs"}],["polyline",{points:"16 17 21 12 16 7",key:"1gabdz"}],["line",{x1:"21",x2:"9",y1:"12",y2:"12",key:"1uyos4"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var lo=w("Moon",[["path",{d:"M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z",key:"a7tn18"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var uo=w("Palette",[["circle",{cx:"13.5",cy:"6.5",r:".5",fill:"currentColor",key:"1okk4w"}],["circle",{cx:"17.5",cy:"10.5",r:".5",fill:"currentColor",key:"f64h9f"}],["circle",{cx:"8.5",cy:"7.5",r:".5",fill:"currentColor",key:"fotxhn"}],["circle",{cx:"6.5",cy:"12.5",r:".5",fill:"currentColor",key:"qy21gx"}],["path",{d:"M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10c.926 0 1.648-.746 1.648-1.688 0-.437-.18-.835-.437-1.125-.29-.289-.438-.652-.438-1.125a1.64 1.64 0 0 1 1.668-1.668h1.996c3.051 0 5.555-2.503 5.555-5.554C21.965 6.012 17.461 2 12 2z",key:"12rzf8"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Ut=w("Pencil",[["path",{d:"M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z",key:"1a8usu"}],["path",{d:"m15 5 4 4",key:"1mk7zo"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var no=w("Play",[["polygon",{points:"6 3 20 12 6 21 6 3",key:"1oa8hb"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var so=w("Plus",[["path",{d:"M5 12h14",key:"1ays0h"}],["path",{d:"M12 5v14",key:"s699le"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var io=w("RefreshCw",[["path",{d:"M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8",key:"v9h5vc"}],["path",{d:"M21 3v5h-5",key:"1q7to0"}],["path",{d:"M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16",key:"3uifl3"}],["path",{d:"M8 16H3v5",key:"1cv678"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var fo=w("Search",[["circle",{cx:"11",cy:"11",r:"8",key:"4ej97u"}],["path",{d:"m21 21-4.3-4.3",key:"1qie3q"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var co=w("Sun",[["circle",{cx:"12",cy:"12",r:"4",key:"4exip2"}],["path",{d:"M12 2v2",key:"tus03m"}],["path",{d:"M12 20v2",key:"1lh1kg"}],["path",{d:"m4.93 4.93 1.41 1.41",key:"149t6j"}],["path",{d:"m17.66 17.66 1.41 1.41",key:"ptbguv"}],["path",{d:"M2 12h2",key:"1t8f8n"}],["path",{d:"M20 12h2",key:"1q8mjw"}],["path",{d:"m6.34 17.66-1.41 1.41",key:"1m8zz5"}],["path",{d:"m19.07 4.93-1.41 1.41",key:"1shlcs"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var Nt=w("Trash2",[["path",{d:"M3 6h18",key:"d0wm0j"}],["path",{d:"M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6",key:"4alrt4"}],["path",{d:"M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2",key:"v07s0e"}],["line",{x1:"10",x2:"10",y1:"11",y2:"17",key:"1uufr5"}],["line",{x1:"14",x2:"14",y1:"11",y2:"17",key:"xtxkd"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var po=w("Upload",[["path",{d:"M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4",key:"ih7n3h"}],["polyline",{points:"17 8 12 3 7 8",key:"t8dd8p"}],["line",{x1:"12",x2:"12",y1:"3",y2:"15",key:"widbto"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var mo=w("Wifi",[["path",{d:"M12 20h.01",key:"zekei9"}],["path",{d:"M2 8.82a15 15 0 0 1 20 0",key:"dnpr2z"}],["path",{d:"M5 12.859a10 10 0 0 1 14 0",key:"1x1e6c"}],["path",{d:"M8.5 16.429a5 5 0 0 1 7 0",key:"1bycff"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var _t=w("X",[["path",{d:"M18 6 6 18",key:"1bl5f8"}],["path",{d:"m6 6 12 12",key:"d8bk6v"}]]);/**
 * @license lucide-react v0.468.0 - ISC
 *
 * This source code is licensed under the ISC license.
 * See the LICENSE file in the root directory of this source tree.
 */var wc=`* {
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
  position: relative;
  z-index: 40;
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
  padding: 4px 14px 16px;
  min-height: 0;
  gap: 14px;
  position: relative;
  z-index: 20;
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
  color: var(--md-sys-color-on-primary);
  font-weight: 600;
}

.app.dark nav button.active {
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
  flex: 1;
  min-height: 0;
  margin-top: 0;
  border-top: 0;
  padding: 10px 6px 10px;
  border-radius: 24px;
  background: color-mix(in srgb, var(--pane) 78%, transparent);
  border: 1px solid var(--line);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.short-list {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  overflow-x: hidden;
  display: flex;
  flex-direction: column;
  gap: 3px;
  padding: 4px 4px 18px;
  scrollbar-width: thin;
  scrollbar-color: transparent transparent;
  -webkit-mask-image: linear-gradient(to bottom, #000 86%, transparent 100%);
  mask-image: linear-gradient(to bottom, #000 86%, transparent 100%);
}

.short:hover .short-list {
  scrollbar-color: var(--md-sys-color-outline-variant) transparent;
}

.short-list::-webkit-scrollbar {
  width: 5px;
}

.short-list::-webkit-scrollbar-track {
  background: transparent;
}

.short-list::-webkit-scrollbar-thumb {
  background: transparent;
  border-radius: 99px;
}

.short:hover .short-list::-webkit-scrollbar-thumb {
  background: var(--md-sys-color-outline-variant);
}

.cap {
  font-size: 12.5px;
  font-weight: 650;
  letter-spacing: 0.25px;
  color: var(--md-sys-color-on-surface-variant);
  padding: 0 6px 4px 12px;
  justify-content: space-between;
  min-height: 36px;
  flex-shrink: 0;
}

.short-list button {
  justify-content: flex-start;
  padding: 5px 10px 5px 7px;
  gap: 10px;
  font-size: 13.5px;
  font-weight: 500;
  min-height: 46px;
  border-radius: 14px;
  color: var(--md-sys-color-on-surface);
  flex-shrink: 0;
}

.short-list .selected {
  background: var(--tint);
  color: var(--md-sys-color-primary);
  font-weight: 650;
}

.short-list img {
  width: 34px;
  height: 34px;
  border-radius: 10px;
  object-fit: cover;
  flex-shrink: 0;
}

.short-list small {
  margin-left: auto;
  padding: 2px 8px;
  border-radius: 99px;
  font-size: 11.5px;
  font-weight: 600;
  background: color-mix(in srgb, var(--md-sys-color-on-surface) 8%, transparent);
  color: var(--md-sys-color-on-surface-variant);
  flex-shrink: 0;
}

.short-list .selected small {
  background: color-mix(in srgb, var(--md-sys-color-primary) 16%, transparent);
  color: var(--md-sys-color-primary);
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
  margin-top: 0;
  flex-shrink: 0;
  background: var(--md-sys-color-surface-container-high);
  border-radius: var(--md-sys-shape-large);
  padding: 14px 16px;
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
  z-index: 1;
  min-width: 0;
  overflow: hidden;
  padding: 0 28px 0 24px;
  border: 1px solid color-mix(in srgb, var(--md-sys-color-outline-variant) 45%, transparent);
}

.app.dark main {
  background: var(--pane);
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
  font: 600 17px/1.25 "Roboto","Segoe UI",system-ui,sans-serif;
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
  z-index: 90;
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
  z-index: 70;
  background: rgba(14, 6, 27, 0.56);
  backdrop-filter: blur(4px);
}

.viewer {
  z-index: 50;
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

.vtop button.danger:hover:not(:disabled) {
  background: rgba(255, 84, 84, 0.24);
  color: #ffb4ab;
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

/* The local dashboard keeps its own device preferences. */
.app {
  --md-sys-shape-small: 12px;
  --line: color-mix(in srgb,var(--md-sys-color-outline) 22%,transparent);
  --pane: color-mix(in srgb,var(--md-sys-color-surface-container-lowest) 72%,transparent);
  --tint: color-mix(in srgb,var(--md-sys-color-primary) 14%,transparent);
  --wash: var(--md-sys-color-surface);
  background: var(--wash);
}
.app.dark { color-scheme:dark; }
.app.glass {
  --wash:
    radial-gradient(ellipse 70% 55% at 12% 4%, rgba(168, 208, 255, 0.72), transparent 62%),
    radial-gradient(ellipse 60% 50% at 90% 34%, rgba(249, 237, 222, 0.78), transparent 60%),
    radial-gradient(ellipse 70% 55% at 22% 96%, rgba(186, 212, 245, 0.68), transparent 62%),
    linear-gradient(150deg, #dce6f4 0%, #e7eef8 48%, #d7e3f3 100%);
  --md-sys-color-surface: #e6eef8;
  --md-sys-color-surface-container-lowest: #ffffff;
  --md-sys-color-surface-container-low: #f2f6fc;
  --md-sys-color-surface-container: #e9f0fa;
  --md-sys-color-surface-container-high: #dde7f4;
  --md-sys-color-surface-container-highest: #d1deee;
  --md-sys-color-on-surface: #0f172a;
  --md-sys-color-on-surface-variant: #334155;
  --md-sys-color-primary: #1d5fd6;
  --md-sys-color-on-primary: #ffffff;
  --md-sys-color-primary-container: #d8e7ff;
  --md-sys-color-on-primary-container: #0f2f6b;
  --md-sys-color-secondary: #334155;
  --md-sys-color-secondary-container: #e0eaf7;
  --md-sys-color-on-secondary-container: #0f172a;
  --md-sys-color-tertiary: #be185d;
  --md-sys-color-on-tertiary: #ffffff;
  --md-sys-color-tertiary-container: #fce7f3;
  --md-sys-color-on-tertiary-container: #831843;
  --md-sys-color-outline: #64748b;
  --md-sys-color-outline-variant: #bdcce0;
  --md-sys-color-inverse-surface: #0f172a;
  --md-sys-color-inverse-on-surface: #f8fafc;
  --pane: rgba(255, 255, 255, 0.46);
  --line: rgba(255, 255, 255, 0.82);
  --tint: rgba(29, 95, 214, 0.14);
}
.app.glass.dark {
  --wash: radial-gradient(ellipse at 6% 0%,#193959,transparent 54%),linear-gradient(138deg,#0c1424 45%,#1b2342);
  --md-sys-color-surface:#0f182a;
  --md-sys-color-surface-container-lowest:#0a1120;
  --md-sys-color-surface-container-low:#131e33;
  --md-sys-color-surface-container:#19263f;
  --md-sys-color-surface-container-high:#21304b;
  --md-sys-color-surface-container-highest:#2b3c5a;
  --md-sys-color-on-surface:#f1f6ff;
  --md-sys-color-on-surface-variant:#b2c4e0;
  --md-sys-color-primary:#9ec5ff;
  --md-sys-color-on-primary:#072452;
  --md-sys-color-primary-container:#1d447b;
  --md-sys-color-on-primary-container:#e3efff;
  --md-sys-color-secondary:#a8bfd9;
  --md-sys-color-secondary-container:#284166;
  --md-sys-color-on-secondary-container:#e4eeff;
  --md-sys-color-tertiary:#8fd3ff;
  --md-sys-color-on-tertiary:#06314a;
  --md-sys-color-tertiary-container:#164b6e;
  --md-sys-color-on-tertiary-container:#d4f0ff;
  --md-sys-color-outline:#7c91b0;
  --md-sys-color-outline-variant:rgba(255,255,255,0.16);
  --md-sys-color-inverse-surface:#e9f1ff;
  --md-sys-color-inverse-on-surface:#142138;
  --pane: rgba(17,26,44,0.58);
  --line: rgba(255,255,255,0.14);
  --tint: color-mix(in srgb,var(--md-sys-color-primary) 20%,transparent);
}
.app.forest {
  --wash: radial-gradient(ellipse at 10% 0%,#c7edd5,transparent 52%),#e7f4eb;
  --md-sys-color-surface:#e9f5ed;
  --md-sys-color-surface-container-lowest:#fafffc;
  --md-sys-color-surface-container-low:#eff9f2;
  --md-sys-color-surface-container:#e4f2e8;
  --md-sys-color-surface-container-high:#daeae0;
  --md-sys-color-surface-container-highest:#cde4d6;
  --md-sys-color-on-surface:#10251c;
  --md-sys-color-on-surface-variant:#3f5b4e;
  --md-sys-color-primary:#136647;
  --md-sys-color-on-primary:#ffffff;
  --md-sys-color-primary-container:#bcebd2;
  --md-sys-color-on-primary-container:#063926;
  --md-sys-color-secondary:#4a6357;
  --md-sys-color-secondary-container:#cde6d8;
  --md-sys-color-on-secondary-container:#0d2c1e;
  --md-sys-color-tertiary:#2b6a4f;
  --md-sys-color-on-tertiary:#ffffff;
  --md-sys-color-tertiary-container:#c7ebd8;
  --md-sys-color-on-tertiary-container:#073623;
  --md-sys-color-outline:#627d70;
  --md-sys-color-outline-variant:#b6d1c2;
  --md-sys-color-inverse-surface:#172b22;
  --md-sys-color-inverse-on-surface:#e9f5ed;
  --pane: rgba(250,255,252,0.82);
  --line: rgba(19,102,71,0.14);
  --tint: color-mix(in srgb,var(--md-sys-color-primary) 13%,transparent);
}
.app.dark.forest {
  --wash: radial-gradient(ellipse at 10% 0%,#143829,transparent 55%),#0a1a14;
  --md-sys-color-surface:#0c1e17;
  --md-sys-color-surface-container-lowest:#08140f;
  --md-sys-color-surface-container-low:#10261e;
  --md-sys-color-surface-container:#142f25;
  --md-sys-color-surface-container-high:#1a3b2e;
  --md-sys-color-surface-container-highest:#22493a;
  --md-sys-color-on-surface:#e9f8ef;
  --md-sys-color-on-surface-variant:#a8cbb8;
  --md-sys-color-primary:#86dcb1;
  --md-sys-color-on-primary:#053423;
  --md-sys-color-primary-container:#1c533e;
  --md-sys-color-on-primary-container:#c6f7dd;
  --md-sys-color-secondary:#9cc4ae;
  --md-sys-color-secondary-container:#204736;
  --md-sys-color-on-secondary-container:#d4f3e2;
  --md-sys-color-tertiary:#72d4c2;
  --md-sys-color-on-tertiary:#04332c;
  --md-sys-color-tertiary-container:#134f45;
  --md-sys-color-on-tertiary-container:#b8f5ea;
  --md-sys-color-outline:#6c8f7d;
  --md-sys-color-outline-variant:rgba(147,219,184,0.16);
  --md-sys-color-inverse-surface:#e6f6ec;
  --md-sys-color-inverse-on-surface:#11261e;
  --pane: rgba(16,38,30,0.82);
  --line: rgba(147,219,184,0.16);
  --tint: color-mix(in srgb,var(--md-sys-color-primary) 18%,transparent);
}
.brand img {
  clip-path:polygon(7% 28.5%,22% 29%,37% 32%,45.6% 42%,56.6% 26%,72% 20%,86.5% 16%,74% 32%,65% 50.6%,72% 47.8%,73% 39.7%,77.5% 43.8%,81.3% 36.6%,84.4% 44.7%,88% 49%,94% 52%,92.8% 53%,75.6% 56.6%,63% 68.8%,40% 73.4%,34% 77%,22% 79%,10.6% 84%,16% 72%,24% 63%,31% 62%,44% 63%,47.5% 55%,22.5% 48.4%,16% 38%);
}

/* ===== Custom Styled Dropdown ===== */
.dropdown { position: relative; display: inline-flex; align-items: center; z-index: 5; }
.dropdown.open { z-index: 60; }
.dd-trigger {
  min-height: 42px;
  padding: 0 14px;
  border-radius: var(--md-sys-shape-full);
  background: var(--pane);
  border: 1px solid var(--line);
  color: var(--md-sys-color-on-surface);
  font-size: 14px;
  font-weight: 550;
  gap: 8px;
  white-space: nowrap;
}
.dd-trigger:hover:not(:disabled) {
  background: var(--md-sys-color-surface-container-high);
  border-color: color-mix(in srgb,var(--md-sys-color-primary) 35%,var(--line));
}
.dd-chev {
  color: var(--md-sys-color-on-surface-variant);
  transition: transform 0.22s var(--md-sys-motion-spring);
}
.dropdown.open .dd-chev { transform: rotate(180deg); color: var(--md-sys-color-primary); }
.menu-pop {
  position: absolute;
  top: calc(100% + 8px);
  left: 0;
  min-width: 184px;
  padding: 6px;
  border-radius: 20px;
  background: var(--md-sys-color-surface-container-high);
  border: 1px solid var(--line);
  box-shadow: var(--md-sys-elevation-3);
  z-index: 80;
  display: flex;
  flex-direction: column;
  gap: 2px;
  transform-origin: top left;
  animation: m3-menu-in 0.2s var(--md-sys-motion-spring);
}
.menu-pop.right { left: auto; right: 0; transform-origin: top right; }
.glass .menu-pop {
  background: color-mix(in srgb,var(--md-sys-color-surface-container-low) 84%,transparent);
  backdrop-filter: blur(24px) saturate(160%);
}
.menu-item {
  width: 100%;
  justify-content: space-between;
  min-height: 40px;
  padding: 0 14px;
  border-radius: 14px;
  font-size: 14px;
  font-weight: 500;
  color: var(--md-sys-color-on-surface);
  text-align: left;
}
.menu-item:hover:not(:disabled) {
  background: color-mix(in srgb,var(--md-sys-color-primary) 12%,transparent);
}
.menu-item.active {
  background: var(--md-sys-color-primary-container);
  color: var(--md-sys-color-on-primary-container);
  font-weight: 600;
}
@keyframes m3-menu-in {
  from { opacity: 0; transform: translateY(-6px) scale(0.95); }
  to { opacity: 1; transform: translateY(0) scale(1); }
}

.dropdown.look { padding: 0; background: none; min-height: 0; }
.dropdown.sorting { padding: 0; background: none; min-height: 0; }
.dropdown.dialog-dd { width: 100%; margin: 16px auto 12px; }
.dropdown.dialog-dd .dd-trigger {
  width: 100%;
  justify-content: space-between;
  min-height: 48px;
  border-radius: var(--md-sys-shape-medium);
  background: var(--md-sys-color-surface-container-highest);
}
.dropdown.dialog-dd .menu-pop { width: 100%; max-height: 220px; overflow: auto; }

/* ===== Sidebar Sliding Pill ===== */
.app nav {
  position: relative;
  padding: 5px;
  border-radius: 30px;
  gap: 4px;
}
.app nav button {
  position: relative;
  z-index: 1;
  height: 46px;
  min-height: 46px;
}
.app nav button:hover:not(:disabled):not(.active) {
  background: color-mix(in srgb,var(--md-sys-color-on-surface) 7%,transparent);
}
.app nav button.active,
.app nav button.active:hover:not(:disabled) {
  background: transparent;
  color: var(--md-sys-color-on-primary);
}
.nav-pill {
  position: absolute;
  z-index: 0;
  top: 5px;
  left: 5px;
  right: 5px;
  height: 46px;
  border-radius: var(--md-sys-shape-full);
  background: var(--md-sys-color-primary);
  box-shadow: var(--md-sys-elevation-1);
  transform: translateY(calc(var(--tab-index, 0) * 50px));
  transition:
    transform 0.34s var(--md-sys-motion-spring),
    background-color 0.25s ease;
  pointer-events: none;
}

/* ===== Status Card & Logout ===== */
.app .status {
  border-radius: 22px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.status-row { display: flex; flex-direction: column; gap: 2px; }
.logout-btn {
  width: 100%;
  min-height: 38px;
  padding: 0 14px;
  border-radius: var(--md-sys-shape-full);
  background: color-mix(in srgb,var(--md-sys-color-on-surface) 7%,transparent);
  border: 1px solid var(--line);
  color: var(--md-sys-color-on-surface);
  font-size: 13.5px;
  font-weight: 600;
  gap: 7px;
}
.logout-btn:hover:not(:disabled) {
  background: color-mix(in srgb,var(--md-sys-color-error) 14%,transparent);
  border-color: color-mix(in srgb,var(--md-sys-color-error) 35%,transparent);
  color: var(--md-sys-color-error);
}
.logout-head { display: none; }

/* ===== Entrance Animations ===== */
@keyframes gx-card-in {
  from { opacity: 0; transform: translateY(20px) scale(0.95); }
  to { opacity: 1; transform: translateY(0) scale(1); }
}
@keyframes gx-brand-in {
  from { opacity: 0; transform: scale(0.75) translateY(-8px); }
  to { opacity: 1; transform: scale(1) translateY(0); }
}
@keyframes gx-header-in {
  from { opacity: 0; transform: translateY(-12px); }
  to { opacity: 1; transform: translateY(0); }
}
@keyframes gx-aside-in {
  from { opacity: 0; transform: translateX(-16px); }
  to { opacity: 1; transform: translateX(0); }
}
@keyframes gx-main-in {
  from { opacity: 0; transform: translateY(14px) scale(0.985); }
  to { opacity: 1; transform: translateY(0) scale(1); }
}

.app .login{background:var(--wash)}
.app .login form {
  border-radius:36px;
  box-shadow:0 24px 80px #0718441a;
  padding:36px clamp(20px,5vw,42px);
  animation: gx-card-in 0.52s var(--md-sys-motion-spring) both;
}
.login .brand {flex-direction:column;gap:0;font-size:19px}
.login .brand img {
  width:104px;
  height:94px;
  object-fit:cover;
  animation: gx-brand-in 0.6s var(--md-sys-motion-spring) 0.08s both;
}
.login h1 {font-size:30px;font-weight:650;letter-spacing:-1px;margin-top:26px}
.login p {max-width:30ch;margin-inline:auto}
.login input {font-variant-numeric:tabular-nums;border-radius:20px}

.app header { animation: gx-header-in 0.44s var(--md-sys-motion-spring) backwards; }
.app aside { animation: gx-aside-in 0.48s var(--md-sys-motion-spring) 0.06s backwards; }
.app main { animation: gx-main-in 0.5s var(--md-sys-motion-spring) 0.1s backwards; }

.app .primary, .app .primary:hover:not(:disabled) {
  background:var(--md-sys-color-primary);color:var(--md-sys-color-on-primary);
}
.app main,.app .login form,.app .search,.app .status,.app nav,.app .bar {
  background:var(--pane);border:1px solid var(--line)
}
.app.glass :is(main,.short,.bar,nav,.login form,.status,.dd-trigger,.search,.dialog,.menu-pop) {
  backdrop-filter: blur(28px) saturate(210%) brightness(1.05);
  -webkit-backdrop-filter: blur(28px) saturate(210%) brightness(1.05);
  background: linear-gradient(150deg, rgba(255, 255, 255, 0.58), rgba(255, 255, 255, 0.34) 55%, rgba(244, 248, 255, 0.50));
  border: 1px solid rgba(255, 255, 255, 0.82);
  box-shadow:
    inset 0 1.5px 1px rgba(255, 255, 255, 0.96),
    inset 0 -1px 1px rgba(255, 255, 255, 0.35),
    0 1px 2px rgba(15, 35, 70, 0.08),
    0 14px 36px -8px rgba(15, 35, 70, 0.16);
}
.app.glass.dark :is(main,.short,.bar,nav,.login form,.status,.dd-trigger,.search,.dialog,.menu-pop) {
  backdrop-filter: blur(24px) saturate(155%);
  -webkit-backdrop-filter: blur(24px) saturate(155%);
  background: var(--pane);
  border: 1px solid var(--line);
  box-shadow: inset 0 1px rgba(255, 255, 255, 0.14), 0 10px 28px rgba(0, 0, 0, 0.28);
}
.app.glass :is(.dialog,.menu-pop) {
  background: rgba(255, 255, 255, 0.78);
}
.app.glass.dark .dialog {
  background: color-mix(in srgb, var(--md-sys-color-surface) 88%, transparent);
}
.fav-thumb {
  width: 34px;
  height: 34px;
  border-radius: 10px;
  display: grid;
  place-items: center;
  flex-shrink: 0;
  background: linear-gradient(135deg, var(--md-sys-color-tertiary-container), var(--md-sys-color-primary-container));
  color: var(--md-sys-color-on-tertiary-container);
}
.album.fav-card > div {
  background: linear-gradient(135deg, var(--md-sys-color-tertiary-container), var(--md-sys-color-primary-container));
  color: var(--md-sys-color-on-tertiary-container);
}
.fav-dot {
  position: absolute;
  left: 8px;
  bottom: 8px;
  width: 24px;
  height: 24px;
  border-radius: 99px;
  display: grid;
  place-items: center;
  background: rgba(15, 10, 24, 0.62);
  backdrop-filter: blur(4px);
  color: #ff85b3;
  pointer-events: none;
}
.app .search {height:48px;min-width:0}
.app .heading h1{font-weight:650;letter-spacing:-.8px}
.app .short .selected {background:var(--tint)}
.app .short img {border-radius:10px}
.app .bar {overflow-x:auto;background:color-mix(in srgb,var(--md-sys-color-surface-container-high) 88%,transparent)}
@media(prefers-reduced-motion:reduce){
  .app header,.app aside,.app main,.app .login form,.login .brand img,.nav-pill,.menu-pop,.dd-chev {
    animation:none!important;transition:none!important;
  }
}
@media(max-width:1060px){
  .dropdown.look .dd-trigger {width:44px;justify-content:center;padding:0}
  .dropdown.look .dd-label,.dropdown.look .dd-chev {display:none}
  .logout-head {display:inline-flex}
}
@media(max-width:660px){
  .app header {flex-wrap:wrap;gap:6px;padding:6px 10px 10px}
  .app .brand {gap:5px;min-width:0}
  .app header .brand img{width:38px;height:38px}
  .app .tools button,.app .tools .dd-trigger {padding:0;width:39px;min-height:40px}
  .app .tools .primary {padding:0 12px;width:auto}
  .app .search {flex-basis:100%;height:42px}
  .app aside{background:transparent;border:0;padding:8px 12px calc(9px + env(safe-area-inset-bottom,0px))}
  .app nav {
    margin:auto;
    width:min(100%,292px);
    display:grid;
    grid-template-columns:repeat(4,1fr);
    gap:0;
    border-radius:99px;
    box-shadow:0 5px 16px #101a3520;
  }
  .app nav button {min-width:0;border-radius:99px;justify-content:center;min-height:48px;height:48px;padding:0}
  .app nav button span {display:none}
  .nav-pill {
    top:5px;
    bottom:5px;
    left:5px;
    right:auto;
    height:auto;
    width:calc((100% - 10px) / 4);
    transform:translateX(calc(var(--tab-index, 0) * 100%));
  }
  .app main {border-radius:22px;margin:0 5px}
  .app .head {gap:6px;flex-wrap:wrap}
  .app .controls {margin-left:auto}
  .app .heading {flex:1}
  .app .heading h1{overflow-wrap:anywhere}
}
`;var Re="__favorit__",Dc=document.createElement("style");Dc.textContent=wc;document.head.append(Dc);var kc=new Intl.DateTimeFormat("id-ID",{weekday:"long",day:"numeric",month:"long",year:"numeric"}),fh=e=>e>=1073741824?(e/1073741824).toFixed(1)+" GB":e>=1048576?(e/1048576).toFixed(1)+" MB":Math.ceil(e/1024)+" KB",ch=e=>Math.floor(e/60)+":"+String(e%60).padStart(2,"0"),vs=e=>e.split("/").filter(Boolean).at(-1)||e,Vt=(e,a)=>"/"+e+"?"+new URLSearchParams(a),q=({icon:e,text:a,onClick:t,cls:r="",children:o,disabled:l})=>d.default.createElement("button",{className:r,title:a,"aria-label":a,onClick:t,disabled:l},d.default.createElement(e,{size:21,strokeWidth:1.85}),o);function Pc(){return d.default.createElement("div",{className:"brand"},d.default.createElement("img",{src:Hs,width:"48",height:"48",alt:""}),"Gapix")}function Cs({icon:e,value:a,options:t,onChange:r,label:o,cls:l="",align:u="left",name:n=""}){let[s,f]=(0,d.useState)(!1),g=(0,d.useRef)(),x=t.find(h=>String(h.value)===String(a))||t[0];return(0,d.useEffect)(()=>{if(!s)return;let h=I=>{g.current&&!g.current.contains(I.target)&&f(!1)},C=I=>{I.key==="Escape"&&(I.stopPropagation(),f(!1))};return document.addEventListener("pointerdown",h),document.addEventListener("keydown",C,!0),()=>{document.removeEventListener("pointerdown",h),document.removeEventListener("keydown",C,!0)}},[s]),d.default.createElement("div",{className:"dropdown "+l+(s?" open":""),ref:g},n&&d.default.createElement("input",{type:"hidden",name:n,value:a}),d.default.createElement("button",{type:"button",className:"dd-trigger","aria-label":o,title:o,"aria-haspopup":"listbox","aria-expanded":s,onClick:()=>f(h=>!h)},e&&d.default.createElement(e,{size:18,strokeWidth:1.85}),d.default.createElement("span",{className:"dd-label"},x?.label??""),d.default.createElement(Zr,{size:16,strokeWidth:2,className:"dd-chev"})),s&&d.default.createElement("div",{className:"menu-pop"+(u==="right"?" right":""),role:"listbox","aria-label":o},t.map(h=>{let C=String(h.value)===String(a);return d.default.createElement("button",{type:"button",role:"option","aria-selected":C,key:String(h.value),className:"menu-item"+(C?" active":""),onClick:()=>{r(h.value),f(!1)}},d.default.createElement("span",null,h.label),C&&d.default.createElement(Yr,{size:16,strokeWidth:2.3}))})))}function Ss({a:e}){let[a,t]=(0,d.useState)(!1);return a?d.default.createElement(ao,null):d.default.createElement("img",{draggable:"false",loading:"lazy",decoding:"async",src:Vt("thumb",{id:e[0]}),onError:()=>t(!0),alt:e[1]})}function Ac(e,a){try{return localStorage.getItem(e)||a}catch{return a}}function ph(){let[e,a]=(0,d.useState)(null),[t,r]=(0,d.useState)(""),[o,l]=(0,d.useState)(""),[u,n]=(0,d.useState)("Galeri"),[s,f]=(0,d.useState)(""),[g,x]=(0,d.useState)(0),[h,C]=(0,d.useState)(174),[I,S]=(0,d.useState)(new Set),[R,c]=(0,d.useState)(-1),[i,p]=(0,d.useState)(!1),[L,P]=(0,d.useState)(()=>Ac("gapix.mode","dark")!=="light"),[M,D]=(0,d.useState)(()=>Ac("gapix.style","glass")),[F,Y]=(0,d.useState)(""),[T,ue]=(0,d.useState)(""),[at,Kl]=(0,d.useState)(""),[ws,ks]=(0,d.useState)(!1),[Wt,Gt]=(0,d.useState)(!0),[tt,Fc]=(0,d.useState)(1),[Xt,Yl]=(0,d.useState)(0),[ho,Bc]=(0,d.useState)(800),[Tc,Ps]=(0,d.useState)("Pictures/Gapix/"),[Zl,Ql]=(0,d.useState)(null),Ta=(0,d.useRef)(-1),As=(0,d.useRef)(),Ms=(0,d.useRef)(),jt=(0,d.useRef)(),Ds=(0,d.useRef)(0);(0,d.useEffect)(()=>{try{localStorage.setItem("gapix.mode",L?"dark":"light"),localStorage.setItem("gapix.style",M)}catch{}},[L,M]);let Kt=e?.rows||[],Oa=e?.edit,Ea=m=>{clearTimeout(As.current),Y(m),As.current=setTimeout(()=>Y(""),4900)};async function Yt(m,v={},A,B={}){let z=await fetch(Vt(m,v),m==="list"?{}:{method:"POST",headers:{"X-Local":"1",...B},body:A}).catch(()=>{throw Error("Sesi terputus. Periksa alamat Wi-Fi dan buka kembali dari HP.")});if(z.status===401)throw a(null),c(-1),ue(""),Error(m==="login"?"PIN keliru. Periksa kembali PIN di HP.":"");if(!z.ok)throw Error(await z.text());if(m==="list")return z.json()}async function Fs(){try{await Yt("logout")}catch{}a(null),S(new Set),c(-1),ue(""),f(""),n("Galeri"),l(""),Gt(!1),r(""),Ea("Keluar dari sesi Share Live.")}async function go(){let m=++Ds.current;Gt(!0);try{let v=await Yt("list");m===Ds.current&&(a(v),S(new Set),r(""))}catch(v){r(v.message),v.message&&Ea(v.message)}finally{Gt(!1)}}(0,d.useEffect)(()=>{go()},[]),(0,d.useEffect)(()=>{if(!e)return;let m=jt.current,v=()=>{Fc(m.clientWidth),Bc(m.clientHeight)},A=new ResizeObserver(v);return A.observe(m),v(),()=>A.disconnect()},[!!e]);let $l=(0,d.useMemo)(()=>new Set(e?.favorites||[]),[e]),xo=(0,d.useMemo)(()=>Kt.filter(m=>$l.has(m[0])),[Kt,$l]),Zt=(0,d.useMemo)(()=>{let m=new Map((e?.albums||[]).map(v=>[v,[]]));for(let v of Kt)m.has(v[5])||m.set(v[5],[]),m.get(v[5]).push(v);return[...m].sort((v,A)=>A[1].length-v[1].length)},[e]),ve=u==="Album"&&!s,W=(0,d.useMemo)(()=>{let m=B=>B.toLowerCase().includes(o.toLowerCase().trim());if(ve)return[[Re,xo],...Zt].filter(([z])=>m(z===Re?"Favorit":z));let A=(s===Re?xo:Kt).filter(B=>(!s||s===Re||B[5]===s)&&(u!=="Video"||B[2].startsWith("video/"))&&(u!=="Foto"||B[2].startsWith("image/"))&&(m(B[1])||m(B[5])));return g===1&&A.reverse(),g===2&&A.sort((B,z)=>z[3]-B[3]),g===3&&A.sort((B,z)=>B[1].localeCompare(z[1])),A},[e,s,o,u,g,xo,Zt]),We=m=>{p(!1),ks(!1),c(m<0?-1:m%Math.max(1,W.length))},Lo=()=>{S(new Set),Ta.current=-1,jt.current?.scrollTo(0,0),Yl(0)};function Qt(m,v=""){n(m),f(v),l(""),Lo()}let Jl=!!W.length&&I.size===W.length,Bs=()=>{Ta.current=-1,S(Jl?new Set:new Set(W.map(m=>m[0])))},Oc=m=>{let v=new Set(I),A=m.every(B=>v.has(B));for(let B of m)A?v.delete(B):v.add(B);S(v)},Ts=(m,v)=>{v.stopPropagation();let A=new Set(I);if(v.shiftKey&&Ta.current>=0)for(let B=Math.min(m,Ta.current);B<=Math.max(m,Ta.current);B++)W[B]&&A.add(W[B][0]);else{let B=W[m][0];A.has(B)?A.delete(B):A.add(B)}Ta.current=m,S(A)};function Os(m){if(m.length>200)return Ea("Gunakan maksimal 200 file per ZIP.");let v=document.createElement("a");v.href=m.length===1?Vt("file",{id:m[0],save:1}):Vt("zip",{keys:m.join(",")}),v.download="",v.click()}function Qe(m,v=null){Ql(v),(m==="copy"||m==="move")&&Ps(bs[0]?.value||"Pictures/Gapix/"),ue(m)}async function Es(m,v={},A=[]){if(at)return;let B=Zl??[...I],z=m==="delete"&&R>=0&&te&&B.includes(te[0]),Ra=W.length,za=R;ue(""),Ql(null);let ia=0;try{if(A.length)for(let $t of A)Kl("Mengunggah "+(ia+1)+" dari "+A.length+" \xB7 "+$t.name),await Yt("upload",{name:$t.name,dest:s},$t),ia++;else{if(B.length>400)throw Error("Pilih maksimal 400 file.");Kl(["move","rename","delete"].includes(m)?"Buka Gapix di HP untuk menyetujui jika diminta\u2026":"Memproses\u2026"),await Yt(m,{keys:B.join(","),...v})}Ea(m==="new"?"Album siap. Tambahkan media agar tersimpan di HP.":"Selesai"),z&&(Ra<=1?We(-1):We(Math.min(za,Ra-2)))}catch($t){Ea((ia?ia+" berhasil. ":"")+$t.message)}finally{Kl(""),await go()}}function Ec(m){let v=/\.(jpe?g|png|webp|gif|heic|heif|avif|bmp|dng)$/i.test(m.name||""),A=(m.type||"").toLowerCase(),B=!A||A.startsWith("image/")&&!A.includes("svg");return v&&B}function Rs(m){if(!Oa||!m.length)return;let v=[...m],A=v.filter(Ec),B=v.length-A.length;if(!A.length){Ea("Hanya file gambar yang dapat diunggah (bukan PDF atau dokumen lain).");return}B>0&&Ea(B+" file non-gambar dilewati. Hanya gambar yang diunggah."),confirm("Unggah "+A.length+" gambar ke "+(s||"Pictures/Gapix/")+"?")&&Es("upload",{},A)}(0,d.useEffect)(()=>{function m(v){if(!(!e||at)){if(!T&&R<0&&!ve&&(v.ctrlKey||v.metaKey)&&v.key.toLowerCase()==="a"&&!["INPUT","SELECT","TEXTAREA"].includes(v.target.tagName)){v.preventDefault(),Bs();return}v.key==="Escape"&&(T?ue(""):R>=0?We(-1):S(new Set)),R>=0&&v.target.tagName!=="VIDEO"&&(v.key==="ArrowLeft"&&We((R+W.length-1)%W.length),v.key==="ArrowRight"&&We(R+1))}}return window.addEventListener("keydown",m),()=>window.removeEventListener("keydown",m)});let yo=ve?16:4,Io=Math.max(1,Math.floor((tt+yo)/(ve?tt<560?145:215:Math.min(h,tt<560?107:h)))),da=(tt-(Io-1)*yo)/Io,vo=(0,d.useMemo)(()=>{if(tt<=1)return{lines:[],total:0};let m=[],v=0,A="",B=[],z=null;for(let Ra=0;Ra<W.length;Ra++){let za=W[Ra],ia=ve||g>1?"":za[4]?new Date(za[4]).toDateString():"Tanpa tanggal";ia!==A&&(A=ia,B=[],z={top:v,label:za[4]?kc.format(za[4]):ia,ids:[]},m.push(z),v+=52),(!B.length||B.length===Io)&&(B=[],m.push({top:v,row:B}),v+=da+yo+(ve?60:0)),B.push(Ra),z&&z.ids.push(za[0])}return{lines:m,total:v}},[W,da,g,Io,tt]),te=W[R],eu=Math.max(0,vo.total+98-ho),[Rc,Co]=(0,d.useState)(!1),zc=()=>{let m=vo.lines.find(A=>A.row&&A.top+da>Xt),v=W[m?.row[0]??W.length-1];return v?.[4]?new Date(v[4]).toLocaleDateString("id-ID",{month:"long",year:"numeric"}):""};(0,d.useEffect)(()=>{let m=jt.current;if(!m)return;let v=A=>{A.ctrlKey&&(A.preventDefault(),C(B=>Math.min(310,Math.max(122,B-Math.sign(A.deltaY)*16))))};return m.addEventListener("wheel",v,{passive:!1}),()=>m.removeEventListener("wheel",v)},[!!e]);let zs=[["Galeri",qt],["Foto",to],["Video",Jr],["Album",Ja]],bc=Math.max(0,zs.findIndex(([m])=>m===u)),qc=[{value:"expressive",label:"Expressive"},{value:"glass",label:"Liquid Glass"},{value:"forest",label:"Hutan"}],Hc=[{value:0,label:"Terbaru"},{value:1,label:"Terlama"},{value:2,label:"Terbesar"},{value:3,label:"Nama"}],bs=(0,d.useMemo)(()=>[...new Set(["Pictures/Gapix/",...Zt.map(m=>m[0])])].filter(m=>m!==Re).map(m=>({value:m,label:m})),[Zt]);return d.default.createElement("div",{className:"app "+M+(L?" dark":""),onDragOver:m=>m.preventDefault(),onDrop:m=>{m.preventDefault(),Rs(m.dataTransfer.files)}},e?d.default.createElement(d.default.Fragment,null,d.default.createElement("header",null,d.default.createElement(Pc,null),d.default.createElement("label",{className:"search"},d.default.createElement(fo,null),d.default.createElement("input",{type:"text",value:o,onChange:m=>{l(m.target.value),Lo()},placeholder:ve?"Cari album":"Telusuri foto, video, dan album"}),o&&d.default.createElement(q,{icon:_t,text:"Kosongkan",onClick:()=>{l(""),Lo()}})),d.default.createElement("div",{className:"tools"},d.default.createElement(q,{icon:io,text:"Muat ulang",cls:Wt?"spin":"",onClick:()=>go()}),d.default.createElement(Cs,{cls:"look",icon:uo,label:"Gaya tampilan",align:"right",value:M,options:qc,onChange:m=>D(m)}),d.default.createElement(q,{icon:L?co:lo,text:"Ubah tema",onClick:()=>P(!L)}),d.default.createElement(q,{icon:Ht,text:"Keluar",cls:"logout-head",onClick:Fs}),Oa&&d.default.createElement(q,{icon:po,text:"Unggah",cls:"primary",onClick:()=>Ms.current.click()},d.default.createElement("span",null,"Unggah")))),d.default.createElement("aside",null,d.default.createElement("nav",{role:"navigation","aria-label":"Menu utama",style:{"--tab-index":bc}},d.default.createElement("span",{className:"nav-pill","aria-hidden":"true"}),zs.map(([m,v])=>d.default.createElement(q,{key:m,icon:v,text:m,cls:u===m?"active":"",onClick:()=>Qt(m)},d.default.createElement("span",null,m==="Album"?"Folder":m)))),d.default.createElement("div",{className:"short"},d.default.createElement("div",{className:"cap"},"Folder di HP"," ",Oa&&d.default.createElement(q,{icon:so,text:"Buat album",onClick:()=>Qe("new")})),d.default.createElement("div",{className:"short-list"},d.default.createElement("button",{title:"Favorit",onClick:()=>Qt("Album",Re),className:s===Re?"selected":""},d.default.createElement("span",{className:"fav-thumb","aria-hidden":"true"},d.default.createElement(et,{size:16,fill:"currentColor"})),d.default.createElement("span",null,"Favorit"),d.default.createElement("small",null,xo.length)),Zt.map(([m,v])=>d.default.createElement("button",{title:m,key:m,onClick:()=>Qt("Album",m),className:s===m?"selected":""},v[0]?d.default.createElement(Ss,{a:v[0]}):d.default.createElement(Ja,null),d.default.createElement("span",null,vs(m)),d.default.createElement("small",null,v.length))))),d.default.createElement("div",{className:"status"},d.default.createElement("div",{className:"status-row"},d.default.createElement("div",null,d.default.createElement(mo,{size:18})," Share Live"),d.default.createElement("small",null,Oa?"Mode kelola":"Hanya lihat & unduh")),d.default.createElement("button",{type:"button",className:"logout-btn",onClick:Fs,title:"Keluar dan kembali ke halaman PIN"},d.default.createElement(Ht,{size:16,strokeWidth:2}),d.default.createElement("span",null,"Keluar")))),d.default.createElement("main",null,d.default.createElement("div",{className:"head"},d.default.createElement("div",{className:"heading"},s&&d.default.createElement(q,{icon:Ot,text:"Kembali",onClick:()=>Qt("Album")}),d.default.createElement("div",null,d.default.createElement("h1",null,s===Re?"Favorit":s?vs(s):o?"Hasil pencarian":ve?"Folder":u),d.default.createElement("small",null,W.length.toLocaleString("id-ID")," ",ve?"folder":"item",s===Re?" \xB7 Favorit dari HP":s?" \xB7 "+s:""))),d.default.createElement("div",{className:"controls"},ve?Oa&&d.default.createElement(q,{icon:eo,text:"Buat album",onClick:()=>ue("new")},"Buat album"):d.default.createElement(d.default.Fragment,null,d.default.createElement(Cs,{cls:"sorting",icon:jr,label:"Urutan",align:"right",value:g,options:Hc,onChange:m=>{x(+m),Lo()}}),d.default.createElement("label",{className:"slider"},d.default.createElement(oo,{size:17}),d.default.createElement("input",{type:"range",min:"122",max:"310",value:h,onChange:m=>C(+m.target.value),"aria-label":"Ukuran foto"})),d.default.createElement(q,{icon:Kr,text:Jl?"Batalkan semua":"Pilih semua",disabled:!W.length,cls:Jl?"active":"",onClick:Bs})))),d.default.createElement("input",{ref:Ms,hidden:!0,type:"file",multiple:!0,accept:"image/*",onChange:m=>{Rs(m.target.files),m.target.value=""}}),d.default.createElement("div",{className:"scroller",ref:jt,onScroll:m=>Yl(m.target.scrollTop)},W.length?d.default.createElement("div",{style:{height:vo.total+98,position:"relative"}},vo.lines.filter(m=>m.top>Xt-da-520&&m.top<Xt+ho+420).map(m=>m.label?d.default.createElement("h3",{key:m.top,style:{top:m.top}},m.label,d.default.createElement(q,{icon:m.ids.every(v=>I.has(v))?sa:Et,text:"Pilih tanggal "+m.label,onClick:()=>Oc(m.ids)})):d.default.createElement("div",{key:m.top,className:"line",style:{top:m.top,gap:yo}},m.row.map(v=>{let A=W[v];if(ve){let z=A[0]===Re;return d.default.createElement("button",{className:"album"+(z?" fav-card":""),key:A[0],style:{width:da},onClick:()=>Qt("Album",A[0])},d.default.createElement("div",{style:{height:da}},z?d.default.createElement(et,{size:42,fill:"currentColor"}):A[1].length?d.default.createElement(Ss,{a:A[1][0]}):d.default.createElement(Ja,null)),d.default.createElement("b",null,z?"Favorit":vs(A[0])),d.default.createElement("small",null,A[1].length," item"))}let B=I.has(A[0]);return d.default.createElement("div",{className:"tile"+(B?" on":""),key:A[0],style:{width:da,height:da}},d.default.createElement("button",{className:"open",title:A[1],"aria-pressed":B,onDoubleClick:()=>We(v),onClick:z=>I.size||z.ctrlKey||z.shiftKey||z.metaKey?Ts(v,z):We(v)},d.default.createElement(Ss,{a:A}),$l.has(A[0])&&d.default.createElement("span",{className:"fav-dot","aria-label":"Favorit"},d.default.createElement(et,{size:12,fill:"currentColor"})),A[2].startsWith("video/")&&d.default.createElement("em",null,d.default.createElement(no,{size:12,fill:"white"}),ch(A[6]))),d.default.createElement(q,{icon:B?sa:Et,cls:"check"+(I.size?" visible":""),text:"Pilih "+A[1],onClick:z=>Ts(v,z)}))})))):d.default.createElement("div",{className:"empty"},d.default.createElement(qt,{size:50}),d.default.createElement("h2",null,o?"Tidak ada hasil":s===Re?"Belum ada favorit":"Belum ada media"),d.default.createElement("p",null,o?"Coba nama file atau album lain.":s===Re?"Tandai foto atau video sebagai favorit di aplikasi Gapix di HP.":"Periksa izin foto dan video di HP, lalu muat ulang."))),eu>0&&W.length>0&&d.default.createElement("div",{className:"rail",style:{height:ho-26}},d.default.createElement("input",{"aria-label":"Gulir linimasa",type:"range",min:0,max:Math.ceil(eu),value:Math.round(Xt),onPointerDown:()=>Co(!0),onLostPointerCapture:()=>Co(!1),onPointerCancel:()=>Co(!1),onPointerUp:()=>Co(!1),onChange:m=>{let v=+m.target.value;jt.current.scrollTop=v,Yl(v)}}),Rc&&!ve&&d.default.createElement("b",{style:{top:Math.min(1,Xt/eu)*(ho-76)}},zc())),!!I.size&&d.default.createElement("div",{className:"bar",role:"toolbar","aria-label":"Aksi seleksi"},d.default.createElement(q,{icon:_t,text:"Batal",onClick:()=>{Ta.current=-1,S(new Set)}}),d.default.createElement("b",null,I.size," dipilih"),d.default.createElement(q,{icon:zt,text:"Unduh",onClick:()=>Os([...I])}),Oa&&d.default.createElement(d.default.Fragment,null,I.size===1&&d.default.createElement(q,{icon:Ut,text:"Ubah nama",onClick:()=>Qe("rename")}),d.default.createElement(q,{icon:Rt,text:"Salin",onClick:()=>Qe("copy")}),d.default.createElement(q,{icon:bt,text:"Pindah",onClick:()=>Qe("move")}),d.default.createElement(q,{icon:Nt,text:"Hapus",onClick:()=>Qe("delete")})))),T&&d.default.createElement("div",{className:"veil"},d.default.createElement("form",{className:"dialog",role:"dialog","aria-modal":"true",onSubmit:m=>{m.preventDefault(),Es(T,Object.fromEntries(new FormData(m.target)))}},d.default.createElement("h2",null,{rename:"Ubah nama",new:"Buat album",move:"Pindahkan ke album",copy:"Salin ke album",delete:e.trash?"Pindahkan ke sampah?":"Hapus permanen?"}[T]),T==="delete"?d.default.createElement("p",null,(Zl??[...I]).length," file di HP akan"," ",e.trash?"dipindahkan ke sampah.":"dihapus permanen. Tindakan ini tidak bisa dibatalkan."):T==="new"||T==="rename"?d.default.createElement(d.default.Fragment,null,d.default.createElement("input",{name:"name",autoFocus:!0,required:!0,placeholder:T==="rename"?"Nama berkas":"Nama album",defaultValue:T==="rename"?Kt.find(m=>(Zl??[...I]).includes(m[0]))?.[1]:""}),T==="new"&&d.default.createElement("p",null,"Album tersimpan di Pictures setelah Anda menambahkan media.")):d.default.createElement(Cs,{cls:"dialog-dd",name:"dest",label:"Album tujuan",value:Tc,options:bs,onChange:m=>Ps(m)}),d.default.createElement("div",null,d.default.createElement("button",{type:"button",className:"text-btn",onClick:()=>{Ql(null),ue("")}},"Batal"),d.default.createElement("button",{className:"primary"},T==="delete"?"Lanjutkan":"Simpan")))),te&&!ve&&d.default.createElement("div",{className:"viewer"},d.default.createElement("div",{className:"vtop"},d.default.createElement(q,{icon:Ot,text:"Tutup",onClick:()=>We(-1)}),d.default.createElement("span",null,te[1]),d.default.createElement(q,{icon:ro,text:"Info",onClick:()=>ks(!ws)}),d.default.createElement(q,{icon:zt,text:"Unduh",onClick:()=>Os([te[0]])}),Oa&&d.default.createElement(d.default.Fragment,null,d.default.createElement(q,{icon:Ut,text:"Ubah nama",onClick:()=>Qe("rename",[te[0]])}),d.default.createElement(q,{icon:Rt,text:"Salin",onClick:()=>Qe("copy",[te[0]])}),d.default.createElement(q,{icon:bt,text:"Pindah",onClick:()=>Qe("move",[te[0]])}),d.default.createElement(q,{icon:Nt,text:"Hapus",cls:"danger",onClick:()=>Qe("delete",[te[0]])}))),d.default.createElement("div",{className:"stage",key:te[0]},te[2].startsWith("video/")?d.default.createElement("video",{src:Vt("file",{id:te[0]}),controls:!0,autoPlay:!0}):d.default.createElement("img",{src:Vt("file",{id:te[0]}),alt:te[1],className:i?"zoom":"",onClick:()=>p(!i)})),d.default.createElement(q,{icon:Qr,text:"Sebelumnya",cls:"prev",onClick:()=>We((R+W.length-1)%W.length)}),d.default.createElement(q,{icon:$r,text:"Berikutnya",cls:"next",onClick:()=>We(R+1)}),ws&&d.default.createElement("p",null,kc.format(te[4])," \xB7 ",fh(te[3])," \xB7 ",te[5])),at&&d.default.createElement("div",{className:"veil"},d.default.createElement("div",{className:"dialog",role:"status","aria-live":"polite"},at))):d.default.createElement("div",{className:"login"},d.default.createElement("form",{onSubmit:async m=>{m.preventDefault();let v=m.target.pin.value;if(!Wt){Gt(!0),r("");try{await Yt("login",{},null,{Pin:v}),await go()}catch(A){r(A.message),Gt(!1),m.target.pin.select()}}}},d.default.createElement(Pc,null),d.default.createElement("h1",null,"Hubungkan galeri"),d.default.createElement("p",null,"Masukkan PIN 4 digit yang tertera di Share Live pada HP Anda."),d.default.createElement("input",{autoFocus:!0,required:!0,name:"pin",placeholder:"0000",onInput:m=>{m.target.value=m.target.value.replace(/[^0-9]/g,""),m.target.value.length===4&&!Wt&&m.target.form.requestSubmit()},autoComplete:"off",inputMode:"numeric",pattern:"[0-9]{4}",maxLength:4,"aria-label":"PIN"}),d.default.createElement("button",{className:"primary",disabled:Wt},Wt?"Menghubungkan\u2026":"Buka galeri"),d.default.createElement("p",{className:"error"},t),d.default.createElement("small",null,"Gunakan Wi-Fi pribadi. HTTP tidak terenkripsi."))),F&&d.default.createElement("div",{className:"notice",role:"status","aria-live":"polite"},F))}(0,Mc.createRoot)(document.querySelector("#root")).render(d.default.createElement(ph,null));})();
