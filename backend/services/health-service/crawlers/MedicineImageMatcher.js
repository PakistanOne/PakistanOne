class MedicineImageMatcher {
  normalize(value) {return String(value||'').toLowerCase().replace(/[^a-z0-9]/g,'')}

  manufacturer(value) {return String(value||'').toLowerCase().replace(/dml:.*/,'').replace(/\bm[\/\.]?s\b|\bprivate\b|\bpvt\b|\bltd\b|\blimited\b|\bpakistan\b/g,'').replace(/[^a-z]/g,'')}

  quantity(value) {const numbers=String(value||'').match(/\d+/g);return numbers?numbers.reduce((a,b)=>a*Number(b),1):null}

  matchMedicineImage(medicine, product) {
   const header=medicine.productName.split(/\bEach\b/i)[0];
   const brand=header.replace(/^\W+/,'').match(/^[a-z0-9-]+/i)?.[0];
   if(!brand || brand.toLowerCase()==='paracetamol')return false;
   const title=String(product.title||'');
   if(this.normalize(title.split(/\s+/)[0])!==this.normalize(brand))return false;
   if(this.manufacturer(medicine.manufacturer)!==this.manufacturer(product.vendor))return false;
   const strengths=[...header.matchAll(/(\d+(?:\.\d+)?)\s*(?:mg|gm|g)\b/ig)].map(m=>m[1]);
   if(!strengths.length || !strengths.every(n=>new RegExp('(?:^|[^0-9.])'+n.replace('.','\\.')+'\\s*(?:mg|gm|g)?(?:[^0-9.]|$)','i').test(title)))return false;
   const volumes=[...header.matchAll(/(\d+(?:\.\d+)?)\s*ml\b/ig)].map(m=>m[1]);
   if(volumes.length && !volumes.every(n=>new RegExp('(?:^|[^0-9.])'+n+'\\s*ml\\b','i').test(title)))return false;
   const injection=/inject|infusion/i.test(header), tablet=/tablet|tabs/i.test(header), capsule=/cap/i.test(header);
   if(injection&&!/inject|infusion|inj/i.test(title))return false;
   if(tablet&&!/tablet|tabs/i.test(title))return false;
   if(capsule&&!/cap/i.test(title))return false;
   const productPack=title.match(/(\d+\s*[x×]\s*\d+|\d+)\s*['’]?s\b/i)?.[1];
   if(this.quantity(medicine.packSize)!==this.quantity(productPack))return false;
   return Boolean(product.image && /^https:\/\//.test(product.image));
  }
}

const instance = new MedicineImageMatcher();

module.exports = {
  matchMedicineImage: instance.matchMedicineImage.bind(instance),
};
