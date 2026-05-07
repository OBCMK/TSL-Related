#Version 7
#BeginDescription
Version 1.2   03.08.2006   th@hsbCAD.de
    - Pfadänderung: XML-Datei wird aus dem Verzeichnis "hsbCompany" gelesen
Version 1.1   11.04.2006    th@hsbCAD.de
   - Vorgabepfad geändert
Version 1.0   10.04.2006    th@hsbCAD.de
   - definiert die Grenzwertzuordnung der WuP Aggregate

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	PropString sMat(0, "", T("Material"));
	PropString sAg1(1, "", T("Aggregat") + " 1");
	PropDouble dLimit(0, U(20), T("Limit Sheeting Thickness"));
	PropString sAg2(2, "", T("Aggregat") + " 2");
	sAg1.setDescription(T("Defniert Aggregat unterhalb des gewählten Grenzwertes"));
	sAg2.setDescription(T("Defniert Aggregat oberhalb des gewählten Grenzwertes"));	
	dLimit.setDescription(T("Defniert den Grenzwert der Aggregatzuordnung"));	
		
	String sPath = _kPathHsbCompany + "\\OLUX-WuP-AggregatZuordung.xml";

	_Map.readFromXmlFile(sPath);

	String sList[0];
	for (int i=0; i<_Map.length(); i++) {
		String sMyMat = _Map.keyAt(i);
		if (_Map.hasMap(sMyMat))		
		{
			Map mapSub = _Map.getMap(sMyMat);
			String sVal = sMyMat + " - " + mapSub.getString("Ag1") + " <= " + mapSub.getDouble("Limit")+ " > "+ mapSub.getString("Ag2");	
			sList.append(sVal);
		}	
	}

	
	
	
	for (int i = 0; i < sList.length();i++)
		for (int j = 0; j < sList.length()-1;j++)	
			if (sList[j] > sList[j+1]){
				String sTmp = sList[j];
				sList[j] = sList[j+1];
				sList[j+1] = sTmp;	
			}
	
	PropString sAssignList(3, sList, T("list of assignments (read only)"));
	sAssignList.setDescription(T("READONLY"));	

	
// _bOnInsert
	if(_bOnInsert)
	{
		showDialog();	
		sMat.makeUpper();
		sAg1.makeUpper();
		sAg2.makeUpper();
		
		_Map.readFromXmlFile(sPath);

				
		Map mapSub;
		mapSub.setString("Ag1", sAg1);
		mapSub.setString("Ag2", sAg2);
		mapSub.setDouble("Limit", dLimit);
		_Map.setString("Mat", sMat);
		_Map.setMap(sMat, mapSub);	
					
		_Map.writeToXmlFile(sPath);
		
		eraseInstance();	
		return;		
	}
	
	
	

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"``\`.H#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"3)W-\QZGO5"%!.X?,>H[T
M`#D^8W)_/VH0"9/]YOS-``21U8_G0``N<8#G/N:`%Q+_`'6_[Z_^O1H`$2`9
M(?\`[ZS1H`W=S@LP/H2:`%R?[S?G0!.G,:Y]!4L8Z@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@"MW;_>/\ZH0#[R_44`*_^M?ZC^5"V`;R3M49
M-`$R1*O)^8^II7&24@"@`H`:RAAAAD4`1/$5!*9(]*JXB2/_`%:_05+&/H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`K=V_P!X_P`ZH0#[R_44
M`$G$C_A_*A`31H$7W/4TFQCZ0$%Q*T17;@@^M4E<3=B2)_,C#$8)I/0$5C=/
MDE5&W/<57**Y9#@Q;^V,\5-M1D,4[N')"X5<_C3:0DQ@N96.%0$^P-/E079)
M%+*T@#I@>N#2:0TV-FN'CE*@+@>M"5Q-C[B5HMNT#G/6DE<;=A(+@R/M8`9Z
M8IM6!,)YVB<*H&,9YH2N#8MQ*T6W:!SGK22N#=B..Z9I%5@,$XXIN(KD\\GE
M1[@.<X%)*XVR!+IV=5(7!.*IQ%<MU!14:[;<=H7';-7RDW+$3^9&&[]ZEJPT
M13SM$X50,8SS32N#803F1BK8![8H:L"8V:X>.4J`N!ZT)7$V/N)6BV[0.<]:
M25QMV$@N#(^U@!GIBFU8$PGG:)PJ@8QGFA*X-EBI&5N[?[Q_G5"$/3GB@`3!
M<<]^N:`+52,*`(;I=T)Z\<TX[B9#`^VWDZ\=Q[\536HEL-6/-LS<YSG\O_UT
M7U%;042?Z(5[YQQ^?^-%M1WT'PKBU=N[`TGN"V(86=')1=QQZ9JF)%B*65I`
M'3`]<&I:12;(+G_7M^'\JI;$O<EO?X/Q_I4Q&R&12A1AQE01QWJEJ(==,'=6
M'0K_`(THC9)>_P`'X_TI1!D#+B-&_O`_SJA$EPS2&,8&2H/XFDM!L1AMNE4=
M`5'\J.@=2S</LB)!P3P*E+4;(((MT#G')X'X53>HDM!;23#%#WY%$D"&WG^M
M'^[_`(T1V!C!F&16]@:>XM@N"#,2.AQ_*A;`R:]_@_'^E3$;(6!B9'7N`1_6
MJW%L.NCN=6'0J#2B-EZH**W=O]X_SJA`/O+]10`2?ZQB.H((H0$ZL&4,.AJ1
MCJ`$(!!!Z&@#-.Y<KR/45H07TCQ`$.>G/XU#>I70HG*AD(YS_+-6272NRV*\
M<+V^E1U*Z%2&3RG+8SQCK5M7)3L3K=;G"[,9..M3RCN0W/\`KV_#^54MA/<E
MO?X/Q_I4Q&Q94WVJD=5`/Z4)Z@]BJ22!GMTJQ%F]_@_'^E1$;`)OLA[9/\Z.
MH=".U7?-D\A13EL"%D_X_!_O#^E"V#J+=MNE"`=/ZT1V!COL?_33]/\`Z]+F
M"Q"ZF";@\CD'UJMT+8?=D&12.A44HC8^9-ULC#JH%)/4'L52<]:LDM7O\'X_
MTJ(E,66/?:H1U50:$]0>Q5))`SVZ58C3K(LK=V_WC_.J$`^\OU%`"O\`ZU_P
M_E0@!',9YY4_I0T!.I#`$'(-2,6@`H`*`"@!CR*G'5O2G8!4.4!/<4@'4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`5N[?[Q_G5"`?>7ZB@!7_
M`-:_X?RH0"4`(,J<J<'O[T`2"9A]Y<^X-*P"^>/[C?Y_&BP7$,W'"'\>*+`-
M9W;OM'M3L`W&*`+$?^K7Z"I8QU`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`##$A)..OO3N`")`<@=/>BX`8T8Y(Y/O1<!/)3T_4T7`/)3T_4T7
M`/)3T_4T7`/)3T_4T7`/)3T_4T7`/)3T_4T7`/)3T_4T7`>```!T%(!:`"@`
@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``_]DT
`


#End
