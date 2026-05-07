#Version 7
#BeginDescription
version:1.1, Author: Roberto Hallo, rh@hsb-cad.com, date: 2006/Nov/15

version:1.0, Author: Roberto Hallo, rh@hsb-cad.com, date: 2006/Nov/8




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
U(1,"mm");

//Props and basics
String sBmType [] ={T("Non supporting beams"), T("Supporting beams"), T("Jacks over openings")};
PropString sBeamType (0, sBmType , T("Select Beam to be Deleted"));
int nBeamType = sBmType.find(sBeamType);

String sBmDel [] = {T("Left"),T("Rigth"),T("Both")};
PropString sBeamDel (1, sBmDel, T("Beam side to be deleted"));
int nBeamDel = sBmDel.find(sBeamDel);

String sBmQty [] = {T("One"),T("Two"),T("All")};
PropString sBeamQty (2, sBmQty, T("Quantity of beams to be deleted"));
int nBeamQty = sBmQty .find(sBeamQty);

String sBmSill [] = {T("No"), T("Header Length Line"),T("Non supporting beams")};
PropString sBeamSill (3, sBmSill, T("Stretch beam to"));
int nBeamSill = sBmSill.find(sBeamSill);

// bOnInsert
	if(_bOnInsert){
		
		_Opening.append(getOpening("\n" + T("Select opening")));
		
		showDialog();
		return;
	}//End On Insert

Opening op = _Opening[0];
Element el = op.element();

//Check if beam exists
	if(_Map.hasInt("nNumber"))
	{
		int j = _Map.getInt("nNumber");
		for(int k = 1;k<=j;k++)
		{
			if(_Map.hasEntity("bmKing_"+k))
			{
				Point3d ptCenL = _Map.getPoint3d("ptbmCen_"+k);
				Vector3d vecvxL = _Map.getVector3d("vecvx_"+k);
				Vector3d vecvyL = _Map.getVector3d("vecvy_"+k);
				Vector3d vecvzL = _Map.getVector3d("vecvz_"+k);
				double dXLengthL = _Map.getDouble("dXLength_"+k);
				double dYWidthL = _Map.getDouble("dYWidth_"+k);
				double dZHeightL = _Map.getDouble("dZHeight_"+k);
		
				String strNameL = _Map.getString("strName_"+k);
				String strInformationL = _Map.getString("strInformation_"+k);
				String strLabelL = _Map.getString("strLabel_"+k);
				String strGradeL = _Map.getString("strGrade_"+k);
				String strMaterialL =_Map.getString("strMaterial_"+k);
				String strBmCodeL = _Map.getString("strBmCode_"+k);
				int nTypeL = _Map.getInt("nType_"+k);
				String strhsbIdL = _Map.getString("strhsbId_"+k);
				String strProfileL = 	_Map.getString("strProfile_"+k);
				String strLayerL = _Map.getString("strLayer_"+k);
				int nColorL = _Map.getInt("nColor_"+k);
				
				Beam bmKingL;
				bmKingL.dbCreate(ptCenL, vecvxL, vecvyL, vecvzL, dXLengthL, dYWidthL, dZHeightL);
				bmKingL.setName(strNameL);
				bmKingL.setInformation (strInformationL);
				bmKingL.setLabel(strLabelL);
				bmKingL.setGrade(strGradeL);
				bmKingL.setMaterial(strMaterialL);	
				bmKingL.setBeamCode(strBmCodeL);
				bmKingL.setType(nTypeL);
				bmKingL.setHsbId(strhsbIdL);
				bmKingL.setColor(nColorL);
		
				bmKingL.assignToElementGroup(el, TRUE,0,'E');
				_Beam.append(bmKingL);

			}//end if
		}//next k
	}//end if

if(_Map.hasEntity("bmSuportingsL")){
	
 		Point3d ptCenL = _Map.getPoint3d("ptbmCenL");
		Vector3d vecvxL = _Map.getVector3d("vecvxL");
		Vector3d vecvyL = _Map.getVector3d("vecvyL");
		Vector3d vecvzL = _Map.getVector3d("vecvzL");
		double dXLengthL = _Map.getDouble("dXLengthL");
		double dYWidthL = _Map.getDouble("dYWidthL");
		double dZHeightL = _Map.getDouble("dZHeightL");
		
		String strNameL = _Map.getString("strNameL");
		String strInformationL = _Map.getString("strInformationL");
		String strLabelL = _Map.getString("strLabelL");
		String strGradeL = _Map.getString("strGradeL");
		String strMaterialL =_Map.getString("strMaterialL");
		String strBmCodeL = _Map.getString("strBmCodeL");
		int nTypeL = _Map.getInt("nTypeL");
		String strhsbIdL = _Map.getString("strhsbIdL");
		String strProfileL = 	_Map.getString("strProfileL");
		String strLayerL = _Map.getString("strLayerL");
		int nColorL = _Map.getInt("nColorL");
				
		Beam bmSuportingL;
		bmSuportingL.dbCreate(ptCenL, vecvxL, vecvyL, vecvzL, dXLengthL, dYWidthL, dZHeightL);
		bmSuportingL.setName(strNameL);
		bmSuportingL.setInformation (strInformationL);
		bmSuportingL.setLabel(strLabelL);
		bmSuportingL.setGrade(strGradeL);
		bmSuportingL.setMaterial(strMaterialL);	
		bmSuportingL.setBeamCode(strBmCodeL);
		bmSuportingL.setType(nTypeL);
		bmSuportingL.setHsbId(strhsbIdL);
		bmSuportingL.setColor(nColorL);
		
		_Map.setEntity("bmSuportingL",bmSuportingL);
		bmSuportingL.assignToElementGroup(el, TRUE,0,'E');
		_Beam.append(bmSuportingL);
}

