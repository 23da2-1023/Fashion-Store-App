import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';
import 'checkout_screen.dart' show CheckoutStepIndicator;

class CheckoutPaymentScreen extends StatefulWidget {
  final double deliveryFee;
  final String address;
  const CheckoutPaymentScreen({super.key, required this.deliveryFee, required this.address});
  @override
  State<CheckoutPaymentScreen> createState() => _CheckoutPaymentScreenState();
}

class _CheckoutPaymentScreenState extends State<CheckoutPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  String _method = 'card';
  final _cardNum  = TextEditingController();
  final _cardName = TextEditingController();
  final _expiry   = TextEditingController();
  final _cvv      = TextEditingController();

  final List<Map<String,dynamic>> _methods = [
    {'id':'card',   'title':'Credit / Debit Card',  'icon':Icons.credit_card_rounded},
    {'id':'paypal', 'title':'PayPal',                'icon':Icons.account_balance_wallet_outlined},
    {'id':'cod',    'title':'Cash on Delivery',      'icon':Icons.payments_outlined},
  ];

  @override
  void dispose(){
    for(final c in [_cardNum,_cardName,_expiry,_cvv]) c.dispose();
    super.dispose();
  }

  String get _label {
    if (_method=='paypal') return 'PayPal';
    if (_method=='cod')    return 'Cash on Delivery';
    final d=_cardNum.text.replaceAll(' ','');
    final last4=d.length>=4?d.substring(d.length-4):'****';
    return 'Card •••• $last4';
  }

  void _proceed(){
    if (_method!='card'){_nav();return;}
    if (_formKey.currentState!.validate()) _nav();
  }

  void _nav() => Navigator.pushNamed(context, AppRouter.checkoutReview,
    arguments:{'deliveryFee':widget.deliveryFee,'address':widget.address,'paymentMethod':_label});

  @override
  Widget build(BuildContext context){
    final cart  = context.watch<CartProvider>();
    final total = cart.subtotal + widget.deliveryFee;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Payment'),
        leading:IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded,size:20),
            onPressed:()=>Navigator.pop(context))),
      body: Form(key:_formKey,child:Column(children:[
        CheckoutStepIndicator(currentStep:1),
        Expanded(child:SingleChildScrollView(padding: const EdgeInsets.all(20),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Payment Method',style:GoogleFonts.cormorantGaramond(
                fontSize:22,fontWeight:FontWeight.w700,color:AppColors.textDark)),
            const SizedBox(height:14),
            ..._methods.map((m)=>_MethodTile(method:m,
                isSelected:_method==m['id'],
                onTap:()=>setState(()=>_method=m['id'] as String))),
            const SizedBox(height:20),
            if (_method=='card')...[
              Text('Card Details',style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
              const SizedBox(height:14),
              AnimatedBuilder(animation:Listenable.merge([_cardNum,_cardName,_expiry]),
                builder:(_,__)=>_CardPreview(number:_cardNum.text,name:_cardName.text,expiry:_expiry.text)),
              const SizedBox(height:20),
              TextFormField(controller:_cardNum,keyboardType:TextInputType.number,maxLength:19,
                decoration: const InputDecoration(labelText:'Card Number',counterText:'',
                    prefixIcon:Icon(Icons.credit_card_rounded,size:20,color:AppColors.textMedium)),
                inputFormatters:[FilteringTextInputFormatter.digitsOnly,_CardFmt()],
                validator:(v){
                  final d=v!.replaceAll(' ','');
                  if (d.isEmpty) return 'Enter card number';
                  if (d.length<16) return 'Enter a valid 16-digit number';
                  return null;
                },
                onChanged:(_)=>setState((){})),
              const SizedBox(height:12),
              TextFormField(controller:_cardName,textCapitalization:TextCapitalization.words,
                decoration: const InputDecoration(labelText:'Cardholder Name',
                    prefixIcon:Icon(Icons.person_outline,size:20,color:AppColors.textMedium)),
                validator:(v)=>v==null||v.trim().isEmpty?'Required':null,
                onChanged:(_)=>setState((){})),
              const SizedBox(height:12),
              Row(children:[
                Expanded(child:TextFormField(controller:_expiry,keyboardType:TextInputType.number,maxLength:5,
                  decoration: const InputDecoration(labelText:'Expiry (MM/YY)',counterText:''),
                  inputFormatters:[FilteringTextInputFormatter.digitsOnly,_ExpiryFmt()],
                  validator:(v){
                    if (v==null||v.length<5) return 'Invalid';
                    final m=int.tryParse(v.split('/')[0])??0;
                    if (m<1||m>12) return 'Invalid month';
                    return null;
                  },
                  onChanged:(_)=>setState((){}))),
                const SizedBox(width:12),
                Expanded(child:TextFormField(controller:_cvv,keyboardType:TextInputType.number,
                  maxLength:4,obscureText:true,
                  decoration: const InputDecoration(labelText:'CVV',counterText:'',
                      prefixIcon:Icon(Icons.lock_outline,size:18,color:AppColors.textMedium)),
                  inputFormatters:[FilteringTextInputFormatter.digitsOnly],
                  validator:(v)=>v==null||v.length<3?'Invalid CVV':null)),
              ]),
              const SizedBox(height:12),
              Row(children:[
                const Icon(Icons.lock_outline,size:16,color:AppColors.success),
                const SizedBox(width:6),
                Expanded(child:Text('Your card details are encrypted and secure',
                    style:GoogleFonts.jost(fontSize:12,color:AppColors.textMedium))),
              ]),
            ],
            if (_method=='paypal')
              Container(margin: const EdgeInsets.symmetric(vertical:10),
                padding: const EdgeInsets.all(24),
                decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(16),
                    border:Border.all(color:AppColors.divider)),
                child:Column(children:[
                  const Icon(Icons.account_balance_wallet_outlined,size:48,color:Color(0xFF003087)),
                  const SizedBox(height:10),
                  Text('You will be redirected to PayPal to complete your payment',
                      style:GoogleFonts.jost(fontSize:14,color:AppColors.textMedium),textAlign:TextAlign.center),
                ])),
            if (_method=='cod')
              Container(margin: const EdgeInsets.symmetric(vertical:10),
                padding: const EdgeInsets.all(16),
                decoration:BoxDecoration(color:AppColors.accentLight,borderRadius:BorderRadius.circular(14),
                    border:Border.all(color:AppColors.accent.withOpacity(0.3))),
                child:Row(children:[
                  const Icon(Icons.info_outline,color:AppColors.accent),
                  const SizedBox(width:10),
                  Expanded(child:Text('Pay with cash when your order is delivered. Additional fee may apply.',
                      style:GoogleFonts.jost(fontSize:13,color:AppColors.textDark))),
                ])),
            const SizedBox(height:100),
          ]))),
        Container(padding: const EdgeInsets.fromLTRB(20,12,20,32),
          decoration:BoxDecoration(color:AppColors.white,
              boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.08),blurRadius:16,offset: const Offset(0,-4))]),
          child:Column(children:[
            Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              Text('Total Amount',style:GoogleFonts.jost(fontSize:14,color:AppColors.textMedium)),
              Text('\$${total.toStringAsFixed(2)}',style:GoogleFonts.jost(
                  fontSize:18,fontWeight:FontWeight.w700,color:AppColors.primary)),
            ]),
            const SizedBox(height:12),
            PrimaryButton(text:'Review Order',icon:Icons.arrow_forward_rounded,onPressed:_proceed),
          ])),
      ])),
    );
  }
}

