#Version 7
#BeginDescription
Version 1.5   25.10.2006   dr@hsb-cad.com
DE
   - erzeugt eine Bohrung in einer frei wählbaren Zone eines Elementes und in Zone 0
   - wird optional ein Balken gewählt, so wird der Referenzpunkt auf die Stabachse projiziert
   - optionale Auswahl, ob die Bohrtiefe im Balken sich auf die gewählte Zone oder auf die
     Ständerebene beziehen soll
    - optionale Verteilung ergänzt (1.5)
EN
   - creates a drill combination in one zone of an element in zone 0
   - optional selection of one beam projects referencepoint to beam axis
   - drill depth reference can be selected
    - optional distribution added(1.5)



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*	
	Modified by: David Rueda, dr@hsb-cad.com
	Date: 23-Oct-2006
	Version: 1.5
	
	Modified by: David Rueda, dr@hsb-cad.com
	Date: 17-Oct-2006
	Version: 1.4

	Modified by: Roberto Hallo, rh@hsb-cad.com
	Date: 21-Mar-2006
	Version: 1.3

	Modified by: Roberto Hallo, rh@hsb-cad.com
	Date: 20-Mar-2006
   	Version: 1.2

	Modified by: Roberto Hallo, rh@hsb-cad.com
  	Date: 17-Mar-2006
   	Version: 1.1

	Author: Roberto Hallo, rh@hsb-cad.com
	Date: 11-Mar-2006
	Version: 1.0
	
*/

U(1,"mm");

//Properties
PropDouble dDistribution (4,0,T("Distribution Module")); 
int nArZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZone (0,nArZone,T("Zone:"),4 );
PropDouble dZDiam(0,U(50),T("Diameter Sheets:")); //Sheets Drill Diameter
PropDouble dZDepth (1,U(20),T("Depth Sheets:")); 	//Sheets Drill Depth
String strArDrillSide [] = {T("YES"),T("NO")};			// Drill from zone 0?
PropString strDrillSide (0, strArDrillSide, T("Drill from surface of zone 0")); 
PropDouble dSDiam(2,U(40),T("Diameter Zone 0:")); //StudDrill Diameter
PropDouble dSDepth (3,U(50),T("Depth Zone 0:"));	//Stud Drill Depth
int nFlip = -1;

//Insert
if( _bOnInsert )
{
	showDialogOnce();
	
	_Element.append(getElement(T("Select an element")));
	_PtG.append(getPoint(T("Select insertion point")));	
	
	if(dDistribution>0)
		_PtG.append(getPoint(T("Select extra point")));						
	
	//Get the element
	Element el = _Element[0];
	Point3d ptInsRef = el.zone(nZone).ptOrg();
			
	//Element vectors
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz= el.vecZ();
	
	//Realign _Pt0 to the closest point on the beam axis 
	PrEntity ssE(T("Select a beam") + " (" +T("optional")+")", Beam());
	int nBeamSelected;
	if (ssE.go()&&!nBeamSelected){ // let the prompt class do its job, only one run, it means, will allow customer select only one beam
		Beam ssBeam [] = ssE.beamSet();
		if (ssBeam.length()>0&&_PtG.length()>0){
			for(int i=0;i<_PtG.length();i++){
	
				//Project reference points to the picked zone
				_PtG[i]= _PtG[i]-vz*(vz.dotProduct(_PtG[i]- ptInsRef)+(el.zone(nZone).dH()*nFlip));	

				//Realigning points to beam's axis
				Beam bm=ssBeam[0];		
			
				//Defining plane in beam's X axis		
				Vector3d vbmZ=bm.vecD(vz);
				Vector3d vbmNormal=vbmZ.crossProduct(bm.vecX());
				Plane plnBm(bm.ptCen(),vbmNormal);
				_PtG[i]=_PtG[i].projectPoint(plnBm,0);reportMessage("\nBeam Selected");
			}
		}
	
	}

	// declare tsl props 
	TslInst tsl;
	String sScriptName = "hsbCombiDrill";

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	lstPropInt.append(nZone);

	lstPropDouble.append(dZDiam);
	lstPropDouble.append(dZDepth);	
	lstPropDouble.append(dSDiam);
	lstPropDouble.append(dSDepth);	

	lstPropString.append(strDrillSide);

	lstEnts[0] = el;
	
	if(dDistribution==0){ // there will be only one drilling
	
		//Clone tsl
		Point3d ptIns=_PtG[0];

		lstPoints[0] = ptIns;
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
	}
	
	else if (dDistribution>0){// could be more than one drilling
	
		Point3d ptIns1=_PtG[0]; 	
		Point3d ptIns2=_PtG[1]; 	

		//Finding number of possible insertions 	
		double dAllDist= U((ptIns1-ptIns2).length()); 
		if(dAllDist<dDistribution){ 		
			reportMessage("\n"+T("Distance between selected point is smaller than distribution property value"));
			eraseInstance(); 		
			showDialogOnce(); 		
			return 	
		}	
			
		//Finding number of possible insertions 	
		int nInsNum=dAllDist/dDistribution;  	
	
		//Finding distances for equilibrated insertions 	
		double dInsDist=dAllDist/nInsNum; 	 	
	
		//Inserting 	
		Vector3d vIns=ptIns2-ptIns1;
		vIns.normalize(); 		
		Point3d ptIns=ptIns1;		
		for(int i=0; i<=nInsNum;i++){
			lstPoints.setLength(0); 		
			lstPoints.append(ptIns); 		
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );  	
			ptIns+=vIns*dInsDist; 	
		} 	 
	}
	
	else if(dDistribution<0){ 	
		reportNotice("\n"+T("Wrong value for distribution porperty")); 	
		eraseInstance();
		return 
	}

	eraseInstance();
	return;
}//End if(_bOnInsert)
	
	
//Check if there is an element selected
if( _Element.length() == 0 ){
	eraseInstance(); 
	return;
}
			
