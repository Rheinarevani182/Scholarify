import 'dart:async';
import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../core/session.dart';
import '../models/opportunity.dart';
import '../widgets/opportunity_card.dart';
import 'login_screen.dart';
import 'upload_screen.dart';
import 'profile_screen.dart';

class CatalogScreen extends StatefulWidget {
 final bool scholarships;
 const CatalogScreen({super.key,required this.scholarships});
 @override State<CatalogScreen> createState()=>_CatalogScreenState();
}
class _CatalogScreenState extends State<CatalogScreen>{
 final search=TextEditingController();Timer? debounce;
 String filter='Semua';late Future<List<Opportunity>> loader;
 static const categories=['Semua','IT & Teknologi','Seni & Kreatif','Akademik & Ilmiah','Olahraga','Bisnis & Kewirausahaan'];
 static const locations=['Semua','Dalam Negeri','Luar Negeri'];
 @override void initState(){super.initState();loader=load();}
 @override void dispose(){debounce?.cancel();search.dispose();super.dispose();}
 Future<List<Opportunity>> load()async{
  final params=<String,String>{};if(search.text.trim().isNotEmpty)params['q']=search.text.trim();
  if(filter!='Semua'){
   if(widget.scholarships)params['location_type']=filter=='Dalam Negeri'?'domestic':'international';
   else params['category']=filter;
  }
  final data=await Api.get(widget.scholarships?'/scholarships':'/competitions',params);
  return (data['data'] as List).map((v)=>Opportunity.fromJson(v as Map<String,dynamic>,scholarship:widget.scholarships)).toList();
 }
 void reload(){if(!mounted)return;setState((){loader=load();});}
 void searchChanged(String _){debounce?.cancel();debounce=Timer(const Duration(milliseconds:400),reload);}
 @override Widget build(BuildContext context)=>SafeArea(child:RefreshIndicator(onRefresh:()async{reload();await loader;},child:CustomScrollView(slivers:[
  SliverToBoxAdapter(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1000),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Padding(padding:const EdgeInsets.fromLTRB(20,18,20,10),child:Row(children:[const Expanded(child:Text.rich(TextSpan(children:[TextSpan(text:'scholar',style:TextStyle(color:navy)),TextSpan(text:'ify.',style:TextStyle(color:blue))]),style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,letterSpacing:-1.4))),IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>session.loggedIn?const ProfileScreen():const LoginScreen())),icon:const CircleAvatar(backgroundColor:Color(0xFFE5EEFF),child:Icon(Icons.person_outline_rounded,color:blue)))])),
   Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:4),child:_hero(context)),
   Padding(padding:const EdgeInsets.fromLTRB(20,24,20,7),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(widget.scholarships?'Temukan Beasiswa':'Jelajahi Kesempatan',style:Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height:5),Text(widget.scholarships?'Pilihan beasiswa resmi dari penyelenggara.':'Temukan kompetisi sesuai minat dan jenjangmu.',style:const TextStyle(color:muted,fontSize:13)),
    const SizedBox(height:16),TextField(controller:search,onChanged:searchChanged,onSubmitted:(_)=>reload(),decoration:InputDecoration(prefixIcon:const Icon(Icons.search_rounded,color:blue),hintText:widget.scholarships?'Cari beasiswa, universitas, jenjang...':'Cari lomba, kategori, penyelenggara...',suffixIcon:IconButton(icon:const Icon(Icons.arrow_forward_rounded,color:blue),onPressed:reload))),
    const SizedBox(height:13),SizedBox(height:44,child:ListView(scrollDirection:Axis.horizontal,children:(widget.scholarships?locations:categories).map((label)=>Padding(padding:const EdgeInsets.only(right:7),child:ChoiceChip(label:Text(label,style:TextStyle(color:filter==label?Colors.white:ink,fontWeight:FontWeight.w700)),selected:filter==label,selectedColor:navy,showCheckmark:false,onSelected:(_){filter=label;reload();}))).toList())),
    const SizedBox(height:23),Row(children:[Icon(widget.scholarships?Icons.school_rounded:Icons.auto_awesome_rounded,color:blue),const SizedBox(width:8),Text(widget.scholarships?'Beasiswa Terbaru':'Lomba Terbaru',style:const TextStyle(color:ink,fontSize:19,fontWeight:FontWeight.w900))]),
   ])),
  ])))),
  FutureBuilder<List<Opportunity>>(future:loader,builder:(context,snapshot){
   if(snapshot.connectionState!=ConnectionState.done)return const SliverToBoxAdapter(child:Padding(padding:EdgeInsets.all(40),child:Center(child:CircularProgressIndicator())));
   if(snapshot.hasError)return SliverToBoxAdapter(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:600),child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[const Icon(Icons.wifi_off_rounded,color:muted,size:36),const SizedBox(height:10),const Text('Belum bisa memuat data dari server',style:TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:8),Text('${snapshot.error}',textAlign:TextAlign.center,style:const TextStyle(color:muted)),const SizedBox(height:12),OutlinedButton(onPressed:reload,child:const Text('Coba lagi'))])))));
   final items=snapshot.data??[];
   return SliverToBoxAdapter(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:1000),child:Padding(padding:const EdgeInsets.fromLTRB(16,11,16,25),child:items.isEmpty?const Padding(padding:EdgeInsets.all(30),child:Text('Belum ada informasi sesuai pencarian. Coba kata kunci lain.',textAlign:TextAlign.center)):LayoutBuilder(builder:(context,cs){
    if(cs.maxWidth<680)return Column(children:items.map((item)=>OpportunityCard(item:item)).toList());
    return Wrap(spacing:16,runSpacing:16,children:items.map((item)=>SizedBox(width:(cs.maxWidth-16)/2,child:OpportunityCard(item:item))).toList());
   })))));
  }),
 ])));
 Widget _hero(BuildContext context)=>Container(width:double.infinity,padding:EdgeInsets.symmetric(horizontal:MediaQuery.sizeOf(context).width<430?23:36,vertical:28),decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),gradient:LinearGradient(colors:widget.scholarships?const [Color(0xFF006A82),Color(0xFF24AAB0)]:const [navy,Color(0xFF2B5ED9),Color(0xFF4478FF)])),child:Stack(children:[
  Positioned(right:-12,top:-22,child:Icon(widget.scholarships?Icons.school:Icons.emoji_events_rounded,size:180,color:Colors.white.withValues(alpha:.08))),
  Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(widget.scholarships?'SCHOLARSHIP • DISCOVER':'DISCOVER • GROW • ACHIEVE',style:const TextStyle(color:Color(0xFFB8D9FF),fontSize:11,fontWeight:FontWeight.w900,letterSpacing:1.8)),
   const SizedBox(height:13),Text(widget.scholarships?'Belajar lebih jauh,\nmelangkah lebih tinggi.':'Peluang besar\ndimulai di sini.',style:const TextStyle(color:Colors.white,fontSize:29,fontWeight:FontWeight.w900,height:1.15,letterSpacing:-.7)),
   const SizedBox(height:13),const Text('Lomba dan beasiswa terpercaya untuk\nmasa depan yang kamu inginkan.',style:TextStyle(color:Color(0xFFDDE7FF),height:1.45,fontSize:13)),
   const SizedBox(height:20),FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:navy,padding:const EdgeInsets.symmetric(horizontal:17,vertical:12)),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>session.organizerApproved?UploadScreen(scholarship:widget.scholarships):session.loggedIn?const ApplyOrganizerScreen():const LoginScreen())),icon:const Icon(Icons.add_circle_outline,size:18),label:Text(widget.scholarships?'Publikasikan Beasiswa':'Publikasikan Lomba',style:const TextStyle(fontWeight:FontWeight.w800))),
  ]),
 ]));
}