if(_Map.hasEntity("bmSuportingsR")){
	
  		Point3d ptCenR = _Map.getPoint3d("ptbmCenR");
		Vector3d vecvxR = _Map.getVector3d("vecvxR");
		Vector3d vecvyR = _Map.getVector3d("vecvyR");
		Vector3d vecvzR = _Map.getVector3d("vecvzR");
		double dXLengthR = _Map.getDouble("dXLengthR");
		double dYWidthR = _Map.getDouble("dYWidthR");
		double dZHeightR = _Map.getDouble("dZHeightR");
		
		String strNameR = _Map.getString("strNameR");
		String strInformationR = _Map.getString("strInformationR");
		String strLabelR = _Map.getString("strLabelR");
		String strGradeR = _Map.getString("strGradeR");
		String strMaterialR =_Map.getString("strMaterialR");
		String strBmCodeR = _Map.getString("strBmCodeR");
		int nTypeR = _Map.getInt("nTypeR");
		String strhsbIdR = _Map.getString("strhsbIdR");
		String strProfileR = 	_Map.getString("strProfileR");
		String strLayerR = _Map.getString("strLayerR");
		int nColorR = _Map.getInt("nColorR");
				
		Beam bmSuportingsR;
		bmSuportingsR.dbCreate(ptCenR, vecvxR, vecvyR, vecvzR, dXLengthR, dYWidthR, dZHeightR);
		bmSuportingsR.setName(strNameR);
		bmSuportingsR.setInformation (strInformationR);
		bmSuportingsR.setLabel(strLabelR);
		bmSuportingsR.setGrade(strGradeR);
		bmSuportingsR.setMaterial(strMaterialR);	
		bmSuportingsR.setBeamCode(strBmCodeR);
		bmSuportingsR.setType(nTypeR);
		bmSuportingsR.setHsbId(strhsbIdR);
		bmSuportingsR.setColor(nColorR);
		
		_Map.setEntity("bmSuportingsR",bmSuportingsR);
		bmSuportingsR.assignToElementGroup(el, TRUE,0,'E');
		_Beam.append(bmSuportingsR);
}

if(_Map.hasEntity("bmJacksL")){
  		
 		Point3d ptCenL = _Map.getPoint3d("ptbmCenL");
		Vector3d vecvxL = _Map.getVector3d("vecvxL");
		Vector3d vecvyL = _Map.getVector3d("vecvyL");
		Vector3d vecvzL = _Map.getVector3d("vecvzL");
		double dXLengthL = _Map.getDouble("dXLengthL");
		double dYWidthL = _Map.getDouble("dYWidthL");
		double dZHeightL = _Map.getDouble("dZHeightL");
		
		String strNameL = _Map.getString("strNameL");
		String strInformationL = _Map.getString("strInformationL");
		String strLabelL = _Map.getString("strLabelL");
		String strGradeL = _Map.getString("strGradeL");
		String strMaterialL =_Map.getString("strMaterialL");
		String strBmCodeL = _Map.getString("strBmCodeL");
		int nTypeL = _Map.getInt("nTypeL");
		String strhsbIdL = _Map.getString("strhsbIdL");
		String strProfileL = 	_Map.getString("strProfileL");
		String strLayerL = _Map.getString("strLayerL");
		int nColorL = _Map.getInt("nColorL");
				
		Beam bmJacksL;
		bmJacksL.dbCreate(ptCenL, vecvxL, vecvyL, vecvzL, dXLengthL, dYWidthL, dZHeightL);
		bmJacksL.setName(strNameL);
		bmJacksL.setInformation (strInformationL);
		bmJacksL.setLabel(strLabelL);
		bmJacksL.setGrade(strGradeL);
		bmJacksL.setMaterial(strMaterialL);	
		bmJacksL.setBeamCode(strBmCodeL);
		bmJacksL.setType(nTypeL);
		bmJacksL.setHsbId(strhsbIdL);
		bmJacksL.setColor(nColorL);
		
		_Map.setEntity("bmJacksL",bmJacksL);
		bmJacksL.assignToElementGroup(el, TRUE,0,'E');
		_Beam.append(bmJacksL);
}

