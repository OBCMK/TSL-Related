#Version 8
#BeginDescription
Version 1.92 Fixed a bug for the 116.625 walls.  They are now DF#2 not HF#2
Version 1.91 changed the 2x6 material to HF for the 9-8-9 walls
Version 1.9 Removed Message on wall and script continues execution
Version 1.8 Added some standard wall heiht notes
Version 1.7 PSL, LSL Revised. 
Version 1.6 Combined TIS_DET_ImportedWOGradeMaterial to this script, added a filter for PSL grades
Version 1.5 Revised the fonctionality completely. Has now direct matches and ranges
version 1.4 Was not picking up the correct grades
v1.3: 2x4 and 2x6 are treated differently 
v1.2: Added Material
v1.1: 09-Jul-2007: David Rueda (dr@hsb-cad.com)
v1.0: 06-Jul-2007: David Rueda (dr@hsb-cad.com)
*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 NORTH AMERICA

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 92
#KeyWords 
#BeginContents
U(1,"inch");

//CONSTANT VALUES
//Sizes
double dRealDepthForNominal4, dRealDepthForNominal6, dRealDepthForNominal8; //Real values
dRealDepthForNominal4=U(88.9,3.5);
dRealDepthForNominal6=U(139.7,5.5);
dRealDepthForNominal8=U(3387.09,7.25);
//Beam types
String sKingType="King Stud";
String sSupportingType="Supporting beam";
String sJackOverType="Jack over opening";
String sJackUnderType="Jack under opening";
String sTransomType="Transom";
String sSillType="Sill";
String sBraceType="Brace";

PropString sKingsTitle(0,"","King stud");
sKingsTitle.setReadOnly(true);
PropString sK2x4Material(1,"DF","2x4 - Material");
PropString sK2x4Grade(2,"STUD","2x4 - Grade");
PropString sK2x6Material(3,"DF","2x6 - Material");
PropString sK2x6Grade(4,"2","2x6 - Grade");
PropString sK2x8Material(5,"DF","2x8 - Material");
PropString sK2x8Grade(6,"2","2x8 - Grade");

PropString sSupportingTitle(7,"","Supporting beam");
sSupportingTitle.setReadOnly(true);
PropString sSup2x4Material(8,"DF","2x4 - Material    ");
PropString sSup2x4Grade(9,"STUD","2x4 - Grade    ");
PropString sSup2x6Material(10,"DF","2x6 - Material    ");
PropString sSup2x6Grade(11,"2","2x6 - Grade    ");
PropString sSup2x8Material(12,"DF","2x8 - Material    ");
PropString sSup2x8Grade(13,"2","2x8 - Grade    ");

PropString sJackOverTitle(14,"","Jack over opening");
sJackOverTitle.setReadOnly(true);
PropString sJO2x4Material(15,"DF","2x4 - Material  ");
PropString sJO2x4Grade(16,"STUD","2x4 - Grade  ");
PropString sJO2x6Material(17,"DF","2x6 - Material  ");
PropString sJO2x6Grade(18,"STUD","2x6 - Grade  ");
PropString sJO2x8Material(19,"DF","2x8 - Material  ");
PropString sJO2x8Grade(20,"2","2x8 - Grade  ");

PropString sJackUnderTitle(21,"","Jack under opening");
sJackUnderTitle.setReadOnly(true);
PropString sJU2x4Material(22,"DF","2x4 - Material     ");
PropString sJU2x4Grade(23,"STUD","2x4 - Grade     ");
PropString sJU2x6Material(24,"DF","2x6 - Material     ");
PropString sJU2x6Grade(25,"STUD","2x6 - Grade     ");
PropString sJU2x8Material(26,"DF","2x8 - Material     ");
PropString sJU2x8Grade(27,"2","2x8 - Grade     ");

PropString sTransomTitle(28,"","Transom");
sTransomTitle.setReadOnly(true);
PropString sT2x4Material(29,"SPF","2x4 - Material ");
PropString sT2x4Grade(30,"2","2x4 - Grade ");
PropString sT2x6Material(31,"HF","2x6 - Material ");
PropString sT2x6Grade(32,"2","2x6 - Grade ");
PropString sT2x8Material(33,"HF","2x8 - Materia l");
PropString sT2x8Grade(34,"2","2x8 - Grade ");

PropString sSillsTitle(35,"","Sills");
sSillsTitle.setReadOnly(true);
PropString sS2x4Material(36,"SPF","2x4 - Material      ");
PropString sS2x4Grade(37,"2","2x4 - Grade      ");
PropString sS2x6Material(38,"HF","2x6 - Material      ");
PropString sS2x6Grade(39,"2","2x6 - Grade      ");
PropString sS2x8Material(40,"HF","2x8 - Material      ");
PropString sS2x8Grade(41,"2","2x8 - Grade      ");

