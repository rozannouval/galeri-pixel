from playwright.sync_api import sync_playwright
from pathlib import Path
from urllib.parse import urlparse,parse_qs
import json
with sync_playwright() as p:
 b=p.chromium.launch()
 page=b.new_page(viewport={'width':1366,'height':800})
 page.set_default_timeout(18000)
 errors=[]
 page.on('pageerror',lambda e:errors.append(str(e)))
 calls=[]
 names=['DCIM/Camera/','Pictures/Screenshots/','Pictures/Travel/','Pictures/WhatsApp Images/']
 rows=[[str(i),f'IMG_{i}.jpg','image/jpeg' if i%8!=7 else 'video/mp4',3334,1798500000000-i*8200000,names[i%4],i] for i in range(10000)]
 def route(r):
  a=urlparse(r.request.url);u=a.path[1:];calls.append(u)
  if u in ['','app.js']:return r.fulfill(path='web/assets/'+(u or 'index.html'))
  if u=='list':
   if 'login' not in calls:return r.fulfill(status=401,body='PIN')
   return r.fulfill(json={'edit':True,'rows':rows,'albums':names,'trash':True})
  if u in ['thumb','file']:return r.fulfill(content_type='image/svg+xml',body='<svg xmlns="http://www.w3.org/2000/svg" width="500" height="500"><rect width="500" height="500" fill="#9e70db"/></svg>')
  r.fulfill(body='OK')
 page.route('**/*',route)
 page.goto('http://localhost:8800/')
 page.wait_for_timeout(350)
 page.fill('input[name=pin]','0123')

 page.wait_for_selector('.tile img')
 page.wait_for_timeout(600)
 print('count',page.locator('.tile').count(),'thumb',calls.count('thumb'),errors,flush=True)
 assert page.locator('.tile').count()<100 and calls.count('thumb')<40
 page.select_option('select[aria-label="Gaya tampilan"]','forest')
 assert page.locator('.app.forest').count()==1
 page.select_option('select[aria-label="Gaya tampilan"]','glass')
 assert page.locator('.app.glass').count()==1
 page.click('[title="Pilih semua"]')
 assert "10000" in page.locator(".bar b").inner_text()
 page.click('[title="Batalkan semua"]')
 assert page.locator(".bar").count()==0
 page.keyboard.press('Control+a')
 assert page.locator(".bar").count()==1
 page.keyboard.press('Control+a')
 assert page.locator(".bar").count()==0
 page.click('h3 button >> nth=0')
 page.wait_for_timeout(300)
 page.click('h3 button >> nth=0')
 assert page.locator(".bar").count()==0
 page.click('.open >> nth=0')
 page.click('.next')
 page.click('[title=Tutup]')
 page.click('.check >> nth=0')
 page.click('[title=Salin]')
 page.click('.dialog .primary')
 page.wait_for_timeout(350)
 page.click('[title=Album]')
 page.click('.album >> nth=0')
 page.click('[title=Video]')
 page.click('[title=Galeri]')
 page.fill('.search input','IMG_9999')
 page.wait_for_timeout(250)
 assert page.locator('.tile').count()==1
 page.fill('.search input','')
 page.set_viewport_size({'width':390,'height':840})
 page.wait_for_timeout(450)
 page.locator('.rail input').focus();page.keyboard.press('End')
 page.wait_for_timeout(450)
 print('last',page.locator('.tile .open').last.get_attribute('title'),errors,flush=True)
 assert page.locator('.tile .open').last.get_attribute('title')=='IMG_9999.jpg'
 assert 'copy' in calls and not errors
 b.close()