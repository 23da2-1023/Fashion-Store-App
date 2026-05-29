import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});
  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _searchCtrl=TextEditingController();
  String _query='';

  final List<Map<String,String>> _faqs=[
    {'q':'How do I track my order?','a':'Go to My Orders in your profile. Each order shows live status. Tap an order to see full tracking details and estimated delivery.'},
    {'q':'What is your return policy?','a':'We offer a 30-day return policy. Items must be unworn and in original packaging with tags attached.'},
    {'q':'Are my payment details secure?','a':'Yes. We use industry-standard 256-bit SSL encryption. Your payment data is processed by certified PCI-DSS partners.'},
    {'q':'How long does delivery take?','a':'Standard: 5-7 days. Express: 2-3 days. Overnight: next business day. Free shipping on orders over \$150.'},
    {'q':'Can I change my delivery address?','a':'You can update your delivery address before the order is dispatched. Contact our support team immediately.'},
    {'q':'How do I use a coupon code?','a':'Apply your coupon code at checkout in the "Promo Code" field. The discount will be reflected in your order total.'},
  ];

  List<Map<String,String>> get _filtered=>_query.isEmpty?_faqs:_faqs.where((f)=>
    f['q']!.toLowerCase().contains(_query.toLowerCase())||
    f['a']!.toLowerCase().contains(_query.toLowerCase())).toList();

  @override
  void dispose(){_searchCtrl.dispose();super.dispose();}

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:AppColors.background,
    appBar:AppBar(title: const Text('Help & Support'),
        leading:IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded,size:20),
            onPressed:()=>Navigator.pop(context))),
    body:ListView(padding: const EdgeInsets.all(16),children:[
      // Contact cards
      Text('Contact Us',style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
      const SizedBox(height:12),
      Row(children:[
        _ContactCard(icon:Icons.chat_bubble_outline_rounded,label:'Live Chat',
            sub:'Available 9am-6pm',color:AppColors.primary,onTap:()=>_snack()),
        const SizedBox(width:10),
        _ContactCard(icon:Icons.email_outlined,label:'Email',
            sub:'support@stylehub.com',color:AppColors.accent,onTap:()=>_snack()),
        const SizedBox(width:10),
        _ContactCard(icon:Icons.phone_outlined,label:'Call Us',
            sub:'+1 800 STYLE',color: const Color(0xFF6D28D9),onTap:()=>_snack()),
      ]),
      const SizedBox(height:24),
      // Search
      TextField(controller:_searchCtrl,onChanged:(v)=>setState(()=>_query=v),
        decoration:InputDecoration(hintText:'Search FAQs...',
          prefixIcon: const Icon(Icons.search_rounded,color:AppColors.textMedium),
          suffixIcon:_query.isNotEmpty?IconButton(icon: const Icon(Icons.clear_rounded),
              onPressed:(){_searchCtrl.clear();setState(()=>_query='');}):null)),
      const SizedBox(height:20),
      Text('Frequently Asked Questions',
          style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
      const SizedBox(height:12),
      if (_filtered.isEmpty)
        Center(child:Padding(padding: const EdgeInsets.all(30),child:Column(children:[
          const Icon(Icons.search_off_rounded,size:48,color:AppColors.textLight),
          const SizedBox(height:12),
          Text('No results for "$_query"',style:GoogleFonts.jost(color:AppColors.textMedium)),
        ])))
      else
        ..._filtered.map((f)=>_FaqItem(question:f['q']!,answer:f['a']!)),
      const SizedBox(height:20),
      // CTA
      Container(padding: const EdgeInsets.all(20),
        decoration:BoxDecoration(gradient: const LinearGradient(
            colors:[AppColors.primary,Color(0xFF0A5951)]),
            borderRadius:BorderRadius.circular(16)),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Still need help?',style:GoogleFonts.cormorantGaramond(
              fontSize:20,fontWeight:FontWeight.w700,color:Colors.white)),
          const SizedBox(height:6),
          Text('Our team usually responds within 24 hours.',
              style:GoogleFonts.jost(fontSize:13,color:Colors.white.withOpacity(0.8))),
          const SizedBox(height:16),
          ElevatedButton(onPressed:()=>_showTicket(),
            style:ElevatedButton.styleFrom(backgroundColor:AppColors.accent,
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))),
            child:Text('Submit a Ticket',style:GoogleFonts.jost(fontWeight:FontWeight.w600,color:Colors.white))),
        ])),
      const SizedBox(height:20),
    ]),
  );

  void _snack(){ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content:Text('Coming soon!',style:GoogleFonts.jost()),
    backgroundColor:AppColors.primary,behavior:SnackBarBehavior.floating,
    shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));}

  void _showTicket(){
    final s=TextEditingController(),m=TextEditingController();
    showModalBottomSheet(context:context,isScrollControlled:true,backgroundColor:Colors.transparent,
      builder:(_)=>Padding(padding:EdgeInsets.only(bottom:MediaQuery.of(context).viewInsets.bottom),
        child:Container(decoration: const BoxDecoration(color:AppColors.white,
            borderRadius:BorderRadius.vertical(top:Radius.circular(24))),
          padding: const EdgeInsets.all(24),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            Center(child:Container(width:40,height:4,
                decoration:BoxDecoration(color:AppColors.divider,borderRadius:BorderRadius.circular(2)))),
            const SizedBox(height:20),
            Text('Submit a Ticket',style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
            const SizedBox(height:16),
            TextField(controller:s,decoration: const InputDecoration(labelText:'Subject')),
            const SizedBox(height:12),
            TextField(controller:m,maxLines:4,decoration: const InputDecoration(labelText:'Message')),
            const SizedBox(height:16),
            PrimaryButton(text:'Send Ticket',onPressed:(){
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content:Text('Ticket submitted! We\'ll be in touch.',style:GoogleFonts.jost()),
                backgroundColor:AppColors.success,behavior:SnackBarBehavior.floating,
                shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));
            }),
            const SizedBox(height:8),
          ]))));
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon; final String label,sub; final Color color; final VoidCallback onTap;
  const _ContactCard({required this.icon,required this.label,required this.sub,
    required this.color,required this.onTap});
  @override
  Widget build(BuildContext context)=>Expanded(child:GestureDetector(onTap:onTap,
    child:Container(padding: const EdgeInsets.symmetric(vertical:14,horizontal:10),
      decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(14),
          boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.05),blurRadius:8,offset: const Offset(0,3))]),
      child:Column(children:[
        Container(padding: const EdgeInsets.all(10),
          decoration:BoxDecoration(color:color.withOpacity(0.1),shape:BoxShape.circle),
          child:Icon(icon,color:color,size:22)),
        const SizedBox(height:8),
        Text(label,style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:12,color:AppColors.textDark)),
        Text(sub,style:GoogleFonts.jost(fontSize:10,color:AppColors.textMedium),textAlign:TextAlign.center),
      ]))));
}

class _FaqItem extends StatefulWidget {
  final String question,answer;
  const _FaqItem({required this.question,required this.answer});
  @override
  State<_FaqItem> createState()=>_FaqItemState();
}
class _FaqItemState extends State<_FaqItem>{
  bool _exp=false;
  @override
  Widget build(BuildContext context)=>Container(
    margin: const EdgeInsets.only(bottom:10),
    decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(14),
        boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.04),blurRadius:6,offset: const Offset(0,2))]),
    child:Theme(data:Theme.of(context).copyWith(dividerColor:Colors.transparent),
      child:ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal:16,vertical:4),
        childrenPadding: const EdgeInsets.fromLTRB(16,0,16,14),
        title:Text(widget.question,style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:14,color:AppColors.textDark)),
        trailing:AnimatedRotation(turns:_exp?0.5:0,duration: const Duration(milliseconds:200),
            child: const Icon(Icons.keyboard_arrow_down_rounded,color:AppColors.primary)),
        onExpansionChanged:(v)=>setState(()=>_exp=v),
        children:[Text(widget.answer,style:GoogleFonts.jost(fontSize:13,color:AppColors.textMedium,height:1.6))])));
}