if(_Map.hasEntity("bmJacksR")){
	
  		Point3d ptCenR = _Map.getPoint3d("ptbmCenR");
		Vector3d vecvxR = _Map.getVector3d("vecvxR");
		Vector3d vecvyR = _Map.getVector3d("vecvyR");
		Vector3d vecvzR = _Map.getVector3d("vecvzR");
		double dXLengthR = _Map.getDouble("dXLengthR");
		double dYWidthR = _Map.getDouble("dYWidthR");
		double dZHeightR = _Map.getDouble("dZHeightR");
		
		String strNameR = _Map.getString("strNameR");
		String strInformationR = _Map.getString("strInformationR");
		String strLabelR = _Map.getString("strLabelR");
		String strGradeR = _Map.getString("strGradeR");
		String strMaterialR =_Map.getString("strMaterialR");
		String strBmCodeR = _Map.getString("strBmCodeR");
		int nTypeR = _Map.getInt("nTypeR");
		String strhsbIdR = _Map.getString("strhsbIdR");
		String strProfileR = 	_Map.getString("strProfileR");
		String strLayerR = _Map.getString("strLayerR");
		int nColorR = _Map.getInt("nColorR");
				
		Beam bmJacksR;
		bmJacksR.dbCreate(ptCenR, vecvxR, vecvyR, vecvzR, dXLengthR, dYWidthR, dZHeightR);
		bmJacksR.setName(strNameR);
		bmJacksR.setInformation (strInformationR);
		bmJacksR.setLabel(strLabelR);
		bmJacksR.setGrade(strGradeR);
		bmJacksR.setMaterial(strMaterialR);	
		bmJacksR.setBeamCode(strBmCodeR);
		bmJacksR.setType(nTypeR);
		bmJacksR.setHsbId(strhsbIdR);
		bmJacksR.setColor(nColorR);
		
		_Map.setEntity("bmJacksR",bmJacksR);
		bmJacksR.assignToElementGroup(el, TRUE,0,'E');
		_Beam.append(bmJacksR);
}

_Map = Map();
assignToElementGroup(el,TRUE,0,'E');

Beam bmWall [] = el.beam();

CoordSys cs = el.coordSys();
	
Vector3d vx = cs.vecX();
Vector3d vy = cs.vecY();
Vector3d vz = cs.vecZ();
	
vx.vis(cs.ptOrg());
vy.vis(cs.ptOrg());
vz.vis(cs.ptOrg());

PLine plOp = op.plShape();
PlaneProfile ppOp (plOp );
ppOp.shrink(-200);
PLine plOpBody [] = ppOp.allRings();
Body bdOp (plOpBody [0],vz*U(200), 0);
bdOp.vis(1);
		
Beam bmIntersect [] = bdOp.filterGenBeamsIntersect(bmWall);
int k = bmIntersect.length();
		
Beam bmSuportings [0], bmKing [0], bmSill [0], bmJacks [0];
		
for (int k=0; k<bmIntersect.length();k++)
	{
		if(bmIntersect[k].type()==_kKingStud)
			bmKing.append(bmIntersect[k]);
		if(bmIntersect[k].type()==_kSFSupportingBeam)
			bmSuportings.append(bmIntersect[k]);
		if(bmIntersect[k].type()==_kSill)
			bmSill.append(bmIntersect[k]);
		if(bmIntersect[k].type()==_kSFJackOverOpening)
			bmJacks.append(bmIntersect[k]);
	}
		
_Pt0 = cs.ptOrg(); 

bmKing = vx.filterBeamsPerpendicularSort(bmKing);
bmSuportings = vx.filterBeamsPerpendicularSort(bmSuportings);
bmJacks = vx.filterBeamsPerpendicularSort(bmJacks);

if(!(bmKing.length() == 2 || bmKing.length() == 4))
{
	reportNotice("This TSL only can be applied to openings with 2 or 4 non supporting beams");
	eraseInstance();
	return;		
}
	