class _CardFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n){
    final d=n.text.replaceAll(' ','');
    final buf=StringBuffer();
    for(int i=0;i<d.length&&i<16;i++){if(i>0&&i%4==0)buf.write(' ');buf.write(d[i]);}
    final s=buf.toString();
    return TextEditingValue(text:s,selection:TextSelection.collapsed(offset:s.length));
  }
}

class _ExpiryFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n){
    final d=n.text.replaceAll('/','');
    if(d.isEmpty) return n.copyWith(text:'');
    final buf=StringBuffer();
    for(int i=0;i<d.length&&i<4;i++){if(i==2)buf.write('/');buf.write(d[i]);}
    final s=buf.toString();
    return TextEditingValue(text:s,selection:TextSelection.collapsed(offset:s.length));
  }
}

class _MethodTile extends StatelessWidget {
  final Map<String,dynamic> method; final bool isSelected; final VoidCallback onTap;
  const _MethodTile({required this.method,required this.isSelected,required this.onTap});
  @override
  Widget build(BuildContext context)=>GestureDetector(onTap:onTap,
    child:AnimatedContainer(duration: const Duration(milliseconds:200),
      margin: const EdgeInsets.only(bottom:10),
      padding: const EdgeInsets.symmetric(horizontal:16,vertical:14),
      decoration:BoxDecoration(
        color:isSelected?AppColors.primaryLight:AppColors.white,
        borderRadius:BorderRadius.circular(14),
        border:Border.all(color:isSelected?AppColors.primary:AppColors.divider,width:isSelected?2:1)),
      child:Row(children:[
        Icon(method['icon'] as IconData,color:isSelected?AppColors.primary:AppColors.textMedium,size:22),
        const SizedBox(width:12),
        Text(method['title'] as String,style:GoogleFonts.jost(
            fontWeight:isSelected?FontWeight.w600:FontWeight.w400,fontSize:14,color:AppColors.textDark)),
        const Spacer(),
        Container(width:20,height:20,
          decoration:BoxDecoration(shape:BoxShape.circle,
              border:Border.all(color:isSelected?AppColors.primary:AppColors.divider,width:2)),
          child:isSelected?Container(margin: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color:AppColors.primary,shape:BoxShape.circle)):null),
      ])));
}

