import 'package:flutter/material.dart';
abstract final class AppColors {
  static const background=Color(0xFFF8FAFC);
  static const indigo=Color(0xFF2563EB);
  static const deep=Color(0xFF0F172A);
  static const muted=Color(0xFF64748B);
  static const border=Color(0xFFE2E8F0);
}
ThemeData buildTheme({bool dark=false}) {
  final bg=dark?const Color(0xFF10141D):AppColors.background;
  final card=dark?const Color(0xFF171E2A):Colors.white;
  final ink=dark?const Color(0xFFF1F5F9):AppColors.deep;
  final muted=dark?const Color(0xFFCBD5E1):AppColors.muted;
  final border=dark?const Color(0xFF334155):AppColors.border;
  final scheme=ColorScheme.fromSeed(seedColor:AppColors.indigo,brightness:dark?Brightness.dark:Brightness.light).copyWith(primary:dark?const Color(0xFF8AB4F8):AppColors.indigo,surface:card,onSurface:ink);
  return ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:bg,
    appBarTheme:AppBarTheme(backgroundColor:bg,foregroundColor:ink,elevation:0,centerTitle:false),
    cardTheme:CardThemeData(color:card,surfaceTintColor:Colors.transparent,elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:border))),
    textTheme:TextTheme(headlineMedium:TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:ink),titleLarge:TextStyle(fontSize:19,fontWeight:FontWeight.w800,color:ink),titleMedium:TextStyle(fontSize:15,fontWeight:FontWeight.w700,color:ink),bodyMedium:TextStyle(fontSize:14,height:1.6,color:ink),bodySmall:TextStyle(fontSize:12,color:muted)),
    inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:card,contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:14),border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide(color:border)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide(color:border))),
    filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:scheme.primary,foregroundColor:scheme.onPrimary,padding:const EdgeInsets.symmetric(horizontal:20,vertical:14),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12))))) ;
}
