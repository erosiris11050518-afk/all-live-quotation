const fs=require('fs');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
const browser=await chromium.launch({executablePath:'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',headless:true});
try{
 const page=await browser.newPage({viewport:{width:1200,height:1000},deviceScaleFactor:1});const errors=[];page.on('pageerror',e=>errors.push(e.message));
 await page.goto('http://127.0.0.1:8318');await page.waitForTimeout(4500);
 const placeholder=page.locator('flt-semantics-placeholder');if(await placeholder.count())await placeholder.evaluate(e=>e.click());
 await page.waitForTimeout(1000);fs.mkdirSync('build/screenshots',{recursive:true});
 await page.screenshot({path:'build/screenshots/home-desktop.png',fullPage:true});
 for(const name of ['我的报价','工作台与展示','默认方案价格']) {
  if(await page.getByRole('button',{name,exact:true}).count()) throw Error('Customer page exposed '+name);
 }
 const databases=await page.evaluate(()=>indexedDB.databases());
 if(databases.length)throw Error('Customer page opened a local database');
 const quote=page.getByRole('button',{name:'服务方案',exact:true});await quote.click();await page.waitForTimeout(1000);if(await page.getByRole('button',{name:'定制客户报价'}).count())throw Error('Customer page exposed editor');await page.screenshot({path:'build/screenshots/quote-desktop.png',fullPage:true});
 await page.setViewportSize({width:390,height:844});await page.waitForTimeout(500);await page.screenshot({path:'build/screenshots/quote-mobile.png',fullPage:true});
 console.log('Customer navigation, no database/editor, desktop/mobile layout checked. Page errors:',errors);if(errors.length)process.exitCode=1;
}finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
