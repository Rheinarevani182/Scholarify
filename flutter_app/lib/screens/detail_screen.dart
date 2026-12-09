import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../models/opportunity.dart';
import 'login_screen.dart';
class DetailScreen extends StatefulWidget {
 final Opportunity item;
 const DetailScreen({super.key,required this.item});
 @override State<DetailScreen> createState()=>_DetailScreenState();
}
class _DetailScreenState extends State<DetailScreen> {
 bool busy=false,saved=false;
 @override void initState(){super.initState();checkSaved();}
 Future<void> checkSaved()async {
  if(!session.loggedIn)return;
  try{final data=await Api.get('/bookmarks/status',{'item_type':widget.item.scholarship?'scholarship':'competition','item_id':'${widget.item.id}'});
   if(mounted)setState((){saved=data['bookmarked']==true;});
  }catch(_){}
 }
 void notice(String text){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));}
 Future<void> save()async {
  if(!session.loggedIn){final result=await Navigator.push(context,MaterialPageRoute(builder:(_)=>const LoginScreen()));if(result==true)checkSaved();return;}
  setState((){busy=true;});
  try{final data=await Api.post('/bookmarks/toggle',{'item_type':widget.item.scholarship?'scholarship':'competition','item_id':widget.item.id});
   if(!mounted)return;setState((){saved=data['bookmarked']==true;});notice(saved?'Ditambahkan ke favorit.':'Dihapus dari favorit.');
  }catch(e){notice('$e');}finally{if(mounted)setState((){busy=false;});}
 }
 Future<void> openRegistration()async{
  final uri=Uri.tryParse(widget.item.url);
  if(uri==null||!['https','http'].contains(uri.scheme)){notice('Tautan pendaftaran belum tersedia.');return;}
  if(!await launchUrl(uri,mode:LaunchMode.externalApplication))notice('Gagal membuka tautan. Coba melalui browser.');
 }
 @override Widget build(BuildContext context){
  final o=widget.item;final date=DateTime.tryParse(o.deadline);
  return Scaffold(appBar:AppBar(title:const Text('Detail Peluang',style:TextStyle(fontWeight:FontWeight.w800)),actions:[IconButton(tooltip:saved?'Hapus dari favorit':'Simpan ke favorit',onPressed:busy?null:save,icon:Icon(saved?Icons.favorite_rounded:Icons.favorite_border_rounded,color:saved?const Color(0xFFE53D56):ink))]),
   bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(17,9,17,14),child:SizedBox(height:52,child:ElevatedButton.icon(onPressed:openRegistration,icon:const Icon(Icons.open_in_new_rounded,size:19),label:const Text('Lihat Info & Daftar Resmi'))))),
   body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:760),child:ListView(padding:const EdgeInsets.all(19),children:[
    Container(height:230,width:double.infinity,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:navy,borderRadius:BorderRadius.circular(21)),child:o.poster!=null&&o.poster!.isNotEmpty?Image.network(o.poster!,fit:BoxFit.cover,errorBuilder:(_,__,___)=>_placeholder(o)):_placeholder(o)),
    const SizedBox(height:21),Text(o.title,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:8),Text(o.subtitle,style:const TextStyle(color:muted,fontSize:13)),const SizedBox(height:17),
    Wrap(spacing:8,runSpacing:7,children:[_tag(o.scholarship?'Beasiswa':o.category),_tag(o.level.toUpperCase()),if(!o.scholarship)_tag(o.mode.toUpperCase())]),
    const SizedBox(height:19),Container(padding:const EdgeInsets.all(19),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFE6ECF6))),child:Column(children:[
     _info(Icons.event_outlined,'Batas Pendaftaran',date!=null?DateFormat('dd MMM yyyy','id').format(date):o.deadline),const Divider(height:27),
     _info(o.scholarship?Icons.school_outlined:Icons.emoji_events_outlined,o.scholarship?'Manfaat Beasiswa':'Hadiah / Penghargaan',o.prize.isEmpty?'Lihat informasi resmi':o.prize),
     if(!o.scholarship)...[const Divider(height:27),_info(Icons.payments_outlined,'HTM Peserta',o.fee=='free'?'Gratis':o.participantFeeAmount!=null?'Rp${NumberFormat.decimalPattern('id').format(o.participantFeeAmount)}':'Berbayar (lihat penyelenggara)')],
    ])),const SizedBox(height:22),const Text('Tentang Program',style:TextStyle(color:ink,fontSize:19,fontWeight:FontWeight.w900)),const SizedBox(height:10),Text(o.description,style:const TextStyle(color:Color(0xFF5D6F8C),fontSize:14,height:1.7)),
    const SizedBox(height:15),if(o.sourceUrl!=null&&o.sourceUrl!.isNotEmpty)Text('Sumber resmi: ${o.sourceUrl}',style:const TextStyle(color:blue,fontSize:12)),const SizedBox(height:27),
   ]))));
 }
 Widget _placeholder(Opportunity o)=>Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[navy,blue])),child:Center(child:Icon(o.scholarship?Icons.school_rounded:Icons.emoji_events_rounded,color:Colors.white,size:70)));
 Widget _tag(String value)=>Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:7),decoration:BoxDecoration(color:const Color(0xFFE9F1FF),borderRadius:BorderRadius.circular(20)),child:Text(value,style:const TextStyle(color:blue,fontSize:11,fontWeight:FontWeight.w800)));
 Widget _info(IconData icon,String label,String value)=>Row(children:[Icon(icon,color:blue,size:24),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:muted,fontSize:11)),const SizedBox(height:5),Text(value,style:const TextStyle(color:ink,fontWeight:FontWeight.w800,fontSize:13))]))]);
}
