import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';

class CheckoutStepIndicator extends StatelessWidget {
  final int currentStep;
  const CheckoutStepIndicator({super.key, required this.currentStep});
  @override
  Widget build(BuildContext context) {
    final steps = ['Delivery','Payment','Review'];
    return Container(color:AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal:20,vertical:14),
      child:Row(children:List.generate(steps.length*2-1,(i){
        if (i.isOdd) return Expanded(child:Container(height:2,
            color:i~/2<currentStep?AppColors.primary:AppColors.divider));
        final idx=i~/2; final isDone=idx<currentStep; final isActive=idx==currentStep;
        return Column(children:[
          AnimatedContainer(duration: const Duration(milliseconds:300),
            width:32,height:32,
            decoration:BoxDecoration(
                color:isDone||isActive?AppColors.primary:AppColors.divider,shape:BoxShape.circle),
            child:Center(child:isDone
                ? const Icon(Icons.check_rounded,color:Colors.white,size:16)
                : Text('${idx+1}',style:GoogleFonts.jost(
                    color:isActive?Colors.white:AppColors.textLight,fontWeight:FontWeight.w700,fontSize:13)))),
          const SizedBox(height:4),
          Text(steps[idx],style:GoogleFonts.jost(fontSize:11,
              fontWeight:isActive?FontWeight.w600:FontWeight.w400,
              color:isActive?AppColors.primary:AppColors.textLight)),
        ]);
      })));
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstName,_lastName,_email,_phone,_address,_city,_state,_zip;
  String _country='Sri Lanka';
  String _delivery='standard';

