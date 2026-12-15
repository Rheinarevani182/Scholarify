(()=>{
 const query=document.querySelector('[data-filter-list]');const select=document.querySelector('[data-filter-status]');
 function filter(){const text=(query?.value||'').toLocaleLowerCase('id').trim();const status=select?.value||'';
 document.querySelectorAll('[data-search]').forEach(row=>{row.hidden=!!(text&&!row.dataset.search.includes(text) || status&&row.dataset.status!==status);});}
 query?.addEventListener('input',filter);select?.addEventListener('change',filter);
 document.querySelectorAll('[data-fee-select]').forEach(select=>{const form=select.closest('form');const amount=form?.querySelector('[name="participant_fee_amount"]');if(!amount)return;
 const update=()=>{amount.closest('label').hidden=select.value!=='paid';amount.required=select.value==='paid';};select.addEventListener('change',update);update();});
})();
document.querySelectorAll('[data-require-note]').forEach(button=>button.addEventListener('click',event=>{const note=button.form.querySelector('[name="review_note"]');if(!note?.value.trim()){event.preventDefault();note?.setCustomValidity('Isi alasan penolakan terlebih dahulu.');note?.reportValidity();}else note.setCustomValidity('');}));
document.querySelectorAll('[name="review_note"]').forEach(input=>input.addEventListener('input',()=>input.setCustomValidity('')));
document.querySelectorAll('[data-image-preview]').forEach(input=>input.addEventListener('change',()=>{const file=input.files?.[0];if(!file)return;const box=input.closest('.asset-editor');let img=box.querySelector('img');if(!img){img=document.createElement('img');img.className='asset-preview';box.querySelector('.asset-empty')?.replaceWith(img);}if(img.dataset.objectUrl)URL.revokeObjectURL(img.dataset.objectUrl);img.dataset.objectUrl=URL.createObjectURL(file);img.src=img.dataset.objectUrl;}));