if(nBeamType==0)
{
	if(bmKing.length() == 2)
	{
		if(nBeamDel ==0 || nBeamDel ==2)//Left
		{
			int nNumber = 0;
			
			if(_Map.hasInt("nNumber" ))
			{
				nNumber = _Map.getInt("nNumber");
			}
			
			nNumber ++;
			
			_Map.setInt("nNumber",nNumber);
			_Map.setEntity("bmKing_"+nNumber ,bmKing[0]); 				_Map.setPoint3d("ptbmCen_"+nNumber, bmKing[0].ptCen());
			_Map.setVector3d("vecvx_"+nNumber,bmKing[0].vecX());		_Map.setVector3d("vecvy_"+nNumber,bmKing[0].vecY());
			_Map.setVector3d("vecvz_"+nNumber,bmKing[0].vecZ());		_Map.setDouble("dXLength_"+nNumber,bmKing[0].dL());
			_Map.setDouble("dYWidth_"+nNumber,bmKing[0].dW());		_Map.setDouble("dZHeight_"+nNumber,bmKing[0].dH());
			_Map.setString("strProfile_"+nNumber,bmKing[0].name("profile"));	_Map.setString("strMaterial_"+nNumber,bmKing[0].name("material"));
			_Map.setString("strLabel_"+nNumber,bmKing[0].name("label"));	_Map.setString("strBmCode_"+nNumber,bmKing[0].name("beamcode"));
			_Map.setInt("nType_"+nNumber,_kKingStud);						_Map.setString("strLayer_"+nNumber,bmKing[0].name("layer"));
			_Map.setString("strhsbId_"+nNumber,bmKing[0].name("hsbId"));	_Map.setString("strName_"+nNumber,bmKing[0].name("name"));
			_Map.setString("strInformation_"+nNumber,bmKing[0].name("information"));	_Map.setString("strGrade_"+nNumber,bmKing[0].name("grade"));
			_Map.setInt("nColor_"+nNumber,bmKing[0].color());
			bmKing[0].dbErase();

			if(nBeamSill == 1)
			{
				reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
			}
			if(nBeamSill == 2)
			{
				reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
			}
		}
		
		if(nBeamDel ==1 || nBeamDel ==2)//Right
		{
			int nNumber = 0;
			
			if(_Map.hasInt("nNumber" ))
			{
				nNumber = _Map.getInt("nNumber");
			}
			
			nNumber ++;
			
			_Map.setInt("nNumber",nNumber);
			_Map.setEntity("bmKing_"+nNumber ,bmKing[1]);
			_Map.setPoint3d("ptbmCen_"+nNumber, bmKing[1].ptCen());
			_Map.setVector3d("vecvx_"+nNumber,bmKing[1].vecX());
			_Map.setVector3d("vecvy_"+nNumber,bmKing[1].vecY());
			_Map.setVector3d("vecvz_"+nNumber,bmKing[1].vecZ());
			_Map.setDouble("dXLength_"+nNumber,bmKing[1].dL());
			_Map.setDouble("dYWidth_"+nNumber,bmKing[1].dW());
			_Map.setDouble("dZHeight_"+nNumber,bmKing[1].dH());
			_Map.setString("strProfile_"+nNumber,bmKing[1].name("profile"));
			_Map.setString("strMaterial_"+nNumber,bmKing[1].name("material"));
			_Map.setString("strLabel_"+nNumber,bmKing[1].name("label"));
			_Map.setString("strBmCode_"+nNumber,bmKing[1].name("beamcode"));
			_Map.setInt("nType_"+nNumber,_kKingStud);
			_Map.setString("strLayer_"+nNumber,bmKing[1].name("layer"));
			_Map.setString("strhsbId_"+nNumber,bmKing[1].name("hsbId"));
			_Map.setString("strName_"+nNumber,bmKing[1].name("name"));
			_Map.setString("strInformation_"+nNumber,bmKing[1].name("information"));
			_Map.setString("strGrade_"+nNumber,bmKing[1].name("grade"));
			_Map.setInt("nColor_"+nNumber,bmKing[1].color());
			bmKing[1].dbErase();

			if(nBeamSill == 1)
			{
				reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
			}
			if(nBeamSill == 2)
			{
				reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
			}
		}
	
	}
	
	if(bmKing.length() == 4)
	{
		if(nBeamDel ==0 || nBeamDel ==2)//Left
		{
			if(nBeamQty==0 || nBeamQty==2 )
			{
				int nNumber = 0;
			
				if(_Map.hasInt("nNumber" ))
				{
					nNumber = _Map.getInt("nNumber");
				}
			
				nNumber ++;
			
				_Map.setInt("nNumber",nNumber);
				_Map.setEntity("bmKing_"+nNumber ,bmKing[0]); 				_Map.setPoint3d("ptbmCen_"+nNumber, bmKing[0].ptCen());
				_Map.setVector3d("vecvx_"+nNumber,bmKing[0].vecX());		_Map.setVector3d("vecvy_"+nNumber,bmKing[0].vecY());
				_Map.setVector3d("vecvz_"+nNumber,bmKing[0].vecZ());		_Map.setDouble("dXLength_"+nNumber,bmKing[0].dL());
				_Map.setDouble("dYWidth_"+nNumber,bmKing[0].dW());		_Map.setDouble("dZHeight_"+nNumber,bmKing[0].dH());
				_Map.setString("strProfile_"+nNumber,bmKing[0].name("profile"));	_Map.setString("strMaterial_"+nNumber,bmKing[0].name("material"));
				_Map.setString("strLabel_"+nNumber,bmKing[0].name("label"));	_Map.setString("strBmCode_"+nNumber,bmKing[0].name("beamcode"));
				_Map.setInt("nType_"+nNumber,_kKingStud);						_Map.setString("strLayer_"+nNumber,bmKing[0].name("layer"));
				_Map.setString("strhsbId_"+nNumber,bmKing[0].name("hsbId"));	_Map.setString("strName_"+nNumber,bmKing[0].name("name"));
				_Map.setString("strInformation_"+nNumber,bmKing[0].name("information"));	_Map.setString("strGrade_"+nNumber,bmKing[0].name("grade"));
				_Map.setInt("nColor_"+nNumber,bmKing[0].color());
				bmKing[0].dbErase();
				
				if(nBeamSill == 1)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}
				if(nBeamSill == 2)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}

			}
			
			if(nBeamQty==1 || nBeamQty==2 )
			{
				int nNumber = 0;
			
				if(_Map.hasInt("nNumber" ))
				{
					nNumber = _Map.getInt("nNumber");
				}
			
				nNumber ++;
				
				_Map.setInt("nNumber",nNumber);
				_Map.setEntity("bmKing_"+nNumber ,bmKing[1]);
				_Map.setPoint3d("ptbmCen_"+nNumber, bmKing[1].ptCen());
				_Map.setVector3d("vecvx_"+nNumber,bmKing[1].vecX());
				_Map.setVector3d("vecvy_"+nNumber,bmKing[1].vecY());
				_Map.setVector3d("vecvz_"+nNumber,bmKing[1].vecZ());
				_Map.setDouble("dXLength_"+nNumber,bmKing[1].dL());
				_Map.setDouble("dYWidth_"+nNumber,bmKing[1].dW());
				_Map.setDouble("dZHeight_"+nNumber,bmKing[1].dH());
				_Map.setString("strProfile_"+nNumber,bmKing[1].name("profile"));
				_Map.setString("strMaterial_"+nNumber,bmKing[1].name("material"));
				_Map.setString("strLabel_"+nNumber,bmKing[1].name("label"));
				_Map.setString("strBmCode_"+nNumber,bmKing[1].name("beamcode"));
				_Map.setInt("nType_"+nNumber,_kKingStud);
				_Map.setString("strLayer_"+nNumber,bmKing[1].name("layer"));
				_Map.setString("strhsbId_"+nNumber,bmKing[1].name("hsbId"));
				_Map.setString("strName_"+nNumber,bmKing[1].name("name"));
				_Map.setString("strInformation_"+nNumber,bmKing[1].name("information"));
				_Map.setString("strGrade_"+nNumber,bmKing[1].name("grade"));
				_Map.setInt("nColor_"+nNumber,bmKing[1].color());
				bmKing[1].dbErase();
				
				if(nBeamSill == 1)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}
				if(nBeamSill == 2)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}
			}
		}
		
		if(nBeamDel ==1 || nBeamDel ==2)
		{
			if(nBeamQty==0 || nBeamQty==2 )
			{
				int nNumber = 0;
			
				if(_Map.hasInt("nNumber" ))
				{
					nNumber = _Map.getInt("nNumber");
				}
			
				nNumber ++;
			
				_Map.setInt("nNumber",nNumber);
				_Map.setEntity("bmKing_"+nNumber ,bmKing[bmKing.length()-1]); 				_Map.setPoint3d("ptbmCen_"+nNumber, bmKing[bmKing.length()-1].ptCen());
				_Map.setVector3d("vecvx_"+nNumber,bmKing[bmKing.length()-1].vecX());		_Map.setVector3d("vecvy_"+nNumber,bmKing[bmKing.length()-1].vecY());
				_Map.setVector3d("vecvz_"+nNumber,bmKing[bmKing.length()-1].vecZ());		_Map.setDouble("dXLength_"+nNumber,bmKing[bmKing.length()-1].dL());
				_Map.setDouble("dYWidth_"+nNumber,bmKing[bmKing.length()-1].dW());		_Map.setDouble("dZHeight_"+nNumber,bmKing[bmKing.length()-1].dH());
				_Map.setString("strProfile_"+nNumber,bmKing[bmKing.length()-1].name("profile"));	_Map.setString("strMaterial_"+nNumber,bmKing[bmKing.length()-1].name("material"));
				_Map.setString("strLabel_"+nNumber,bmKing[bmKing.length()-1].name("label"));	_Map.setString("strBmCode_"+nNumber,bmKing[bmKing.length()-1].name("beamcode"));
				_Map.setInt("nType_"+nNumber,_kKingStud);						_Map.setString("strLayer_"+nNumber,bmKing[bmKing.length()-1].name("layer"));
				_Map.setString("strhsbId_"+nNumber,bmKing[bmKing.length()-1].name("hsbId"));	_Map.setString("strName_"+nNumber,bmKing[bmKing.length()-1].name("name"));
				_Map.setString("strInformation_"+nNumber,bmKing[bmKing.length()-1].name("information"));	_Map.setString("strGrade_"+nNumber,bmKing[bmKing.length()-1].name("grade"));
				_Map.setInt("nColor_"+nNumber,bmKing[bmKing.length()-1].color());
				bmKing[bmKing.length()-1].dbErase();
				
				if(nBeamSill == 1)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}
				if(nBeamSill == 2)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}

			}
			
			if(nBeamQty==1 || nBeamQty==2 )
			{
				int nNumber = 0;
			
				if(_Map.hasInt("nNumber" ))
				{
					nNumber = _Map.getInt("nNumber");
				}
			
				nNumber ++;
				
				_Map.setInt("nNumber",nNumber);
				_Map.setEntity("bmKing_"+nNumber ,bmKing[1]);
				_Map.setPoint3d("ptbmCen_"+nNumber, bmKing[2].ptCen());
				_Map.setVector3d("vecvx_"+nNumber,bmKing[2].vecX());
				_Map.setVector3d("vecvy_"+nNumber,bmKing[2].vecY());
				_Map.setVector3d("vecvz_"+nNumber,bmKing[2].vecZ());
				_Map.setDouble("dXLength_"+nNumber,bmKing[2].dL());
				_Map.setDouble("dYWidth_"+nNumber,bmKing[2].dW());
				_Map.setDouble("dZHeight_"+nNumber,bmKing[2].dH());
				_Map.setString("strProfile_"+nNumber,bmKing[2].name("profile"));
				_Map.setString("strMaterial_"+nNumber,bmKing[2].name("material"));
				_Map.setString("strLabel_"+nNumber,bmKing[2].name("label"));
				_Map.setString("strBmCode_"+nNumber,bmKing[2].name("beamcode"));
				_Map.setInt("nType_"+nNumber,_kKingStud);
				_Map.setString("strLayer_"+nNumber,bmKing[2].name("layer"));
				_Map.setString("strhsbId_"+nNumber,bmKing[2].name("hsbId"));
				_Map.setString("strName_"+nNumber,bmKing[2].name("name"));
				_Map.setString("strInformation_"+nNumber,bmKing[2].name("information"));
				_Map.setString("strGrade_"+nNumber,bmKing[2].name("grade"));
				_Map.setInt("nColor_"+nNumber,bmKing[2].color());
				bmKing[2].dbErase();
				
				if(nBeamSill == 1)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}
				if(nBeamSill == 2)
				{
					reportNotice("\n"+T("Strech the sill beam to Header Length Line only can be applied for Supportings beams"));
				}
			}
		}
	}
}
	