  final List<Map<String,dynamic>> _opts=[
    {'id':'standard','title':'Standard Delivery','subtitle':'5–7 business days','price':9.99,'icon':Icons.local_shipping_outlined},
    {'id':'express','title':'Express Delivery','subtitle':'2–3 business days','price':19.99,'icon':Icons.flash_on_rounded},
    {'id':'overnight','title':'Overnight Delivery','subtitle':'Next business day','price':34.99,'icon':Icons.rocket_launch_outlined},
  ];

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final name = auth.userName;
    final parts = name.split(' ');
    _firstName = TextEditingController(text:parts.isNotEmpty?parts.first:'');
    _lastName  = TextEditingController(text:parts.length>1?parts.sublist(1).join(' '):'');
    _email     = TextEditingController(text:auth.userEmail);
    _phone     = TextEditingController(text:auth.userPhone);
    _address   = TextEditingController(text:auth.userAddress);
    _city      = TextEditingController();
    _state     = TextEditingController();
    _zip       = TextEditingController();
  }

  @override
  void dispose(){
    for(final c in [_firstName,_lastName,_email,_phone,_address,_city,_state,_zip]) c.dispose();
    super.dispose();
  }

  double get _deliveryFee => (_opts.firstWhere((o)=>o['id']==_delivery)['price'] as double);

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Delivery Details'),
        leading:IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded,size:20),
            onPressed:()=>Navigator.pop(context))),
      body:Column(children:[
        CheckoutStepIndicator(currentStep:0),
        Expanded(child:SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child:Form(key:_formKey,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            _sTitle('Contact Information'),
            const SizedBox(height:12),
            Row(children:[
              Expanded(child:_field('First Name',_firstName,validator:(v)=>v!.isEmpty?'Required':null)),
              const SizedBox(width:12),
              Expanded(child:_field('Last Name',_lastName)),
            ]),
            const SizedBox(height:12),
            _field('Email',_email,keyboard:TextInputType.emailAddress,
                validator:(v)=>!v!.contains('@')?'Invalid email':null),
            const SizedBox(height:12),
            _field('Phone',_phone,keyboard:TextInputType.phone),
            const SizedBox(height:24),
            _sTitle('Shipping Address'),
            const SizedBox(height:12),
            _field('Street Address',_address,validator:(v)=>v!.isEmpty?'Required':null),
            const SizedBox(height:12),
            Row(children:[
              Expanded(child:_field('City',_city)),
              const SizedBox(width:12),
              Expanded(child:_field('ZIP Code',_zip,keyboard:TextInputType.number)),
            ]),
            const SizedBox(height:12),
            _field('State / Province',_state),
            const SizedBox(height:12),
            Container(padding: const EdgeInsets.symmetric(horizontal:14,vertical:4),
              decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(12),
                  border:Border.all(color:AppColors.divider)),
              child:DropdownButtonHideUnderline(child:DropdownButton<String>(
                value:_country, isExpanded:true,
                style:GoogleFonts.jost(fontSize:14,color:AppColors.textDark),
                items:['Sri Lanka','India','United States','United Kingdom','Australia','Canada']
                    .map((c)=>DropdownMenuItem(value:c,child:Text(c))).toList(),
                onChanged:(v)=>setState(()=>_country=v!)))),
            const SizedBox(height:24),
            _sTitle('Delivery Method'),
            const SizedBox(height:12),
            ..._opts.map((opt){
              final sel=_delivery==opt['id'];
              return GestureDetector(onTap:()=>setState(()=>_delivery=opt['id'] as String),
                child:AnimatedContainer(duration: const Duration(milliseconds:200),
                  margin: const EdgeInsets.only(bottom:10),
                  padding: const EdgeInsets.all(14),
                  decoration:BoxDecoration(
                    color:sel?AppColors.primaryLight:AppColors.white,
                    borderRadius:BorderRadius.circular(14),
                    border:Border.all(color:sel?AppColors.primary:AppColors.divider,width:sel?2:1)),
                  child:Row(children:[
                    Container(padding: const EdgeInsets.all(8),
                      decoration:BoxDecoration(color:sel?AppColors.primary:AppColors.background,shape:BoxShape.circle),
                      child:Icon(opt['icon'] as IconData,color:sel?Colors.white:AppColors.textMedium,size:20)),
                    const SizedBox(width:12),
                    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      Text(opt['title'] as String,style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:14)),
                      Text(opt['subtitle'] as String,style:GoogleFonts.jost(fontSize:11,color:AppColors.textMedium)),
                    ])),
                    Text('\$${(opt['price'] as double).toStringAsFixed(2)}',
                        style:GoogleFonts.jost(fontWeight:FontWeight.w700,fontSize:15,
                            color:sel?AppColors.primary:AppColors.textDark)),
                    const SizedBox(width:8),
                    Container(width:20,height:20,
                      decoration:BoxDecoration(shape:BoxShape.circle,
                          border:Border.all(color:sel?AppColors.primary:AppColors.divider,width:2)),
                      child:sel?Container(margin: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color:AppColors.primary,shape:BoxShape.circle)):null),
                  ])));
            }),
            // Mini summary
            Container(margin: const EdgeInsets.only(top:8),
              padding: const EdgeInsets.all(16),
              decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(16),
                  border:Border.all(color:AppColors.divider)),
              child:Column(children:[
                Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
                  Text('Order Summary',style:GoogleFonts.cormorantGaramond(fontSize:16,fontWeight:FontWeight.w700)),
                  Text('${cart.itemCount} items',style:GoogleFonts.jost(fontSize:13,color:AppColors.textMedium)),
                ]),
                const SizedBox(height:10),
                _mRow('Subtotal','\$${cart.subtotal.toStringAsFixed(2)}'),
                const SizedBox(height:4),
                _mRow('Delivery','\$${_deliveryFee.toStringAsFixed(2)}'),
                const Padding(padding:EdgeInsets.symmetric(vertical:8),child:Divider()),
                _mRow('Total','\$${(cart.subtotal+_deliveryFee).toStringAsFixed(2)}',bold:true),
              ])),
            const SizedBox(height:100),
          ])))),
        Container(padding: const EdgeInsets.fromLTRB(20,12,20,32),
          decoration:BoxDecoration(color:AppColors.white,
              boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.08),blurRadius:16,offset: const Offset(0,-4))]),
          child:PrimaryButton(text:'Continue to Payment',icon:Icons.arrow_forward_rounded,
            onPressed:(){
              if (_formKey.currentState!.validate()) {
                final addr='${_address.text}, ${_city.text.isNotEmpty?_city.text+', ':''}$_country';
                Navigator.pushNamed(context, AppRouter.checkoutPay,
                    arguments:{'deliveryFee':_deliveryFee,'address':addr});
              }
            })),
      ]),
    );
  }

  Widget _sTitle(String t) => Text(t,style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700));

  Widget _field(String label, TextEditingController ctrl,{TextInputType? keyboard, String? Function(String?)? validator}) =>
    TextFormField(controller:ctrl, keyboardType:keyboard, validator:validator,
      decoration:InputDecoration(labelText:label));

  Widget _mRow(String l, String v, {bool bold=false}) =>
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      Text(l,style:GoogleFonts.jost(fontSize:bold?15:13,color:AppColors.textMedium,fontWeight:bold?FontWeight.w700:FontWeight.w400)),
      Text(v,style:GoogleFonts.jost(fontSize:bold?16:13,fontWeight:bold?FontWeight.w700:FontWeight.w600,
          color:bold?AppColors.primary:AppColors.textDark)),
    ]);
}
