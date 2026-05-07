#Version 7
#BeginDescription
Version 1.0   24.10.2006   th@hsbCAD.de
    - nummeriert HARTL Öffnungsstempel
    - keine plausibilitätsprüfung der Nummerierung !

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropString sPrefix(0,"", T("Prefix"));
	PropString sPostfix(1,"", T("Postfix"));
	PropInt nStartPosNum(0,1,T("Start Number"));
		
// bOnInsert
	if(_bOnInsert){
		showDialog();
		int nMyNum = nStartPosNum;
		TslInst tslop[0];
		PrEntity ssE("\n" + T("Select TSL's"),TslInst());
  		if (ssE.go()) 
		{
	   	Entity ents[0];
    		ents = ssE.set(); 
			for (int i=0; i<ents.length(); i++) 
			{
				TslInst tsl = (TslInst)ents[i];
				if (tsl.scriptName() == "HARTL Öffnungsstempel")
				{
					tsl.setPropString(8,sPrefix + " " + nMyNum + " " + sPostfix);			
					nMyNum++;
				}
			}	// next i ents	
		}//end if ssE.go
		eraseInstance();
		return;
	}// end bOnInsert
			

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
M"`"``)`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"PS[1UII7&E<B\YLUIR(UY
M$#3D$<TE$Q>C%>8GA#S24>XA$G/1CS0X]@)MQ]:@9)0`4`%`!0`4`-?I0!`\
MAZ"M%'N:1CW&K(V>:;2'**2$28[CFDXF(A=R=P/'I3T6@$B2AN#P:AJP$R=:
MD9!(O-6I6+4K(C;K51V-(.Z&R`D#%.+2>IC+<1"P[4229))(!LSWJ8;V`=$Q
M"BIEN,MU(!0`4`%`!0`V096A`5L8S5<UR^9L8.M7+8TEL,,;;LBJ4U:QSDB;
ML_,.*SE;H`UO]:,#BJ7P@6HB2?PK(8$`]:`()1AN*UCL;0V%7H*S>YE+<>4X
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
&$=*!`/_9
`


#End
