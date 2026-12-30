#!/usr/bin/env ruby
# Independent arbitrary-precision Rational oracle. Re-derives each stage and tests
# actual serialized output, including exact ties and both players' deviations.
root=ARGV.fetch(1); roster=ARGV.fetch(0)
profs=%w[PP PM MP MM]
qzero=Rational(0); qone=Rational(1)
q=lambda{|x| Rational(x)}
fmt=lambda{|x| x.is_a?(Rational) ? (x.denominator==1 ? x.numerator.to_s : "#{x.numerator}/#{x.denominator}") : x.to_s}
rate=lambda{|z,n| n==0 ? 'NA' : z/n}
lf,pf,mf=%w[ledger profiles matrix].map{|k|File.open(File.join(root,k+'.tsv'))}
shared=%w[cell profile period base_demand generic_pool generic_outside requested allocated unique_total]
fields=%w[request allocated_ref generic_contact generic_converted referral_converted prospective admitted_generic admitted_referral enrolled unconverted_generic unconverted_referral capacity_lost unallocated_referral quality fixed_cost profit]
ph=%w[cell profile payoff_i payoff_j enrolled_i enrolled_j quality_i quality_j rate_i rate_j total_enrolled total_quality total_rate]
mh=%w[cell pp_i pp_j pm_i pm_j mp_i mp_j mm_i mm_j dP_i dM_i dP_j dM_j boundary_P_i boundary_M_i boundary_P_j boundary_M_j equilibria n_eq tie no_pure]
lh=shared+%w[i j].flat_map{|s|fields.map{|f|s+'_'+f}}
compare=lambda do |f,row,head|
 expected=row.map(&fmt); actual=f.gets
 if actual.nil? || actual.chomp.split("\t",-1)!=expected
  got=actual ? actual.chomp.split("\t",-1) : []; pos=(0...[got.size,expected.size].max).find{|i|got[i]!=expected[i]}
  warn "MISMATCH #{File.basename(f.path)} #{@current_cell || '-'} #{row[1]} column=#{head[pos] || pos} expected=#{expected[pos].inspect} actual=#{got[pos].inspect}"
  exit 1
 end
