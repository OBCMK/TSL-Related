#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
23.01.2009  -  version 1.02























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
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

/// <version  value="1.02" date="23.01.2009"></version>

/// <history>
/// AJ - 1.00 - 22.01.2009 - Pilot version
/// AJ - 1.01 - 22.01.2009 - Add toolpalette code
/// AS - 1.02 - 23.01.2009 - Adjust layout
/// </history>


Unit (1,"mm");//script uses mm

//Select dimstyle
PropString sDimStyle(0, _DimStyles, T("Dimension style"));
PropString sDescription(1, "", T("Detail Information"));

//Size of the Text
double dTxtHeight=4.5;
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
	lstPropString.append(sDescription);
	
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
		PLine plShEnvelope=el.plEnvelope(ptOrgEl - vz * 0.58 * el.zone(0).dH());
		Point3d ptVertex[]=plShEnvelope.vertexPoints(FALSE);
		
		for (int i=0; i<ptVertex.length()-1; i++)
		{
			LineSeg lsSeg (ptVertex[i],ptVertex[i+1]);
			Vector3d vxSeg=ptVertex[i]-ptVertex[i+1];
			vxSeg.normalize();
			Vector3d vySeg=vxSeg.crossProduct(vz);
			
			Point3d ptMiddle=lsSeg.ptMid();
			
			Map mpToClone;
			mpToClone.setPoint3d("ptLocation", ptMiddle);
			mpToClone.setVector3d("vDirection", vySeg);
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mpToClone);
					
		}
	}
}
else if (nExecutionMode==1) //Display Mode
{

	Display dpContent(nColor);
	dpContent.dimStyle(sDimStyle);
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
	String sToDisplay = sDescription;

	double dLen=dpContent.textLengthForStyle("000", sDimStyle);
	
	PLine plCircle(vz);
	plCircle.createCircle(ptLocation + vDirection * 2 * dLen, vz, dLen);
	dpContent.draw(plCircle);
	
	LineSeg ls (ptLocation + vDirection * dLen, ptLocation - vDirection * .5*dLen);
	dpContent.draw(ls);
	
	dpContent.draw(sToDisplay, ptLocation + vDirection * 2 * dLen, vx, vy, 0, 0);
}



#End
#BeginThumbnail



#End
