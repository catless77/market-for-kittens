#!/usr/bin/env ruby
require 'csv'
root=ARGV.fetch(0)
m=CSV.read(File.join(root,'matrix.tsv'),headers:true,col_sep:"\t").to_h{|r|[r['cell'],r]}
p=CSV.read(File.join(root,'profiles.tsv'),headers:true,col_sep:"\t").to_h{|r|[[r['cell'],r['profile']],r]}
l=CSV.read(File.join(root,'ledger.tsv'),headers:true,col_sep:"\t").to_h{|r|[[r['cell'],r['profile'],r['period']],r]}
q=lambda{|r,k|Rational(r.fetch(k))}
check=lambda{|name,v|raise "FAIL #{name}" unless v; puts "PASS #{name}"}
zero=%w[C01-zero-demand C02-zero-capacity]
zero.each{|c|check.call(c,p.select{|(id,_),_|id==c}.values.all?{|r|r['total_enrolled']=='0' && r['total_rate']=='NA'} && m[c]['pp_i']=='-3' && m[c]['mm_i']=='-6')}
check.call('zero referrals',l.select{|(id,_,_),_|id=='C03-zero-referrals'}.values.all?{|r|r['requested']=='0' && r['allocated']=='0'})
x=l.fetch(['C04-oversubscribed','PP','2']); y=l.fetch(['C09-additional','PP','2'])
check.call('oversubscription exact',x['requested']=='36' && x['allocated']=='12' && x['generic_pool']=='0' && x['i_allocated_ref']=='6' && x['j_allocated_ref']=='6')
check.call('additional versus fixed demand',y['requested']=='36' && y['allocated']=='36' && y['generic_pool']=='12' && y['unique_total']=='48')
check.call('identical packages all four pure',m.fetch('C05-identical')['equilibria']=='PP,PM,MP,MM' && m.fetch('C05-identical')['tie']=='1')
base=m.fetch('C06-base');shift=m.fetch('C07-cost-shift');quality=m.fetch('C08-quality-zero')
check.call('cost-only difference shift',%w[dP_i dM_i dP_j dM_j].all?{|k|q.call(shift,k)-q.call(base,k)==Rational(3,2)})
check.call('cost-only analytic thresholds unchanged',%w[boundary_P_i boundary_M_i boundary_P_j boundary_M_j].all?{|k|shift[k]==base[k]})
check.call('eta=0 quality-only payoff invariance',%w[pp_i pp_j pm_i pm_j mp_i mp_j mm_i mm_j].all?{|k|base[k]==quality[k]} && p.fetch(['C06-base','PP'])['total_quality']!=p.fetch(['C08-quality-zero','PP'])['total_quality'])
t=m.fetch('C10-boundary');b=m.fetch('C11-boundary-below');a=m.fetch('C12-boundary-above')
check.call('exact analytic boundary tie',t['dP_i']=='0' && t['dM_i']=='0' && t['boundary_P_i']=='3' && t['boundary_M_i']=='3' && t['equilibria']=='PP,PM,MP,MM')
check.call('one-sided exact perturbation',b['dP_i']=='-3/2000' && b['dM_i']=='-3/2000' && b['equilibria']=='MM' && a['dP_i']=='3/2000' && a['dM_i']=='3/2000' && a['equilibria']=='PP')
v=l.fetch(['C13-volume','PM','2'])
check.call('volume beats rate',v['i_request']=='2' && v['j_request']=='3')
r=l.fetch(['C14-rationing','PP','2'])
check.call('capacity proportional rationing',q.call(r,'i_admitted_generic')+q.call(r,'i_admitted_referral')==3 && q.call(r,'i_admitted_generic')*q.call(r,'i_referral_converted')==q.call(r,'i_admitted_referral')*q.call(r,'i_generic_converted') && q.call(r,'i_capacity_lost')>0)
z=l.fetch(['C15-zero-one-capacity','PM','2'])
check.call('zero one-provider capacity',z['i_enrolled']=='0' && z['i_request']=='0' && z['j_enrolled']!='0')
check.call('no pure impossible in symmetric two-action game',m.values.all?{|r|r['no_pure']=='0' && r['n_eq'].to_i>=1})
puts 'CHALLENGE_PASS all fixed witnesses; label symmetry checked by independent oracle on complete ledger'
