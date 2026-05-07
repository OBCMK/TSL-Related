#Version 7
#BeginDescription
Version 1.2    08.07.2005   th@hsbCAD.de
   - abweichende Stielabstände werden mit TSL LUX-Check visualisiert.
   - ersetzt TSL 'Rastermaße_prüfen'
Version 1.1   27.11.03  Author TH
prüft die Konstruktion der gewählten Konstruktion auf gültige Plattenmasse und auf ein Rasterabstand von mind. 625mm


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnInsert) {
	String sMsgTxt;
	sMsgTxt = T("Element(e) wählen") + "," + T("<ENTER> um fortzufahren");
	while (1) {
   		PrEntity ssE(sMsgTxt,Element());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 	_Element.append( (Element)ents[i]);
			
    		}
    		else {// no proper selection
    			break; // out of infinite while
		}
	//allow max 2 elements
	if (_Element.length()>=1) break;
    	}
	
	if (_Element.length()<=0) {
		eraseInstance();
		return;
	}

}

// check if TSL is attached to element, if not, do nothing
	if (_Element.length()==0) return; // 0 is a valid index now

// use the el element reference further on
	Element el[0]; 
	for (int i=0; i<_Element.length(); i++)   
		el.append(_Element[i]);
	CoordSys cs[0];
	for (int i=0; i<el.length(); i++)   
		cs.append(el[i].coordSys());

	Point3d p0[0];
	Vector3d vx[0],vy[0],vz[0];
	for (int i=0; i<cs.length(); i++)  {
		p0.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
	}

//loop over all elements
	for (int m = 0 ; m<el.length();m++) {
   	//get zones
  		ElemZone elzo[0];
   	for (int i=0; i<=10; i++) {
      	int j = i;
      	if (i>5) j = 5 - i;
      	elzo.append(el[m].zone(j));
   	}

   	//get sheets
   	_Sheet = el[m].sheet();
   	Sheet sh[0];
   	sh = _Sheet;

   	double dMaxW[0],dMaxH[0];
   	//get max dims
   	for (int i =0; i <= 10;i++) {
      	dMaxW.append(elzo[i].dVar(2));
      	dMaxH.append(elzo[i].dVar(5));
   	}

   	int bTooBig = FALSE;
   	for (int i =0; i < sh.length();i++) {
      	for (int j =5; j >= -5; j--) {
      		int k = j;
      			if (j<0) k=abs(j)+5;  
      			if (sh[i].myZoneIndex() == j) {	
				if( sh[i].solidLength() - U(0.01)> dMaxH[k]) {
					//reportNotice("\n1" + sh[i].solidLength());
					bTooBig = TRUE;
					sh[i].setColor(1);
				}
				else if( sh[i].solidWidth() - U(0.01) > dMaxW[k]) {
					if(sh[i].solidLength() - U(0.01) > dMaxW[k]  || sh[i].solidWidth() - U(0.01)> dMaxH[k]){
						bTooBig = TRUE;
						sh[i].setColor(1);
					//reportNotice("\n2" + sh[i].solidLength());
					}
				}
				}//end if myZoneIndex
      	}//end j
   	}//end i

   	if (bTooBig == TRUE) {
		reportNotice("\n\n" + T("Achtung, drohender Produktionsfehler!") +
		        "\n" + T("Es wurden zu große Plattendimensionen erkannt.") + 
		       "\n" + T("Bitte prüfen SIe Element") + " " +  el[m].number());
   }//end tooBig



_Beam = el[m].beam();
Beam arBeam[0];
arBeam = _Beam;

//START find all verical and horizontal beams and sort it from ptOrg____________________________
Beam bmV[0], bmH[0], bmHTop[0], bmHBot[0], bmTemp;
for (int i = 0; i < arBeam.length(); i++) {
	//find verticals
	if (arBeam[i].vecX().isParallelTo(_ZW)) {
		bmV.append(arBeam[i]);
		//bmV[bmV.length()-1].ptCen().vis(bmV.length()-1);
	}
	else if (arBeam[i].name("beamcode").token(0) == "U" ||
	           arBeam[i].name("beamcode").token(0) == "O") {
		bmH.append(arBeam[i]);
	}
}
//sort verticals
for (int i = 0; i < bmV.length(); i++) {
	for (int j = 0 ; j < bmV.length() - 1; j++) {
		if ( vx[m].dotProduct(bmV[j].ptCen() - p0[0]) > 
		    vx[m].dotProduct(bmV[j+1].ptCen() - p0[0])) {
			bmTemp = bmV [j+1];
			bmV [j+1] = bmV [j];
			bmV [j] = bmTemp;
		}
	}
}
//END find all verical and horizontal beams and sort it from ptOrg______________________________

	int bStudsTooFar=FALSE;
	String sScriptName = "LUX-Check"; // name of the script
	Vector3d vecUcsX = vx[m];
	Vector3d vecUcsY = vy[m];
	Vector3d vecUcsZ = vz[m];
	Beam lstBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		

	lstPropDouble.append(U(625));

	for (int i = 0; i < bmV.length()-1; i++) {
 		if (! (bmV[i].name("beamcode").token(3) == "G" || bmV[i].name("beamcode").token(3) == "T" || bmV[i].name() == "Öffnungsstiel") &&
     		 !(bmV[i+1].name("beamcode").token(3) == "G" || bmV[i+1].name("beamcode").token(3) == "T" || bmV[i+1].name() == "Öffnungsstiel" ) &&
     		abs(vx[m].dotProduct(bmV[i].ptCen() - bmV[i+1].ptCen())) - U(0.01) > U(645)) {

			bStudsTooFar = TRUE;
			lstBeams.setLength(0);
			lstBeams.append(bmV[i]);
			lstBeams.append(bmV[i+1]);
			TslInst tsl;
			reportNotice("\nsending.." + sScriptName);
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
    			lstPropInt, lstPropDouble,lstPropString ); // create new instance	
		}

	}	
	if (bStudsTooFar ==TRUE) {
	reportNotice("\n\n" + T("Achtung, drohender Produktionsfehler!") +
	       "\n" + T("Es wurden zu große Stielabstände erkannt.") + 
	      "\n" + T("Bitte prüfen Sie Element") + " " +  el[m].number());
	}	
}//end m

eraseInstance();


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":N4T"@`H`*`(G^\:M;#('
M^\:M;$L2F!8M_N'ZUG/<:):@`H`*`"@!DO\`JS51W*CN5ZT-AC=:I&4MQ*!%
MFV_U9^M93W$R4J#VJ;@-,8[4[@(8SV-%P&E6':G<!*8PH`*`"@`H`*!"8%`!
MMHN%A,&F`<B@0THI_A%.["R&F)>V13YF+E&F(]B/QI\PN4:48=ORIW0K,;3$
M%`!0`4`%`!0`4`%`!0`4`:=<IH%`!0`4`1/]XU:V&0/]XU:V)8E,"Q;_`'#]
M:SGN-$M0`4`%`!0`R7_5FJCN5'<KUH;#&ZU2,I;B4"+-M_JS]:RGN)DU0(*`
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
J$D<UFQCJ0@H`*`"@")_O&K6PR!_O&K6Q+$I@6+?[A^M9SW&B6H`*`/_9
`



#End