PropString sCrippleS(42,"","Cripple stabilizers");
sCrippleS.setReadOnly(true);
PropString sCS1x4Material(43,"SPF","1x4 - Material  ");
PropString sCS1x4Grade(44,"3","1x4 - Grade  ");
PropString sCS1x6Material(45,"PONDPINE","1x6 - Material  ");
PropString sCS1x6Grade(46,"0","1x6 - Grade  ");
PropString sCS1x8Material(47,"PONDPINE","1x8 - Material  ");
PropString sCS1x8Grade(48,"0","1x8 - Grade  ");

PropString sAdvanced(49,"","Extra feature");
sAdvanced.setReadOnly(true);
PropDouble dTolerance(0,0,"Tolerance");

if (_bOnInsert)
{
PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go())
	{
		Entity ents[0]; 
		ents = ssE.set(); 
		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++)
		{
			if (ents[i].bIsKindOf(Wall()))
			{
				Element el = (Element) ents[i]; // cast the entity to a element    
				_Element.append(el);
			}
		}
 	}
	showDialogOnce("_Default");
	return;
}

//Checking element selected
if(_Element.length()==0){
	eraseInstance();
	return;
}

for(int i=0;i<_Element.length();i++){
	Element el=_Element[i];
	
	//Get all beams of wall
	Beam bmAll[]=el.beam();
	CoordSys csEl=el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	_Pt0=csEl.ptOrg();

	//FILTERING BEAMS
	for(int b=0;b<bmAll.length();b++){
		Beam bm=bmAll[b];
		String sType=bm.name("type");
	        double dDepth=bm.dD(vz);
		double dMinValue4, dMaxValue4, dMinValue6, dMaxValue6, dMinValue8, dMaxValue8;
		double dLimit=U(.1,.001);
		dMinValue4=dRealDepthForNominal4-dTolerance-dLimit;	
		dMaxValue4=dRealDepthForNominal4+dTolerance+dLimit;
		dMinValue6=dRealDepthForNominal6-dTolerance-dLimit;	
		dMaxValue6=dRealDepthForNominal6+dTolerance+dLimit;
		dMinValue8=dRealDepthForNominal8-dTolerance-dLimit;	
		dMaxValue8=dRealDepthForNominal8+dTolerance+dLimit;
		
		//KINGS
		if(sType==sKingType){
			if(dMinValue4<=dDepth&&dDepth<=dMaxValue4){
				bm.setMaterial(sK2x4Material);
				bm.setGrade(sK2x4Grade);
			}
			if(dMinValue6<=dDepth&&dDepth<=dMaxValue6){
				bm.setMaterial(sK2x6Material);
				bm.setGrade(sK2x6Grade);
			}
			if(dMinValue8<=dDepth&&dDepth<=dMaxValue8){
				bm.setMaterial(sK2x8Material);
				bm.setGrade(sK2x8Grade);
			}
		}
		
		//JACKS / SUPPORTING
		if(sType==sSupportingType){
			if(dMinValue4<=dDepth&&dDepth<=dMaxValue4){
				bm.setMaterial(sSup2x4Material);
				bm.setGrade(sSup2x4Grade);
			}
			if(dMinValue6<=dDepth&&dDepth<=dMaxValue6){
				bm.setMaterial(sSup2x6Material);
				bm.setGrade(sSup2x6Grade);
			}
			if(dMinValue8<=dDepth&&dDepth<=dMaxValue8){
				bm.setMaterial(sSup2x8Material);
				bm.setGrade(sSup2x8Grade);
			}
		}
		
		//CRIPPLE / JACK OVER OPENING
		if(sType==sJackOverType){		
			if(dMinValue4<=dDepth&&dDepth<=dMaxValue4){
				bm.setMaterial(sJO2x4Material);
				bm.setGrade(sJO2x4Grade);
			}
			if(dMinValue6<=dDepth&&dDepth<=dMaxValue6){
				bm.setMaterial(sJO2x6Material);
				bm.setGrade(sJO2x6Grade);
			}
			if(dMinValue8<=dDepth&&dDepth<=dMaxValue8){
				bm.setMaterial(sJO2x8Material);
				bm.setGrade(sJO2x8Grade);
			}		
		}
		
		//CRIPPLE / JACK UNDER OPENING
		if(sType==sJackUnderType){
			if(dMinValue4<=dDepth&&dDepth<=dMaxValue4){
				bm.setMaterial(sJU2x4Material);
				bm.setGrade(sJU2x4Grade);
			}
			if(dMinValue6<=dDepth&&dDepth<=dMaxValue6){
				bm.setMaterial(sJU2x6Material);
				bm.setGrade(sJU2x6Grade);
			}
			if(dMinValue8<=dDepth&&dDepth<=dMaxValue8){
				bm.setMaterial(sJU2x8Material);
				bm.setGrade(sJU2x8Grade);
			}
		}
	
		//TRANSOM
		if(sType==sTransomType){
			if(dMinValue4<=dDepth&&dDepth<=dMaxValue4){
				bm.setMaterial(sT2x4Material);
				bm.setGrade(sT2x4Grade);
			}
			if(dMinValue6<=dDepth&&dDepth<=dMaxValue6){
				bm.setMaterial(sT2x6Material);
				bm.setGrade(sT2x6Grade);
			}
			if(dMinValue8<=dDepth&&dDepth<=dMaxValue8){
				bm.setMaterial(sT2x8Material);
				bm.setGrade(sT2x8Grade);
			}
		}
	
		//SILL
		if(sType==sSillType){
			if(dMinValue4<=dDepth&&dDepth<=dMaxValue4){
				bm.setMaterial(sS2x4Material);
				bm.setGrade(sS2x4Grade);
			}
			if(dMinValue6<=dDepth&&dDepth<=dMaxValue6){
				bm.setMaterial(sS2x6Material);
				bm.setGrade(sS2x6Grade);
			}
			if(dMinValue8<=dDepth&&dDepth<=dMaxValue8){
				bm.setMaterial(sS2x8Material);
				bm.setGrade(sS2x8Grade);
			}
		}
		
		//CRIPPLE STABILIZER
		if(sType==sBraceType){
			if(dMinValue4<=dDepth&&dDepth<=dMaxValue4){
				bm.setMaterial(sCS1x4Material);
				bm.setGrade(sCS1x4Grade);
			}
			if(dMinValue6<=dDepth&&dDepth<=dMaxValue6){
				bm.setMaterial(sCS1x6Material);
				bm.setGrade(sCS1x6Grade);
			}
			if(dMinValue8<=dDepth&&dDepth<=dMaxValue8){
				bm.setMaterial(sCS1x8Material);
				bm.setGrade(sCS1x8Grade);
			}
		}		
	}
}















