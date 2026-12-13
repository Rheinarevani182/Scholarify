(()=>{
 const query=document.querySelector('[data-filter-list]');const select=document.querySelector('[data-filter-status]');
 function filter(){const text=(query?.value||'').toLocaleLowerCase('id').trim();const status=select?.value||'';
 document.querySelectorAll('[data-search]').forEach(row=>{row.hidden=!!(text&&!row.dataset.search.includes(text) || status&&row.dataset.status!==status);});}
 query?.addEventListener('input',filter);select?.addEventListener('change',filter);
 document.querySelectorAll('[data-fee-select]').forEach(select=>{const form=select.closest('form');const amount=form?.querySelector('[name="participant_fee_amount"]');if(!amount)return;
 const update=()=>{amount.closest('label').hidden=select.value!=='paid';amount.required=select.value==='paid';};select.addEventListener('change',update);update();});
})();