class _CardPreview extends StatelessWidget {
  final String number,name,expiry;
  const _CardPreview({required this.number,required this.name,required this.expiry});
  @override
  Widget build(BuildContext context)=>Container(
    height:180,width:double.infinity,
    decoration:BoxDecoration(
      gradient: const LinearGradient(colors:[AppColors.primary,Color(0xFF0D5F58)],
          begin:Alignment.topLeft,end:Alignment.bottomRight),
      borderRadius:BorderRadius.circular(20),
      boxShadow:[BoxShadow(color:AppColors.primary.withOpacity(0.4),blurRadius:20,offset: const Offset(0,8))]),
    child:Stack(children:[
      Positioned(right:-30,top:-30,child:Container(width:140,height:140,
          decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white.withOpacity(0.05)))),
      Positioned(right:10,bottom:-40,child:Container(width:160,height:160,
          decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white.withOpacity(0.05)))),
      Padding(padding: const EdgeInsets.all(22),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
          Text('THE STYLE HUB',style:GoogleFonts.cormorantGaramond(
              color:AppColors.accent,fontWeight:FontWeight.w700,fontSize:14,letterSpacing:1)),
          const Icon(Icons.credit_card_rounded,color:Colors.white54,size:28),
        ]),
        const Spacer(),
        Text(number.isEmpty?'**** **** **** ****':number,
            style:GoogleFonts.jost(fontSize:18,fontWeight:FontWeight.w600,color:Colors.white,letterSpacing:2)),
        const SizedBox(height:12),
        Row(children:[
          Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Card Holder',style:GoogleFonts.jost(fontSize:10,color:Colors.white54,letterSpacing:0.5)),
            Text(name.isEmpty?'YOUR NAME':name.toUpperCase(),
                style:GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w600,color:Colors.white)),
          ]),
          const SizedBox(width:30),
          Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Expires',style:GoogleFonts.jost(fontSize:10,color:Colors.white54,letterSpacing:0.5)),
            Text(expiry.isEmpty?'MM/YY':expiry,
                style:GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w600,color:Colors.white)),
          ]),
        ]),
      ])),
    ]));
}