end
[[lf,lh],[pf,ph],[mf,mh]].each{|f,h|compare.call(f,h,h)}
# Assertions are independent conservation and accounting identities on derived flow.
check=lambda{|v,msg|raise "INVARIANT #{@current_cell} #{msg}" unless v}
count=0; invariant_checks=0
File.foreach(roster).with_index do |line,lineno|
 next if lineno==0
 f=line.chomp.split("\t"); raise 'bad roster' unless f.size==27
 @current_cell=f[0]; id=f[0]; count+=1
 wM,cP,cM,qP,qM,kM,capP,capM,rP,rM,d1,ratio,eta,delta=f[12...26].map(&q)
 fixed=(f[26]=='FIXED_TOTAL'); raise 'regime' unless fixed || f[26]=='ADDITIONAL_REFERRAL'
 packages={'P'=>[qone,cP,qP,Rational(2),capP,rP],'M'=>[wM,cM,qM,kM,capM,rM]}
 pay={}; gross={}; byprofile={}
 profs.each do |name|
  ps=name.chars.map{|s|packages.fetch(s)}
  # Unlike native generic-weight calculation, compute normalized probabilities first.
  weights=ps.map{|w,_,quality,*_|w*(1+eta*quality)}+[qone]
  prob=weights.map{|a|a/weights.sum}
  prior=[qzero,qzero]; periods=[]
  [d1,d1*ratio].each_with_index do |d,t|
   req=ps.each_with_index.map{|p,i|t==0 ? qzero : p[5]*prior[i]}
   # Allocate referrals by explicit overflow case; no shared request denominator if not needed.
   ref_total=req.sum
   alloc=if fixed && ref_total>d; req.map{|x|d*x/ref_total}; else req.dup; end
   g=fixed ? d-alloc.sum : d
   contacts=prob.map{|p|p*g}
   # Compute separate channel prospective masses, then use an admitted fraction.
   sides=ps.each_with_index.map do |p,i|
    gc=contacts[i]*p[1]; rc=alloc[i]*Rational(3,4); prospective=gc+rc
    frac=prospective>p[4] ? p[4]/prospective : qone
    ag=gc*frac; ar=rc*frac; n=ag+ar; z=n*p[2]; pi=n-p[3]
    side=[req[i],alloc[i],contacts[i],gc,rc,prospective,ag,ar,n,contacts[i]-gc,alloc[i]-rc,prospective-n,req[i]-alloc[i],z,p[3],pi]
    check.call(side[0...15].all?{|x|x>=0},'nonnegative mass/cost')
    check.call(alloc[i]<=req[i] && gc<=contacts[i] && rc<=alloc[i] && n<=prospective && n<=p[4],'bounds')
    check.call(ag+ar==n && gc+rc==prospective && ag<=gc && ar<=rc && n==[prospective,p[4]].min,'channel rationing')
    check.call(pi==n-p[3] && z==n*p[2],'enrolment-only revenue & quality')
    invariant_checks+=4;side
   end
   check.call(contacts.sum==g && g+alloc.sum==(fixed ? d : d+ref_total),'unique total & outside counted once')
   check.call((t==0 && req.sum==0) || (t==1 && req==ps.each_with_index.map{|p,i|p[5]*prior[i]}),'referral timing')
   invariant_checks+=2
   row=[id,name,t+1,d,g,contacts[2],ref_total,alloc.sum,g+alloc.sum]+sides.flatten
   compare.call(lf,row,lh);periods<<sides;prior=sides.map{|s|s[8]}
  end
  # Independently derive payoff from sums of net admitted contributions less fixed charges.
  ns=(0..1).map{|i|periods.sum{|t|t[i][8]}}
  zs=(0..1).map{|i|periods.sum{|t|t[i][13]}}
  gross[name]=(0..1).map{|i|periods[0][i][8]+delta*periods[1][i][8]}
  pay[name]=(0..1).map{|i|gross[name][i]-(1+delta)*ps[i][3]}
  check.call((0..1).all?{|i|pay[name][i]==periods[0][i][15]+delta*periods[1][i][15]},'profit timing')
  invariant_checks+=1
  row=[id,name,*pay[name],*ns,*zs,rate.call(zs[0],ns[0]),rate.call(zs[1],ns[1]),ns.sum,zs.sum,rate.call(zs.sum,ns.sum)]
  compare.call(pf,row,ph);byprofile[name]=[periods,ns,zs]
 end
 # Deviations via generic string replacement, not the native hard-coded matrix indexes.
 dif=[]; bounds=[]
 (0..1).each do |i|
  %w[P M].each do |rival|
   a=i==0 ? 'P'+rival : rival+'P'; b=i==0 ? 'M'+rival : rival+'M'
   dif<<pay[a][i]-pay[b][i]
   boundary=Rational(2)-(gross[a][i]-gross[b][i])/(1+delta)
   bounds<<boundary
   check.call(dif.last==(1+delta)*(kM-boundary),'analytic cost switching equality'); invariant_checks+=1
  end
 end
 eq=profs.select do |s|
  (0..1).all?{|i|dev=s.dup; dev[i]=(s[i]=='P' ? 'M' : 'P'); pay[s][i]>=pay[dev][i]}
 end
 check.call(pay['PP'][0]==pay['PP'][1] && pay['MM'][0]==pay['MM'][1] && pay['PM']==pay['MP'].reverse && dif[0,2]==dif[2,2] && bounds[0,2]==bounds[2,2],'player label symmetry')
 check.call(profs.all?{|s|byprofile[s][0].map{|t|t.reverse}==byprofile[s.reverse][0]},'full period ledger symmetry')
 check.call(!eq.empty?,'symmetric two-action pure existence'); invariant_checks+=3
 compare.call(mf,[id,*profs.flat_map{|s|pay[s]},*dif,*bounds,eq.empty? ? '-' : eq.join(','),eq.size,dif.any?(&:zero?) ? 1 : 0,eq.empty? ? 1 : 0],mh)
end
raise 'unexpected trailing output' unless [lf,pf,mf].all?(&:eof?)
puts "ORACLE_PASS cells=#{count} profiles=#{count*4} period_rows=#{count*8} invariant_checks=#{invariant_checks} full_exact_field_correspondence"
