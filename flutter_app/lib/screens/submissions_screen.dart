import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/api.dart';
import '../core/theme.dart';
class SubmissionsScreen extends StatefulWidget {
 const SubmissionsScreen({super.key});
 @override State<SubmissionsScreen> createState()=>_SubmissionsScreenState();
}
class _SubmissionsScreenState extends State<SubmissionsScreen>{
 late Future<List<dynamic>> loader;bool paying=false;
 @override void initState(){super.initState();loader=fetch();}
 Future<List<dynamic>> fetch() async {final result=await Api.get('/organizer/submissions');return result['data'] as List;}
 void refresh(){if(mounted)setState((){loader=fetch();});} // synchronous callback; never return a Future from setState
 String rupiah(dynamic value)=>NumberFormat.currency(locale:'id',symbol:'Rp',decimalDigits:0).format(value??0);
 Future<void> checkout(Map<String,dynamic> item)async{
  final amount=rupiah(item['publication_fee']);
  final confirm=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Konfirmasi Pengajuan'),content:Text('Biaya publikasi $amount. Versi ini tidak memproses uang sungguhan. Konfirmasikan untuk meneruskan pengajuan ke admin?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Konfirmasi'))]));
  if(confirm!=true||!mounted)return;
  setState((){paying=true;});
  try{
   final type=item['item_type']=='scholarship'?'scholarships':'competitions';
   await Api.post('/organizer/$type/${item['id']}/checkout',{});
   await Api.post('/organizer/$type/${item['id']}/demo-pay',{});
   if(!mounted)return;
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pengajuan masuk antrean review admin.')));
   refresh();
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}
  finally{if(mounted)setState((){paying=false;});}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Pengajuan Saya'),actions:[IconButton(onPressed:refresh,icon:const Icon(Icons.refresh_rounded))]),
  body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:790),child:FutureBuilder<List<dynamic>>(future:loader,builder:(context,s){
   if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text('Gagal memuat: ${s.error}'),const SizedBox(height:14),OutlinedButton(onPressed:refresh,child:const Text('Coba Lagi'))]));
   final items=s.data??[];if(items.isEmpty)return const Center(child:Text('Belum ada pengajuan lomba atau beasiswa.',textAlign:TextAlign.center));
   return RefreshIndicator(onRefresh:()async{refresh();await loader;},child:ListView.builder(padding:const EdgeInsets.all(18),itemCount:items.length,itemBuilder:(context,index){
    final item=items[index] as Map<String,dynamic>;final type=item['item_type']=='scholarship'?'Beasiswa':'Lomba';
    final status=(item['status']??'').toString();
    final label={'awaiting_payment':'Menunggu konfirmasi','pending_review':'Menunggu ACC Admin','approved':'Disetujui dan tayang','rejected':'Ditolak','hidden':'Disembunyikan'}[status]??status;
    return Card(margin:const EdgeInsets.only(bottom:13),child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:const Color(0xFFE8F0FF),borderRadius:BorderRadius.circular(7)),child:Text(type,style:const TextStyle(color:blue,fontWeight:FontWeight.w800))),const Spacer(),Text(rupiah(item['publication_fee']),style:const TextStyle(color:navy,fontWeight:FontWeight.w900))]),
     const SizedBox(height:11),Text((item['title']??'').toString(),style:const TextStyle(color:ink,fontSize:17,fontWeight:FontWeight.w900)),
     const SizedBox(height:8),Text('Status: $label',style:TextStyle(color:status=='approved'?const Color(0xFF11865B):const Color(0xFFB87819),fontWeight:FontWeight.w800)),
     const SizedBox(height:6),Text('Wilayah: ${item['geographic_level']}  •  Tenggat: ${item['deadline']}',style:const TextStyle(color:muted,fontSize:12)),
     if((item['review_note']??'').toString().isNotEmpty)...[const SizedBox(height:7),Text('Catatan admin: ${item['review_note']}',style:const TextStyle(color:Color(0xFFA23E4C)))],
     if(status=='awaiting_payment')...[
      const SizedBox(height:14),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:paying?null:()=>checkout(item),child:Text(paying?'Memproses...':'Lanjutkan Pengajuan'))),
      const SizedBox(height:5),const Text('Tahap ini tidak memproses uang sungguhan.',style:TextStyle(fontSize:10,color:muted)),
     ],
    ])));
   }));
  }))));
}