if(nBeamType==1)
{
	if(nBeamDel ==0)
	{
		_Map.setEntity("bmSuportingsL",bmSuportings[0]);
		_Map.setPoint3d("ptbmCenL", bmSuportings[0].ptCen());
		_Map.setVector3d("vecvxL",bmSuportings[0].vecX());
		_Map.setVector3d("vecvyL",bmSuportings[0].vecY());
		_Map.setVector3d("vecvzL",bmSuportings[0].vecZ());
		_Map.setDouble("dXLengthL",bmSuportings[0].dL());
		_Map.setDouble("dYWidthL",bmSuportings[0].dW());
		_Map.setDouble("dZHeightL",bmSuportings[0].dH());
		_Map.setString("strProfileL",bmSuportings[0].name("profile"));
		_Map.setString("strMaterialL",bmSuportings[0].name("material"));
		_Map.setString("strLabelL",bmSuportings[0].name("label"));
		_Map.setString("strBmCodeL",bmSuportings[0].name("beamcode"));
		_Map.setInt("nTypeL",_kSFSupportingBeam);
		_Map.setString("strLayerL",bmSuportings[0].name("layer"));
		_Map.setString("strhsbIdL",bmSuportings[0].name("hsbId"));
		_Map.setString("strNameL",bmSuportings[0].name("name"));
		_Map.setString("strInformationL",bmSuportings[0].name("information"));
		_Map.setString("strGradeL",bmSuportings[0].name("grade"));
		_Map.setInt("nColorL",bmSuportings[0].color());
		bmSuportings[0].dbErase();
		
		if(nBeamSill == 1)
		{
			reportNotice("\n"+T("The strech of Sill only can be applied when both Supportings beams are deleted"));
		}
		if(nBeamSill == 2)
		{
			Beam bmSillF = bmSill[0];
			bmSillF.stretchDynamicTo(bmKing[0]);
		}
	}
	if(nBeamDel ==1)
	{
		_Map.setEntity("bmSuportingsR",bmSuportings[1]);
		_Map.setPoint3d("ptbmCenR", bmSuportings[1].ptCen());
		_Map.setVector3d("vecvxR",bmSuportings[1].vecX());
		_Map.setVector3d("vecvyR",bmSuportings[1].vecY());
		_Map.setVector3d("vecvzR",bmSuportings[1].vecZ());
		_Map.setDouble("dXLengthR",bmSuportings[1].dL());
		_Map.setDouble("dYWidthR",bmSuportings[1].dW());
		_Map.setDouble("dZHeightR",bmSuportings[1].dH());
		_Map.setString("strProfileR",bmSuportings[1].name("profile"));
		_Map.setString("strMaterialR",bmSuportings[1].name("material"));
		_Map.setString("strLabelR",bmSuportings[1].name("label"));
		_Map.setString("strBmCodeR",bmSuportings[1].name("beamcode"));
		_Map.setInt("nTypeR",_kSFSupportingBeam);
		_Map.setString("strLayerR",bmSuportings[1].name("layer"));
		_Map.setString("strhsbIdR",bmSuportings[1].name("hsbId"));
		_Map.setString("strNameR",bmSuportings[1].name("name"));
		_Map.setString("strInformationR",bmSuportings[1].name("information"));
		_Map.setString("strGradeR",bmSuportings[1].name("grade"));
		_Map.setInt("nColorR",bmSuportings[1].color());
		
		bmSuportings[1].dbErase();
		
		if(nBeamSill == 1)
		{
			reportNotice("\n"+T("The strech of Sill only can be applied when both Supportings beams are deleted"));
		}
		if(nBeamSill == 2)
		{
			Beam bmSillF = bmSill[0];
			bmSillF.stretchDynamicTo(bmKing[1]);
		}
	}
	if(nBeamDel ==2)
	{
		_Map.setEntity("bmSuportingsL",bmSuportings[0]);
		_Map.setPoint3d("ptbmCenL", bmSuportings[0].ptCen());
		_Map.setVector3d("vecvxL",bmSuportings[0].vecX());
		_Map.setVector3d("vecvyL",bmSuportings[0].vecY());
		_Map.setVector3d("vecvzL",bmSuportings[0].vecZ());
		_Map.setDouble("dXLengthL",bmSuportings[0].dL());
		_Map.setDouble("dYWidthL",bmSuportings[0].dW());
		_Map.setDouble("dZHeightL",bmSuportings[0].dH());
		_Map.setString("strProfileL",bmSuportings[0].name("profile"));
		_Map.setString("strMaterialL",bmSuportings[0].name("material"));
		_Map.setString("strLabelL",bmSuportings[0].name("label"));
		_Map.setString("strBmCodeL",bmSuportings[0].name("beamcode"));
		_Map.setInt("nTypeL",_kSFSupportingBeam);
		_Map.setString("strLayerL",bmSuportings[0].name("layer"));
		_Map.setString("strhsbIdL",bmSuportings[0].name("hsbId"));
		_Map.setString("strNameL",bmSuportings[0].name("name"));
		_Map.setString("strInformationL",bmSuportings[0].name("information"));
		_Map.setString("strGradeL",bmSuportings[0].name("grade"));
		_Map.setInt("nColorL",bmSuportings[0].color());
		bmSuportings[0].dbErase();
		
		_Map.setEntity("bmSuportingsR",bmSuportings[1]);
		_Map.setPoint3d("ptbmCenR", bmSuportings[1].ptCen());
		_Map.setVector3d("vecvxR",bmSuportings[1].vecX());
		_Map.setVector3d("vecvyR",bmSuportings[1].vecY());
		_Map.setVector3d("vecvzR",bmSuportings[1].vecZ());
		_Map.setDouble("dXLengthR",bmSuportings[1].dL());
		_Map.setDouble("dYWidthR",bmSuportings[1].dW());
		_Map.setDouble("dZHeightR",bmSuportings[1].dH());
		_Map.setString("strProfileR",bmSuportings[1].name("profile"));
		_Map.setString("strMaterialR",bmSuportings[1].name("material"));
		_Map.setString("strLabelR",bmSuportings[1].name("label"));
		_Map.setString("strBmCodeR",bmSuportings[1].name("beamcode"));
		_Map.setInt("nTypeR",_kSFSupportingBeam);
		_Map.setString("strLayerR",bmSuportings[1].name("layer"));
		_Map.setString("strhsbIdR",bmSuportings[1].name("hsbId"));
		_Map.setString("strNameR",bmSuportings[1].name("name"));
		_Map.setString("strInformationR",bmSuportings[1].name("information"));
		_Map.setString("strGradeR",bmSuportings[1].name("grade"));
		_Map.setInt("nColorR",bmSuportings[1].color());
		bmSuportings[1].dbErase();//erase the beam
		
		if(nBeamSill == 1)
		{
			Beam bmSillF = bmSill[0];
			bmSillF.stretchDynamicTo(bmKing[0]);
			bmSillF.stretchDynamicTo(bmKing[1]);
		}
	}
	if(nBeamDel ==3)
	{
		reportNotice("\n"+T("This option is only applied for Jacks over opening"));
	}
}

