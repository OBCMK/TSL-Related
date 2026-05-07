#Version 8
#BeginDescription
Last modified by: Leif Isacsson, Myresjohus
12.01.2010  -  version 1.07



























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Create an area to place the information of the Wall Edge Details.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.06" date="28.05.2009"></version>

/// <history>
/// AJ - 1.00 - 22.01.2009 - Pilot version
/// AJ - 1.01 - 22.01.2009 - Add toolpalette code
/// AS - 1.02 - 23.01.2009 - Add toolpalette code
/// AJ - 1.03 - 09.02.2009 - Add Diferent View from Top and details of the Opening Edges
/// AJ - 1.04 - 18.02.2009 - Only Add detail information of left and right edges
/// AS - 1.05 - 25.02.2009 - 	Detail information by default taken from elemText
///							Offset and number of charcters in circle added
///							OPM text of DetailText changed
///							Positions of text changed
/// AS - 1.06 - 28.05.2009 - Offset detail in z direction. This avoids problems with multiwalls
/// Isac - 1.07 - 12.01.2010 - Left and Right added for description
/// </history>


Unit (1,"mm");//script uses mm

//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("Dimension style"));
PropString sDescriptionL(1, "", T("Overwrite Detail Information Start (Left)"));
PropString sDescriptionR(2, "", T("Overwrite Detail Information End (Right)"));

PropDouble dOffset(0, U(100), T("Offset"));
PropInt nDiameter(0, 2, T("|Number of characters in circle|"));

//String arSOptions[] = {T("Only Element"), T("Element and Openings")};
//PropString sDetailType(34, arSOptions, T("Add Detail Information "));
//int nDetailType = arSOptions.find(sDetailType,0);
int nDetailType=0;

//Size of the Text
double dEps=U(0.01);
double dTxtHeight=5.0;
int nColor=-1;

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert )
{
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go())
	{
		_Element = ssE.elementSet();
	}
	
	//Set the Execution Mode to 0 so the TSL in on Insert Mode
	_Map.setInt("nExecutionMode", 0);
	
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();
	
	return;
}

//Execuiton Mode that by defaul is set to 1 so the display option is done, otherwise the insert mode is set and it's going
//to Insert the TSL on each edge of the elements that were selected
int nExecutionMode=1;
if (_Map.hasInt("nExecutionMode"))
{
	nExecutionMode=_Map.getInt("nExecutionMode");
	_Map.setInt("nExecutionMode", 1);
}

