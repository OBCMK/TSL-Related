#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 0
#KeyWords 
#BeginContents
/*
V3.0_ changes for assignment in ENK
V2.4__Changes for floors
//V2.3__Adds Size to Material Name
//V2.2__Catches sheathing fillers and implemented tolerance
V2.1__Changed Grades to match Mitek
V2.0__18Oct2017__Will always do headers and flitch material
V1.9__Will also set material
V1.8__02Oct2017__Added bottom plate grade
V1.7__28Sept2017__Fixed spacing format
V1.6_April 4 2013__Added SYP
V1.5_RL_Mar 25 2010_Ajusted grades that do not exist anymore
Version 1.4 Some 2x on the flat would get the wrong grade. It is fixed
Version 1.3 Made changes for 3x and 4x material. Added DF#1 to list.
Version 1.2 Added option for 3x Bottom Plates
Version 1.1; Added choice for Floors
Version 1.0; Assing grades for Viceroy; RL
*/























Unit(1,"inch");


String sPath= _kPathHsbCompany+"\\Abbund\\Materials.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n Materials not been set, please run hsbMaterial Utility or contact SupportDesk");
	eraseInstance();
	return;
}

Map mp;
mp.readFromXmlFile(sPath);

String sMaterial[0];

if (mp.hasMap("MATERIAL[]"))
{
	Map mpMaterials=mp.getMap("MATERIAL[]");
	for(int i=0; i<mpMaterials.length(); i++)
	{
		Map mpMaterial=mpMaterials.getMap(i);
		if (mpMaterial.getString("MATERIAL")!="DEFAULT")
			sMaterial.append(mpMaterial.getString("MATERIAL"));
	}
}

if (sMaterial.length()==0)
{
	reportNotice("\n Materials not been set, please run hsbMaterial Utility or contact SupportDesk");
	eraseInstance();
	return;
}

//PropString arGrade2x4(2, sMaterial, T("Material"));


/*

String arGrade2x4[]={//2x4
"DF No.2" ,"DF No.2 T", "DF No.1", "DF 1800F 1.5E", "DF 2400F 1.7E", "DF 2850F 2.3E", "DF 2400F 1.8E", "DF No.2&BTR G"
};

//
//"DF STD/BTR","DF #1 BTR","DF #2 BTR","DF #2 PT",
//"HF STD/BTR","HF #2 BTR","HF PT STD/BTR","HF PT #2 BTR",
//"SPF(J)-#1/#2","SPF-#1/#2","SPF ACQ-#1/#2","SPF BOR-#1/#2"
//,"SYP-#1/#2"
//};

String arGradeRest[]={//rest
"DF No.2" ,"DF No.2 T", "DF No.1", "DF 1800F 1.5E", "DF 2400F 1.7E", "DF 2850F 2.3E", "DF 2400F 1.8E", "DF No.2&BTR G"
};
//"DF #1 BTR","DF #2 BTR","DF #2 PT",
//"HF STD/BTR","HF #2 BTR","HF PT STD/BTR","HF PT #2",
//"SPF(J)-#1/#2","SPF-#1/#2","SPF ACQ-#1/#2","SPF BOR-#1/#2"
//,"SYP-#1/#2"};
String arGradeHdr[]={//hdr
"DF No.2" ,"DF No.2 T", "DF No.1", "DF 1800F 1.5E", "DF 2400F 1.7E", "DF 2850F 2.3E", "DF 2400F 1.8E", "DF No.2&BTR G"
};
//"DF #2 BTR","HF #2 BTR","HF PT #2 BTR","PSL 2.0E",
//"SPF(J)-#1/#2","SPF-#1/#2","SPF ACQ-#1/#2","SPF BOR-#1/#2"
//};
String arGradeFloor[]={//rest
"DF No.2" ,"DF No.2 T", "DF No.1", "DF 1800F 1.5E", "DF 2400F 1.7E", "DF 2850F 2.3E", "DF 2400F 1.8E", "DF No.2&BTR G"
};
//"DF #2 BTR","DF #3 BTR",
//"HF STD/BTR","HF #2 BTR","HF PT STD/BTR","HF PT #2 BTR",
//"SPF(J)-#1/#2","SPF-#1/#2","SPF ACQ-#1/#2","SPF BOR-#1/#2"};
*/
String arSheathing[]=
{
	"OSB",
	"Plywood"
};