if(nBeamType==2)
{
		_Map.setEntity("bmJacksL",bmJacks[1]);
		_Map.setPoint3d("ptbmCenL", bmJacks[1].ptCen());
		_Map.setVector3d("vecvxL",bmJacks[1].vecX());
		_Map.setVector3d("vecvyL",bmJacks[1].vecY());
		_Map.setVector3d("vecvzL",bmJacks[1].vecZ());
		_Map.setDouble("dXLengthL",bmJacks[1].dL());
		_Map.setDouble("dYWidthL",bmJacks[1].dW());
		_Map.setDouble("dZHeightL",bmJacks[1].dH());
		_Map.setString("strProfileL",bmJacks[1].name("profile"));
		_Map.setString("strMaterialL",bmJacks[1].name("material"));
		_Map.setString("strLabelL",bmJacks[1].name("label"));
		_Map.setString("strBmCodeL",bmJacks[1].name("beamcode"));
		_Map.setInt("nTypeL",_kSFJackOverOpening);
		_Map.setString("strLayerL",bmJacks[1].name("layer"));
		_Map.setString("strhsbIdL",bmJacks[1].name("hsbId"));
		_Map.setString("strNameL",bmJacks[1].name("name"));
		_Map.setString("strInformationL",bmJacks[1].name("information"));
		_Map.setString("strGradeL",bmJacks[1].name("grade"));
		_Map.setInt("nColorL",bmJacks[1].color());
		bmJacks[1].dbErase();
		
		_Map.setEntity("bmJacksR",bmJacks[bmJacks.length()-2]);
		_Map.setPoint3d("ptbmCenR", bmJacks[bmJacks.length()-2].ptCen());
		_Map.setVector3d("vecvxR",bmJacks[bmJacks.length()-2].vecX());
		_Map.setVector3d("vecvyR",bmJacks[bmJacks.length()-2].vecY());
		_Map.setVector3d("vecvzR",bmJacks[bmJacks.length()-2].vecZ());
		_Map.setDouble("dXLengthR",bmJacks[bmJacks.length()-2].dL());
		_Map.setDouble("dYWidthR",bmJacks[bmJacks.length()-2].dW());
		_Map.setDouble("dZHeightR",bmJacks[bmJacks.length()-2].dH());
		_Map.setString("strProfileR",bmJacks[bmJacks.length()-2].name("profile"));
		_Map.setString("strMaterialR",bmJacks[bmJacks.length()-2].name("material"));
		_Map.setString("strLabelR",bmJacks[bmJacks.length()-2].name("label"));
		_Map.setString("strBmCodeR",bmJacks[bmJacks.length()-2].name("beamcode"));
		_Map.setInt("nTypeR",_kSFJackOverOpening);
		_Map.setString("strLayerR",bmJacks[bmJacks.length()-2].name("layer"));
		_Map.setString("strhsbIdR",bmJacks[bmJacks.length()-2].name("hsbId"));
		_Map.setString("strNameR",bmJacks[bmJacks.length()-2].name("name"));
		_Map.setString("strInformationR",bmJacks[bmJacks.length()-2].name("information"));
		_Map.setString("strGradeR",bmJacks[bmJacks.length()-2].name("grade"));
		_Map.setInt("nColorR",bmJacks[bmJacks.length()-2].color());
		bmJacks[bmJacks.length()-2].dbErase();
}

//Display something
double dSize = Unit(25, "mm");
//LineSeg ls(ptInterior, ptExterior);
Point3d ptDraw = bdOp.ptCen();
//_Pt0=ptDraw;
Display dspl (-1);
PLine pl1(vz);
PLine pl2(vz);
pl1.addVertex(ptDraw+vy*dSize);
pl1.addVertex(ptDraw-vy*dSize);
pl2.addVertex(ptDraw-vx*dSize);
pl2.addVertex(ptDraw+vx*dSize);
dspl.draw(pl1);
dspl.draw(pl2);

assignToElementGroup(el, TRUE,0,'E');
#End
#BeginThumbnail





#End
