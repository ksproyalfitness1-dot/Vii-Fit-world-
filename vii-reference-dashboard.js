/* VII reference dashboard interactions. BMI is calculated locally only; no database writes. */
(()=>{
  const $=id=>document.getElementById(id);
  const calculate=()=>{
    const h=Number($('viiBmiHeight')?.value),w=Number($('viiBmiWeight')?.value),age=Number($('viiBmiAge')?.value);
    const value=$('viiBmiValue'),category=$('viiBmiCategory'),range=$('viiBmiRange'),healthy=$('viiBmiHealthyRange'),message=$('viiBmiMessage'),ring=$('viiBmiRing');
    if(!h||!w||h<80||h>250||w<20||w>350){message.textContent='Please enter a valid height (80–250 cm) and weight (20–350 kg).';return;}
    if(age && (age<18||age>100)){message.textContent='This adult BMI reference is intended for ages 18–100. Please check the age entered.';return;}
    const m=h/100,bmi=w/(m*m),low=18.5*m*m,high=24.9*m*m;
    let label,detail;
    if(bmi<18.5){label='Below healthy reference';detail='Below the standard adult BMI reference range.'}
    else if(bmi<25){label='Healthy reference range';detail='Within the standard adult BMI reference range.'}
    else if(bmi<30){label='Above healthy reference';detail='Above the standard adult BMI reference range.'}
    else{label='High BMI reference';detail='Above the standard adult BMI reference range.'}
    value.textContent=bmi.toFixed(1);category.textContent=label;range.textContent=detail;healthy.textContent=`Reference weight range: ${low.toFixed(1)}–${high.toFixed(1)} kg`;
    const pct=Math.max(8,Math.min(100,(bmi/40)*100));ring.style.background=`conic-gradient(#ffc24b ${pct}%,#523725 ${pct}% 100%)`;
    message.textContent='This is a screening estimate, not a diagnosis or personalised medical target. BMI does not distinguish muscle from fat. A qualified professional can interpret it alongside other measurements.';
  };
  document.addEventListener('DOMContentLoaded',()=>{
    $('viiBmiCalculate')?.addEventListener('click',calculate);
    const root=$('view-workspace');
    const updateWorkspaceMode=()=>document.body.classList.toggle('vii-workspace-mode',!!root?.classList.contains('active'));
    updateWorkspaceMode();
    const modeObserver=new MutationObserver(updateWorkspaceMode);
    if(root)modeObserver.observe(root,{attributes:true,attributeFilter:['class']});
    const observer=new MutationObserver(()=>{
      const role=root?.dataset.role;
      const status=$('trainerVisualStatus');
      if(status && role==='trainer')status.textContent=$('trainerHeroStatus')?.textContent||'STATUS PENDING';
    });
    if(root)observer.observe(root,{attributes:true,attributeFilter:['data-role']});
  });
})();