if (_bOnInsert||_bOnRecalc||_bOnElementConstructed) {

	String strApplyTo [] = {"Wall Lumber"," "};
	PropString strWallOrHdrOrFloor (0,strApplyTo,"Apply to");

	PropString Dummy0 (1," ","----");Dummy0.setReadOnly(1);
	PropString Dummy1 (2,"----","-------Wall Lumber-------");//Dummy1.setReadOnly(1);

	PropString All2x4 (3,sMaterial,"Grade for 2x Material");
	PropString stGradeBT(4, sMaterial, "Bottom Plate Grade");
	PropString AllRest (5,sMaterial,"Grade for Rest of Lumber (3x, 4x)",1);
	PropString xBot (6,sMaterial,"Grade for 3x Bottom Plates");
	

	PropString Dummy2 (7," ","----");Dummy2.setReadOnly(1);
	PropString Dummy3 (8,"----","----------Headers----------");//Dummy3.setReadOnly(1);
//
	PropString strHrdOnly (9,sMaterial,"2x Grade");
	PropString strHrdOnly3 (13,sMaterial,"3x Grade");
	PropString strHrdOnly4 (14,sMaterial,"4x Grade");
	PropString strHrdOnly5 (15,sMaterial,"6x Grade");
	PropString strHrdOnly6 (16,sMaterial,"8x Grade");
	PropString strHrdFlitch (10,sMaterial,"Flitch Material");
	
	PropString Dummy4 (11," ","----");Dummy4.setReadOnly(1);
	//PropString Dummy5 (12,"----","------------Floors-----------");//Dummy5.setReadOnly(1);
	//PropString FloorGrade (13,sMaterial,"Grade for Floor Joists");
	//String strYesNo[] = {"No","Yes"};//
	//PropString strYN (14,strYesNo,"Add Double Selection for LVL?"); 

	showDialog();

	if(strWallOrHdrOrFloor=="Wall Lumber"){
		PrEntity ssE("\nSelect a set of Wall elements",Element());
	 		if (ssE.go()) { 
			Entity ents[0];
	   			ents = ssE.set(); 
	   			for (int i=0; i<ents.length(); i++) {
				 ElementWall elW = (ElementWall)ents[i];
				if (elW.bIsValid()) {
					_Element.append(elW);
				} 
			}
		}
		for (int iElement=0;iElement<_Element.length();iElement++){
			Element el  = _Element[iElement];
			Beam arBm[] = el.beam();
			
			
			for (int i=0; i<arBm.length(); i++) {
				
				Beam bm = arBm[i];
				double dBmW;
				double dBmH;
				if(arBm[i].dH()<arBm[i].dW())
				{
					dBmW=arBm[i].dH();
					dBmH = arBm[i].dW();
				}
				else 
				{
					dBmW=arBm[i].dW();
					dBmH = arBm[i].dH();
				}
				
				String stSize = int(dBmW + U(0.9)) + "x" + int(dBmH + U(0.9)) + " ";
				
				if(arBm[i].type()!=_kHeader){
					//Bottom Plate
					if(arBm[i].type()==_kSFBottomPlate)
					{
						if (abs(dBmW - U(1.5)) > U(0.125) )
						{
							arBm[i].setMaterial(xBot);
							//arBm[i].setMaterial(stSize+xBot);
							//arBm[i].setColor(10);
						}
						else
						{ 
							arBm[i].setMaterial(stGradeBT);
							//arBm[i].setMaterial(stSize+stGradeBT);
							//arBm[i].setColor(10);
						}
					}
					
					else if(arBm[i].vecX().isParallelTo(el.vecY()) && dBmW > U(1.55)){
						arBm[i].setMaterial(AllRest);
						//arBm[i].setMaterial(stSize+AllRest);
					}
					else if(arBm[i].vecX().isParallelTo(el.vecX()) && dBmW > U(1.55)){
						arBm[i].setMaterial(AllRest);
						//arBm[i].setMaterial(stSize+AllRest);
					}
					else if( dBmW < U(1))
					{
						if(bm.material().makeUpper().find("GYP",0) > -1 || bm.material().makeUpper().find("DRY",0) > -1) bm.setMaterial("GYP");
						else bm.setMaterial(strHrdFlitch);
						
						bm.setGrade("");
						bm.setType(_kSheeting);
					}
					else{
						arBm[i].setMaterial(All2x4);
						//arBm[i].setMaterial(stSize+All2x4);
					}
				}
				if(bm.information() == "Solid Header")
				{
					if (abs(bm.dW() - U(1.5)) < U(0.125))
					{
						bm.setMaterial(strHrdOnly);
						//bm.setMaterial(stSize+strHrdOnly);
						
						if (strHrdOnly == "LVL 2.0E") {
							bm.setColor(10);
						}
						
					}
					else if (abs(bm.dW() - U(2.5)) < U(0.125))
					{
						bm.setMaterial(strHrdOnly3);
						//bm.setMaterial(stSize+strHrdOnly);
						
						if (strHrdOnly == "LVL 2.0E") {
							bm.setColor(10);
						}
						
					}
					else if (abs(bm.dW() - U(3.5)) < U(0.125))
					{
						bm.setMaterial(strHrdOnly4);
						//bm.setMaterial(stSize+strHrdOnly);
						
						if (strHrdOnly == "LVL 2.0E") {
							bm.setColor(10);
						}
						
					}
					else if (abs(bm.dW() - U(5.5)) < U(0.125))
					{
						bm.setMaterial(strHrdOnly5);
						//bm.setMaterial(stSize+strHrdOnly);
						
						if (strHrdOnly == "LVL 2.0E") {
							bm.setColor(10);
						}
						
					}
					else if (abs(bm.dW() - U(7.5)) < U(0.125))
					{
						bm.setMaterial(strHrdOnly6);
						//bm.setMaterial(stSize+strHrdOnly);
						
						if (strHrdOnly == "LVL 2.0E") {
							bm.setColor(10);
						}
						
					}
					
					
					
					
					else if (bm.dW() < U(1))
					{
						bm.setMaterial(strHrdFlitch);
						bm.setGrade("");
						bm.setType(_kSheeting);
					}
				}
			}
		}
	}
	
	/*else{
		PrEntity ssE("\nSelect a set of Floor/Roof elements",Element());
	 		if (ssE.go()) { 
			Entity ents[0];
	   			ents = ssE.set(); 
	   			for (int i=0; i<ents.length(); i++) {
				 ElementRoof elRoof = (ElementRoof)ents[i];
				if (elRoof.bIsValid()){
					_Element.append(elRoof);
				} 
			}
		}

		for (int iElement=0;iElement<_Element.length();iElement++){
			Element el  = _Element[iElement];
			Beam arBm[] = el.beam();
			for (int i=0;i<arBm.length();i++)
			{
				if(arBm[i].extrProfile() != "Rectangular")
				{
					arBm[i].setGrade(arBm[i].extrProfile());
					arBm[i].setName(arBm[i].extrProfile());
					arBm[i].setMaterial(arBm[i].extrProfile());
				}
				else{ 
				
					arBm[i].setGrade(FloorGrade);
					arBm[i].setMaterial(FloorGrade);
				}
			}
		}
		if(strYN=="Yes"){
			PrEntity ssE2("\nSelect a set of Beams to use Grade; LVL 2.0E",Beam());
		 		if (ssE2.go()) { 
				Entity ents[0];
		   			ents = ssE2.set(); 
		   			for (int i=0; i<ents.length(); i++) {
					 Beam bm = (Beam)ents[i]; 
					 _Beam.append(bm); 
				}
			}
			for (int i=0;i<_Beam.length();i++){
				Beam bm  = _Beam[i];
				bm.setGrade("LVL 2.0E");
				bm.setColor(10);
			}	
		}
	}*/		
}



eraseInstance();











#End
#BeginThumbnail


















#End