////////////////////////////////////////////////////////////////////////////////////////
///Start the Vertical Grading
///Start the Vertical Grading
///Start the Vertical Grading
///Start the Vertical Grading
///Start the Vertical Grading
///Start the Vertical Grading
///

///This is the tolerance value
double dTolerance2 = U(0.031);///set to 1/32

//Grades not to touch

//Grades to ignor... do not modify these
String arMaterialNoTouch[] = {"PSL","LVL","LSL"};

///////////////////////////////////////
//////////2x4 
///////////////////////////////////////
double dDirect2x4 [0];
String sGradesD2x4[0];
String sMatD2x4[0];

//Standard Wall Heights
//8'1 1/8" 	inch = 97.125 		-1.5 = 95.625
//9'1 1/8" 	inch = 109.125 	-1.5 = 107.625
//9'8 9/16" 	inch = 116.5625 	-1.5 = 115.0625
//10'1 1/8" 	inch = 121.125 	-1.5 = 119.625
//10'8 9/16" 	inch = 128.5625 	-1.5 = 127.0625
//To have the components imported from waf to grade properly you must set a direct match to the wall height

dDirect2x4.append(U(116.625));		sGradesD2x4.append("2");	sMatD2x4.append("DF");
dDirect2x4.append(U(168));		sGradesD2x4.append("2");	sMatD2x4.append("SP");
dDirect2x4.append(U(192));		sGradesD2x4.append("DSS");	sMatD2x4.append("SP");

double dRangesFrom2x4[0];
double dRangesTo2x4[0];
String sGrades2x4[0];
String sMat2x4[0];


//Fill ranges. Ranges must not contain gaps
dRangesFrom2x4.append(U(0));		dRangesTo2x4.append(U(144));		sGrades2x4.append("STUD");		sMat2x4.append("DF");
dRangesFrom2x4.append(U(144));		dRangesTo2x4.append(U(168));		sGrades2x4.append("2");			sMat2x4.append("SP");
dRangesFrom2x4.append(U(168));		dRangesTo2x4.append(U(192));		sGrades2x4.append("DSS");	sMat2x4.append("SP");
dRangesFrom2x4.append(U(192));		dRangesTo2x4.append(U(1000));		sGrades2x4.append("2x4s over 192inches!");	sMat2x4.append("TIS DOES NOT STOCK");

///////////////////////////////////////
//////////2x6
///////////////////////////////////////
double dDirect2x6 [0];
String sGradesD2x6[0];
String sMatD2x6[0];

dDirect2x6.append(U(104.625));		sGradesD2x6.append("STUD");	sMatD2x6.append("DF");
dDirect2x6.append(U(116.625));		sGradesD2x6.append("2");	sMatD2x6.append("DF");
dDirect2x6.append(U(144));		sGradesD2x6.append("2");	sMatD2x6.append("DF");
dDirect2x6.append(U(288));		sGradesD2x6.append("2");	sMatD2x6.append("HF");