if (nExecutionMode==0) //Insert Mode
{
	Element elAll[0];
	if (_Element.length()<1)
	{
		eraseInstance();
		return;
	}
	elAll.append(_Element);
	
	//insertion This TSL in Display Mode TSL
	String strScriptName = scriptName(); // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Entity lstEntities[0];
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropString.append(sDimStyle);
	lstPropString.append(sDescriptionL);
	lstPropString.append(sDescriptionR);
	
	for (int k=0; k<elAll.length(); k++)
	{
		Element el=elAll[k];
		
		lstEntities.setLength(0);
		lstEntities.append(el);
		
		CoordSys cs=el.coordSys();
		Vector3d vx=cs.vecX();
		Vector3d vy=cs.vecY(); 
		Vector3d vz=cs.vecZ();
		Point3d ptOrgEl=cs.ptOrg();	
		
		PlaneProfile ppEl (cs);
		if (nDetailType==0) //Only Element
			ppEl=el.profBrutto(0);
		else if (nDetailType==1) //Element and Opening
			ppEl=el.profNetto(1);
		
		PLine plAllRings[]=ppEl.allRings();
		int nIsOpening[]=ppEl.ringIsOpening();
		

		for (int n=0; n<plAllRings.length(); n++)
		{
			int nPos=0;
			int nNeg=0;
					
			//PLine plShEnvelope=el.plEnvelope(ptOrgEl - vz * 0.50 * el.zone(0).dH());
			PLine plShEnvelope=plAllRings[n];
			plShEnvelope.convertToLineApprox(U(2));
			
			Point3d ptVertex[]=plShEnvelope.vertexPoints(FALSE);
			for (int i=0; i<ptVertex.length()-2; i++)
			{
				Vector3d vSeg1=ptVertex[i]-ptVertex[i+1];
				Vector3d vSeg2=ptVertex[i+1]-ptVertex[i+2];
				Vector3d vResult=vSeg1.crossProduct(vSeg2);
				if (vResult.dotProduct(vz)>0)
					nPos++;
				else
					nNeg++;
			}
			//if (nNeg<nPos)
			//	vySeg=-vySeg;
			
			for (int i=0; i<ptVertex.length()-1; i++)
			{
				LineSeg lsSeg (ptVertex[i],ptVertex[i+1]);
				Vector3d vxSeg=ptVertex[i]-ptVertex[i+1];
				vxSeg.normalize();
				Vector3d vySeg=vxSeg.crossProduct(vz);
				if (abs(vx.dotProduct(vySeg))<0.98)
					continue;
				//if (nIsOpening[n]==TRUE)
				
				
				Point3d ptMiddle=lsSeg.ptMid();
				
				Map mpToClone;
				mpToClone.setPoint3d("ptLocation", ptMiddle+vxSeg*(vxSeg.dotProduct(lsSeg.ptMid()-lsSeg.ptEnd())*0.2*(-1)^i) - vz * .5 * el.zone(0).dH());
				mpToClone.setVector3d("vDirection", -vySeg);

				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mpToClone);
						
			}
		}
	}
	eraseInstance();
	return;
}
else if (nExecutionMode==1) //Display Mode
{

//	Display dpContent(nColor);
//	dpContent.dimStyle(sDimStyle);
//	dpContent.textHeight(dTxtHeight);
//	dpContent.addHideDirection(_ZW);
//	dpContent.addHideDirection(-_ZW);
	Display dpContent2(nColor);
	dpContent2.dimStyle(sDimStyle);
	dpContent2.addViewDirection(_ZW);
	dpContent2.addViewDirection(-_ZW);
	//dpContent.textHeight(dTxtHeight);
	
	if (_Element.length()<1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];
	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY(); 
	Vector3d vz=cs.vecZ();
	
	assignToElementGroup(el, TRUE, 0, 'I');
	
	Point3d ptLocation;
	Vector3d vDirection;
	if (_Map.hasPoint3d("ptLocation"))
		ptLocation =_Map.getPoint3d("ptLocation");

	if (_Map.hasVector3d("vDirection"))
		vDirection =_Map.getVector3d("vDirection");

	//Get the information from the element that needs to be shown
	String sElCode=el.code();
	String sToDisplay = sDescriptionL;
	
	String sDiameter = "0";
	for( int i=0;i<nDiameter;i++ )
		sDiameter += "0";
	double dLen=dpContent2.textLengthForStyle(sDiameter, sDimStyle);

	//Find text to display
	ElemText arElText[] = el.elemTexts();
	String sTextLeft;
	String sTextRight;
	double dOffsetZ = 0;
	for( int i=0;i<arElText.length();i++ ){
		ElemText elText = arElText[i];
		
		String sText = elText.text();
		String sCode = elText.code();
		String sSubCode = elText.subCode();
		
		if( sCode == "DETAIL" ){
			if( sSubCode == "2" ){//Left
				sTextLeft = sText;
				dOffsetZ = U(100);
			}
			else if( sSubCode == "6" ){//Right
				sTextRight = sText;
				dOffsetZ = -U(100);
			}
		}
	}
		
	int nOffset=0;
	if (vx.dotProduct(vDirection)>0)
	{
		nOffset=-1;		
		
		ptLocation += vx*dOffset;
		ptLocation += vz*dOffsetZ;
		
		sToDisplay = sTextRight;
		if( sDescriptionR != "" )
			sToDisplay=sDescriptionR;
	}
	else
	{
		nOffset=1;
		
		ptLocation -= vx*dOffset;
		
		sToDisplay = sTextLeft;
		if( sDescriptionL != "" )
			sToDisplay=sDescriptionL;
	}
	
	if( sToDisplay == "" )
		sToDisplay = "?";

	
		
//	PLine plCircle(vz);
//	plCircle.createCircle(ptLocation + vDirection * 2 * dLen, vz, dLen);
//	dpContent.draw(plCircle);
	
//	LineSeg ls (ptLocation + vDirection * dLen, ptLocation - vDirection * .5*dLen);
//	dpContent.draw(ls);
	
//	dpContent.draw(sToDisplay, ptLocation + vDirection * 2 * dLen, vx, vy, 0, 0, _kDevice);
	

//	if (abs(vy.dotProduct(vDirection))>dEps)//TOP or BOTTOM
//	{
//		if (vy.dotProduct(vDirection)>0)//TOP
//		{
//			ptLocation=ptLocation-vz*dOffset;
//		}
//		else //BOTTOM
//		{
//			ptLocation=ptLocation+vz*dOffset;
//		}
//	}
		
	PLine plCircle2(vz);
	plCircle2.createCircle(ptLocation, vy, .5*dLen);
	dpContent2.draw(plCircle2);
	
	//LineSeg ls2 (ptLocation + vDirection * dLen, ptLocation - vDirection * .5*dLen);
	//dpContent2.draw(ls2);
	double dTextL=dpContent2.textLengthForStyle(sDimStyle, sToDisplay);	//dTextL=dTextL*0.5;
	double dTextH=dpContent2.textHeightForStyle(sDimStyle, sToDisplay);	//dTextH=dTextH*0.5;

	
	dpContent2.draw(sToDisplay, ptLocation + vDirection * (dTextL), vx, vz, 0, 0 , _kDevice);


	//dpContent2.draw(sToDisplay, ptLocation +  vz*U(60) + vDirection * U(40), vx, -vz, 0, 1, _kDevice); //vDirection *  dLen
	_Pt0=ptLocation;
	
}







#End
#BeginThumbnail







#End