if (nZone < 0)	
	nFlip = 1;

//Get the element
Element el = _Element[0];
				
//Element vectors
Vector3d vx = el.vecX();
Vector3d vy = el.vecY();
Vector3d  vz= el.vecZ();

Beam bmEl[] = el.beam();

//Project referencepoint to the picked zone 0
Point3d ptIns = el.zone(nZone).ptOrg();
_Pt0= _Pt0-vz*(vz.dotProduct(_Pt0- ptIns)+(el.zone(nZone).dH()*nFlip));

//Control the No Nail Zone
PLine plNoNa;
plNoNa.addVertex(_Pt0-vx*((dZDiam*.5)+5)+vy*((dZDiam*.5)+5));
plNoNa.addVertex(_Pt0+vx*((dZDiam*.5)+5)+vy*((dZDiam*.5)+5));
plNoNa.addVertex(_Pt0+vx*((dZDiam*.5)+5)-vy*((dZDiam*.5)+5));
plNoNa.addVertex(_Pt0-vx*((dZDiam*.5)+5)-vy*((dZDiam*.5)+5));
plNoNa.close();

//Asign the No Nail Area to all Zone
for(int h= 1; h<=abs(nZone);h++){
	ElemNoNail elNNail ( h*-nFlip, plNoNa);
	el.addTool(elNNail);
}
	
//Making drill in the element
ElemDrill ed (nZone, _Pt0, vz*nFlip,dZDepth,dZDiam,1);
el.addTool (ed);
	
if (strDrillSide == T("YES")){
	//Drill since the begenning of Zone 0
	Line lnD (_Pt0,vz);
	Plane plD(el.ptOrg(),vz);
	
	if(nFlip == 1)
		 plD.transformBy(-vz*el.zone(0).dH());
		 	
	Point3d ptD (lnD.intersect(plD,0)); //Point in Zone 0						
	Drill dr1 (ptD,vz*nFlip,dSDepth,dSDiam/2); //Make Drill
	dr1.addMeToGenBeamsIntersect(bmEl);
}
else{
	//Making drill at the zone 0
	Drill dr1 (_Pt0,vz*nFlip,dSDepth,dSDiam/2);
	dr1.addMeToGenBeamsIntersect(bmEl);
}

assignToElementGroup (el,TRUE,0,'E');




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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`/A_U\?^\/
MYT`:$GWS4/<I#:0PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!4^\*:W!F;5D!0`4`%`!0
M`^'_`%\?^\/YT`:$GWS4/<I#:0PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!4^\*:W$S-
MJR0H`*`"@`H`?#_KX_\`>'\Z`-"3[YJ'N4AM(84`%`!0`4`%`!0`4`%`!0`4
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
*)_JO^!5<!,#_V2@`
`

#End