double dRangesFrom2x6[0];
double dRangesTo2x6[0];
String sGrades2x6[0];
String sMat2x6[0];


//Fill ranges. Ranges must not contain gaps
dRangesFrom2x6.append(U(0));		dRangesTo2x6.append(U(104.625));	sGrades2x6.append("STUD");		sMat2x6.append("DF");
dRangesFrom2x6.append(U(104.625));	dRangesTo2x6.append(U(116.625));		sGrades2x6.append("2");			sMat2x6.append("DF");
dRangesFrom2x6.append(U(116.625));		dRangesTo2x6.append(U(288));		sGrades2x6.append("2");			sMat2x6.append("HF");
dRangesFrom2x6.append(U(288));		dRangesTo2x6.append(U(10000));		sGrades2x6.append("2x6s over 24foot!");	sMat2x6.append("TIS DOES NOT STOCK");

////////////////////////////////////////
//Finish


for(int i=0;i<_Element.length();i++){
	Element el=_Element[i];
	
	int nTSLGo=1;
	TslInst arTSL[]=el.tslInst();
	for(int t=0;t<arTSL.length();t++){
		String strName = arTSL[t].scriptName();strName.makeUpper();
		if(strName=="TIS_WAF_COMPONENT"){
			Map mpTSL=arTSL[t].map();
			String strGo = mpTSL.getString("Grades");
			if(strGo != "Go")nTSLGo=0;
		}
	}

	CoordSys csEl=el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	Beam arBmAll[]=el.beam();
	
	//Check if we need to stop and wait
	Beam arPlates[0];
	for(int b=0;b<arBmAll.length();b++){
		int nTypesToUse[]={_kSFTopPlate, _kSFBottomPlate , _kSFAngledTPLeft , _kSFAngledTPRight};
		if(nTypesToUse.find(arBmAll[b].type())==1)arPlates.append(arBmAll[b]);
	}

	//if(arPlates.length()==0 || _bOnElementConstructed || nTSLGo==0){
	//	Display dp(12);
	//	dp.textHeight(U(1));
	//	dp.draw("Vertical grading TSL is waiting for wall to be constructed.",_Pt0,el.vecX(),-el.vecZ(),1,2);
	//	return;
	//}
	
	Beam arBmVertical[]=vx.filterBeamsPerpendicularSort(arBmAll);

	for(int i=0;i<arBmVertical.length();i++){
		Beam bm=arBmVertical[i];bm.envelopeBody().vis();
		
		String strMaterial=bm.material();strMaterial.makeUpper();
		int nNT=0;
		for(int t=0;t<arMaterialNoTouch.length();t++){
			if(arMaterialNoTouch[t].spanIncluding(strMaterial)==arMaterialNoTouch[t])nNT=1;
		}

		if(nNT==0){
			
			double TwoByWhat;
			if(bm.dW() < bm.dH())TwoByWhat=bm.dH();
			else TwoByWhat=bm.dW();
		
			double dLength=bm.solidLength();
		
			if(abs(TwoByWhat-U(3.5)) <= U(0.1)){//Is 2x4
				int nDone=0;
				
				for(int i=0;i<dDirect2x4.length();i++){
					if(abs(dLength-dDirect2x4[i])<=dTolerance2){
						bm.setGrade(sGradesD2x4[i]);
						bm.setMaterial(sMatD2x4[i]);
						nDone=1;
					}	
				}
				while(nDone == 0){
						for(int f=0;f<dRangesFrom2x4.length();f++){
						double dLRange=dRangesFrom2x4[f];
						double dRRange=dRangesTo2x4[f];
						if( dLength-dLRange >= (-1*dTolerance2) && dRRange-dLength >= (-1*dTolerance2)){
							bm.setGrade(sGrades2x4[f]);
							bm.setMaterial(sMat2x4[f]);
							nDone=1;
						}
					}
				}
			}
			else{//2x6
				int nDone=0;
				
				for(int i=0;i<dDirect2x6.length();i++){
					if(abs(dLength-dDirect2x6[i])<=dTolerance2){
						bm.setGrade(sGradesD2x6[i]);
						bm.setMaterial(sMatD2x6[i]);
						nDone=1;
					}
				}
				while(nDone == 0){
					for(int f=0;f<dRangesFrom2x6.length();f++){
							double dLRange=dRangesFrom2x6[f];
						double dRRange=dRangesTo2x6[f];
						if( dLength-dLRange >= (-1*dTolerance2) && dRRange-dLength >= (-1*dTolerance2)){
							bm.setGrade(sGrades2x6[f]);
							bm.setMaterial(sMat2x6[f]);
							nDone=1;
						}
					}
				}
			}		
		}
	}
}

eraseInstance();
return;
















#End
#BeginThumbnail



#End
