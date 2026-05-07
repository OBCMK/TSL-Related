#Version 8
#BeginDescription
Simpson or USP flat straps on Element









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 19
#KeyWords 
#BeginContents
/*
* REVISION HISTORY
* -------------------------
*
*date: 06.09.2021 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.19 - Change to override the strap width
*
*date 2.18 06/09/2021 Make bodies a bit larger to ensure correct result Author: Robert Pol
*date 2.17 24/08/2021 Add Label Machined when there is a beamcut, make sure no solid operation is done if a beam does not intersect the blocking Author: Robert Pol
*date Version2.16 26-7-2021 Add check if new blocking is behind the strap. There was an issue with blockings beneath openings. , Author Ronald van Wijngaarden
*date Version2.15 12-7-2021 Change default values in blocking size properties , Author Ronald van Wijngaarden
*date 2.14 31/05/2021 make sure blocking is cutout Author: Robert Pol
*
*date: 22.04.2021 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.13 - Change to Hardware Export
*
*date: 22.04.2021 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.13 - Change to Hardware Export
*
*date: 09.12.2020 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.12 - fix to material
*
*date: 09.06.2020 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.11 - Changes to blocking size, implementation of custom right click 
*
*date: 08.06.2020 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.10 - Additon of dim to MSTA
*
*date: 14.05.2020 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.9 - Inclusion of Text displaying sizes
*
*date: 14.06.2019 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.8 - DF Material updated
*
*date: 19.05.2019 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.7 - Stopping Blocking from being nailed
*
*date: 11.05.2019 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.6 - Removed the X-Hardware Group Assignment and added a proprty to allow the user to set the width of the blocking. Width is defaulted to 3.5in
*
*date: 26.02.2019 - Anno Sportel [anno.sportel@hsbcad.com]
*Revision: 2.5 - Export display to dxa. 
*
*date: 11.12.2018 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.4 - Inclusion of the compare key to group straps together
*
*date: 29.11.2018 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.3 - Changes for the Shop Install / ship Loose entry
*
*date: 28.11.2018 - Ian O Neill [ian.oneill@entekra.com]
*Revision: 2.2 - Changes to text output
*
*date: 09.11.2018 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.1 - change of Blocking sublabel2 field to Strapping Blocking
*
*date: 26.10.2018 - Mick Kelly [mick.kelly@entekra.com]
*Revision: 2.0 - change of Blocking material colour, material, name. Change of colour of strap. 
*
V1.10_20September2018__Revised to generic insertion, inclusion of export data in multiple formats
* v1.8: 18.mar.2013: David Rueda (dr@hsb-cad.com) 
	- Renamed from GE_HDWR_MSTA_STRAPS to GE_HDWR_STRAP_TSA_ENHANCED
	- Description updated
* v1.7: 31.jul.2012: David Rueda (dr@hsb-cad.com) 
	- Description added
	- Thumbnail added
* v1.6: 31.jul.2012: David Rueda (dr@hsb-cad.com): 
	- Assigned to 'Z' zone (entity set) instead of 'T' (tooling zone - non plotable)
* v1.5: 15-feb-2012: David Rueda (dr@hsb-cad.com)
	- Created copy from TH_MSTA_STRAPS to keep custom and general versions	 
v1.4: 03.oct.2011: David Rueda (dr@hsb-cad.com): Props. renamed-rearrenged
v1.3 David Rueda: 2011-jun-27: Set insertion vector when element and truss are present; coded, validations added, ready to be used combined with GE_TRUSS_POINTLOAD tsl 
V1.2_RL_July 29 2010_Can now be attached to a truss entity
V1.1_RL_April 14 2010_Adapted for chain insertion
V1.0_RL_April 13 2010_Prompts for length at insert. Added CS16. Creates blocking when inserted horizontaly. Attaches to correct wall when walls are split.
Verison 0.9 Formatted output for new report
Version 0.8 Does not set beams panhand. looks for best beam...
Version 0.7 Changed format for Map Export
Version 0.6 Exports to Schedule
Version 0.5 Can move _Pt0
Version 0.4 Set the beam Panhandle if possible
Version 0.3 Added to the display and added right click commands
Version 0.2 Added offset values
Version 0.1 Use for Flate Straps
*/


///////////////////////////////////////////////////////////////////////////////////////////////////// Read Fixings XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathFixings= _kPathHsbCompany+"\\Abbund\\ENKHangers-Fixings.xml";

String sFindFixings=findFile(sPathFixings);
U(1,"inch");	
double pointTolerance =U(0.004);
double vectorTolerance = U(0.0004);
if (sFindFixings=="")
{
	reportNotice("\n ENKHangers-Fixings does not exist. Contact Mick");
	eraseInstance();
	return;
}

Map mpFixings;
mpFixings.readFromXmlFile(sPathFixings);

String sFixing[0];

if (mpFixings.hasMap("Fixings[]"))
{
	Map mpFixings=mpFixings.getMap("Fixings[]");
	for(int i=0; i<mpFixings.length(); i++)
	{
		Map mpFixing=mpFixings.getMap(i);
		if (mpFixing.getString("Fixings")!="Fixings List")
			sFixing.append(mpFixing.getString("Fixings"));
	}
}

if (sFixing.length()==0)
{
	reportNotice("\n ENKHangers-Fixings does not exist. Contact Mick");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Exit Fixings XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String strCreateBlocks=T("Extend Blocking Under Strap");

addRecalcTrigger( _kContext,strCreateBlocks);

//Blocking minimum length. If space is smaller nothing will be created

_Pt0.vis();
String stShop[]={"Factory Fit","Supply Loose"};
PropString psShopInstall(0, stShop, "Supply Method");
psShopInstall.setCategory("Installation");
int bShopInstalled = psShopInstall == stShop[0];

String stYN[]={"Yes","No"};

String stManufacturers[] = { "Simpson", "USP"};
PropString psManufacturer(1, stManufacturers, "Manufacturer");
psManufacturer.setCategory("Manufacturer");

double arDLength[]={U(9),U(12),U(15),U(18),U(21),U(24),U(30),U(36)};

PropDouble pdMSTALength(0,arDLength,T("MSTA Length"),3);
pdMSTALength.setCategory("USP");
pdMSTALength.setFormat(_kNone);

String sTab="     ";
PropString strEmpty(2," ","Coil Properties");
strEmpty.setCategory("Coil Stock");
strEmpty.setReadOnly(1);

PropString psUseCoil(3,stYN,sTab+"Use Coil Stock",1);
psUseCoil.setCategory("Coil Stock");
PropDouble pdCoilLength(3,U(36),sTab+"Length if"+" CS16");
pdCoilLength.setCategory("Coil Stock");

PropString psNotes(4, "", "Strap Type (CS16 used if blank)");
psNotes.setCategory("Coil Stock");

PropDouble pdStrapWidth(17,1.25,T("Override Strap Width"));
pdStrapWidth.setCategory("Strap Width");

PropString psNotes2(12, "", "Addition Note");
psNotes2.setCategory("Notes");

PropString psCreateBlocking(13, stYN, T("|Create Blocking|"));
psCreateBlocking.setCategory("Blocking");

double arDWidth[]={U(3.5),U(1.5),U(2.5),U(3.5),U(5.5),U(7.25)};
//String sTab1="Blocking";
PropDouble pdBlockingWidth(5,arDWidth,"Blocking Width",0);
pdBlockingWidth.setCategory("Blocking");

double arDDepth[]={U(3.5),U(1.5),U(2.5),U(3.5),U(5.5),U(7.25)};
PropDouble pdBlockingDepth(11,arDDepth,"Blocking Depth",0);
pdBlockingDepth.setCategory("Blocking");


PropString psFixingNotes(14, sFixing, "Fixings List");
psFixingNotes.setCategory("FIXINGS");
psFixingNotes.setDescription(T( "Specifies which Fixings are to be used. Leave BLANK if fixing is not listed and use the Other Fixing Type option instead."  ));

PropString psFixingOther(15, "", "Other Fixing Type");
psFixingOther.setCategory("FIXINGS");
psFixingOther.setDescription(T( "Specifies which Fixings are to be used. if not within Fixings list"  ));

PropString psFixingQTY(16, "", "Fixing QTY");
psFixingQTY.setCategory("FIXINGS");
psFixingQTY.setDescription(T( "Specifies the QTY of Fixings required."  ));



PropString psDisplayNotes(6, stYN, T("|Show Notes & Dimensions|"));
psDisplayNotes.setCategory("Display Notes & Dimensions");
PropString sDimStyle (7,_DimStyles,T("Select the DimStyle"));
sDimStyle.setCategory("Display Notes & Dimensions");
PropInt nColor (8,7,T("Set the Text Color"));
nColor.setCategory("Display Notes & Dimensions");

String stViewDirections[] = { "Outside", "Inside"};
PropString psViewDirection(9, stViewDirections, "View Direction");
psViewDirection.setCategory("Display Notes & Dimensions");
PropInt piTextHeight(10, -1, "Text Height");
piTextHeight.setCategory("Display Notes & Dimensions");

_ThisInst.setSequenceNumber(1);

if (_bOnInsert)
{
	
	showDialogOnce();
	Element el = getElement();
	_Element.append(el);
	Plane pnElFace(el.ptOrg(), el.vecZ());
	
	int bBeamMode, bOnePointMode, bTwoPointMode, bNeedInput = true;
	
	while(bNeedInput)
	{ 
		String stInsertionMode = getString("Insert Mode: [Center Beam/One Point/Two Points]");
		stInsertionMode = stInsertionMode.trimLeft();
		stInsertionMode = stInsertionMode.trimRight();
		
		if (stInsertionMode == "Center Beam" || stInsertionMode == "C" || stInsertionMode == "c")
		{
			bBeamMode = true;
			bNeedInput = false;
		}
		
		if (stInsertionMode == "One Point" || stInsertionMode == "O" || stInsertionMode == "o")
		{
			bOnePointMode = true;
			bNeedInput = false;
		}
		
		if(stInsertionMode == "Two Points" || stInsertionMode == "T" || stInsertionMode == "t" )
		{ 
			bTwoPointMode = true;
			bNeedInput = false;
		}
		
		if (bNeedInput) reportMessage("\nBad Input, option not selected");
	}

	
	Point3d ptStrapCenter;
	Vector3d vStrap;
	
	if(bBeamMode )
	{ 
		Beam bm = getBeam();
		ptStrapCenter = pnElFace.closestPointTo(bm.ptCen());
		vStrap = bm.vecX();
	}
	
	if(bOnePointMode)
	{ 
		ptStrapCenter = pnElFace.closestPointTo(getPoint("Select Point for center of strap : (Use 2-1/8 if postitioning from bottom of header.)"));
		PrPoint prp("Select point in strap direction", ptStrapCenter);
		Point3d ptStrapDir;
		if (prp.go()) ptStrapDir = pnElFace.closestPointTo(prp.value());
		vStrap = ptStrapDir - ptStrapCenter;
		vStrap.normalize();
	}
	
	if(bTwoPointMode)
	{ 
		psUseCoil.set("Yes");
		
		Point3d ptStrapStart = pnElFace.closestPointTo(getPoint("Select start point for strap"));
		Point3d ptStrapEnd;
		PrPoint prp ("Select end point for Strap", ptStrapStart);
		if(prp.go()) ptStrapEnd = pnElFace.closestPointTo(prp.value());
		
		Vector3d vPicked = ptStrapEnd - ptStrapStart;
		pdCoilLength.set(vPicked.length());
		ptStrapCenter = ptStrapStart + vPicked / 2;
		vStrap = vPicked;
		
		vStrap.normalize();	
	}
	
	_Pt0 = ptStrapCenter;
	_PtG.append(_Pt0 + vStrap);//__placed generically here, will need to be 
	return;
}

Element el = _Element0;
Vector3d vElZ = el.vecZ();
Plane pnElFace (el.ptOrg(), vElZ);

Point3d ptOriginalPt0=_Pt0;
Point3d& ptEndGrip = _PtG[0];

_Pt0 = pnElFace.closestPointTo(_Pt0);
ptEndGrip = pnElFace.closestPointTo(ptEndGrip);

//set proper length of strap
double dStrapLength = pdMSTALength;

String stStrapLength;
stStrapLength.formatUnit(dStrapLength, 4, 3);

String strHWType="MSTA";

if(psUseCoil==stYN[0]){
	dStrapLength = pdCoilLength;
	stStrapLength.formatUnit(dStrapLength, 4, 3);
	strHWType="CS16" + " - " + stStrapLength + " Long";
}

if(psUseCoil==stYN[1]){
	dStrapLength = pdMSTALength;
	stStrapLength.formatUnit(dStrapLength, 4, 3);
	strHWType="MSTA" + " - " + stStrapLength + " Long";
}

if(psNotes > "")
{
	strHWType=psNotes + " -  " + stStrapLength + "'' Long";
}

Vector3d vStrap = ptEndGrip - _Pt0;
vStrap.normalize();
ptEndGrip = _Pt0 + vStrap * dStrapLength / 2;

Vector3d vCross=vElZ.crossProduct(vStrap);

double dStrapWidth=pdStrapWidth;
double dStrapThick=U(.0625);
double dDrill=U(.125);

//draw it
Point3d ptStrap=_Pt0;
LineSeg lnS(ptStrap-vCross*dStrapWidth/2-vStrap*dStrapLength/2,ptStrap+vCross*dStrapWidth/2+vStrap*dStrapLength/2);

PLine plRec;plRec.createRectangle(lnS,vCross,vStrap);

Body bdStrap(plRec,vElZ*dStrapThick);

//Create holes
double dHalfL=(dStrapLength-U(6))/2;

Point3d ptH1=ptStrap+vCross*U(0.28125)+vStrap*U(0.75),ptH2=ptStrap-vCross*U(0.28125)-vStrap*U(0.75);
Body bdH1(ptH1-vElZ*2*dStrapThick,ptH1+vElZ*2*dStrapThick,dDrill);
Body bdL1(ptH2-vElZ*2*dStrapThick,ptH2+vElZ*2*dStrapThick,dDrill);

bdStrap-=bdH1;
bdStrap-=bdL1;

Body bdH2=bdH1,bdL2=bdL1;

double dGo=U(0);
while(dGo<dHalfL){
	bdH1.transformBy(vStrap*U(3));
	bdH2.transformBy(-vStrap*U(3));
	bdL1.transformBy(vStrap*U(3));
	bdL2.transformBy(-vStrap*U(3));
		
	bdStrap-=bdH1;
	bdStrap-=bdL1;
	bdStrap-=bdH2;
	bdStrap-=bdL2;
		
	dGo+=U(3);
}

Display dp(252);
if(psUseCoil==stYN[0])
{
	dp.color(1);
}
dp.showInDxa(true);
dp.draw(bdStrap);


//Display disp(nColor);
//disp.dimStyle(sDimStyle);
//disp.draw(strHWType,_Pt0,_XW,_YW,1.1,-5.5,_kDeviceX);	

//See if it needs blocking in a wall

if(_bOnElementConstructed || _kExecuteKey==strCreateBlocks || _kExecuteKey==strCreateBlocks || _bOnInsert || _bOnDbCreated || _bOnDebug )
{
	if (_Map.hasMap("Entity[]"))
	{
		Map createdEntities = _Map.getMap("Entity[]");
		for (int e = 0; e < createdEntities.length(); e++)
		{
			Entity ent = createdEntities.getEntity(e);
			ent.dbErase();
		}
		_Map.removeAt("Entity[]", true);
	}
	
	Map mapWithCreatedEntities;
	
	ElementWallSF elW=(ElementWallSF)el;
	Beam arBmEl[]=el.beam();
	Beam studs[0];
	if(elW.bIsValid() && arBmEl.length()>0 && vStrap.isParallelTo(el.vecX()))
	{	
		Body bdBlock(_Pt0, el.vecX(), el.vecY(), el.vecZ(), dStrapLength, pdBlockingWidth, pdBlockingDepth, 0, 0 ,- 1);
		Body bdStrap(_Pt0,el.vecX(),el.vecY(),el.vecZ(),dStrapLength,U(3),U(36),0,0,0);
		Body bdStrapTemp(_Pt0,el.vecX(),el.vecY(),el.vecZ(),dStrapLength,dStrapWidth,U(36),0,0,0);
//		bdStrapTemp.vis(3);
		//remove every beam
		for(int b=0;b<arBmEl.length();b++){
			Beam bm=arBmEl[b];
			if (bdBlock.hasIntersection(bm.envelopeBody()))
			{
				bdBlock -= Body(bm.ptCen(), bm.vecX(), bm.vecY(), bm.vecZ(), bm.solidLength() + pointTolerance, bm.solidWidth() + pointTolerance, bm.solidHeight() + pointTolerance, 0, 0, 0);
			}
			
			if (abs(bm.vecX().dotProduct(el.vecY())) < 1 - vectorTolerance) continue;
			studs.append(bm);
		}
		//remove wall ends
		Point3d arPtEl[]=el.plOutlineWall().vertexPoints(TRUE);
		arPtEl=Line(el.ptOrg(),el.vecX()).orderPoints(arPtEl);
		Body bdElL(arPtEl[0],arPtEl[0]-U(100)*el.vecX(),U(1000)),bdElR(arPtEl[arPtEl.length()-1],arPtEl[arPtEl.length()-1]+U(100)*el.vecX(),U(1000));
		bdBlock-=bdElL;
		bdBlock-=bdElR;
		
		bdBlock.vis(1);
		Body arBdBlocks[]=bdBlock.decomposeIntoLumps();
		
		//here we create blocking pieces
		for(int i=0;i<arBdBlocks.length();i++){
			
			Body bodyBlocking = arBdBlocks[i];
			if (bodyBlocking.isNull()) continue;
			if (bodyBlocking.lengthInDirection(el.vecX()) < pointTolerance) continue;
			
			//Check if blocking is behind strap. Was an issue beneath openings
			Body bodyTemp = bodyBlocking;
			bodyTemp.transformBy(el.vecZ() * U(1));
//			bodyTemp.vis(2);
			if (!bodyTemp.hasIntersection(bdStrapTemp)) continue;
			
			if (psCreateBlocking == stYN[0]) {
				Beam bm;
				bm.dbCreate(bodyBlocking, el.vecX(), el.vecZ(), el.vecY());
				bm.setColor(21);
				bm.setHsbId("12");
				bm.setType(_kBlocking);
				bm.setBeamCode("TB;;;;;;;;No;");
				bm.setName("Blocking");
				bm.setMaterial("DF No. 2");
				bm.setSubLabel2("Strapping Blocking");
				bm.setGrade("");
				bm.assignToElementGroup(el, true, 0, 'Z');
				Beam intersectingBeamsPositive[] = Beam().filterBeamsHalfLineIntersectSort(studs, bm.ptCen(), bm.vecX());
				if (intersectingBeamsPositive.length() > 0)
				{
					bm.stretchStaticTo(intersectingBeamsPositive[0], _kStretchOnToolChange);				
				}
				
				Beam intersectingBeamsNegative[] = Beam().filterBeamsHalfLineIntersectSort(studs, bm.ptCen(), -bm.vecX());
				if (intersectingBeamsNegative.length() > 0)
				{
					bm.stretchStaticTo(intersectingBeamsNegative[0], _kStretchOnToolChange);				
				}
				mapWithCreatedEntities.appendEntity("Entity", bm);
//				bm.realBody().vis();
				for (int index=0;index<studs.length();index++) 
				{ 
					Beam stud = studs[index]; 
					Body studBody = stud.envelopeBody();
//					studBody.vis();
					if(studBody.intersectWith(bm.envelopeBody()))
					{
						BeamCut beamCut(stud.ptCen(), stud.vecX(), stud.vecY(), stud.vecZ(), stud.solidLength() + pointTolerance, stud.solidWidth() + pointTolerance, stud.solidHeight() + pointTolerance);
						bm.addToolStatic(beamCut);
					}
				}
				
				if (bm.getToolsStaticOfTypeBeamCut().length() > 0)
				{
					bm.setLabel(T("|Machined|"));
				}
			}
		}
	}
	
	if (mapWithCreatedEntities.length() > 0)
	{
		_Map.setMap("Entity[]", mapWithCreatedEntities);
	}
}


///Export

/*
String strPart1="X - Hardware",strPart2="X-Flat Straps";

Group gr(strPart1,strPart2,"");
gr.dbCreate();
gr.setBIsDeliverableContainer(TRUE);
gr.addEntity(_ThisInst,TRUE);	
*/
for(int e=0;e<_Element.length();e++){
	ElementWall elW=(ElementWall)_Element[e];
	
	if(elW.bIsValid())assignToElementGroup(elW,FALSE,0,'Z');
}

if(el.bIsValid())assignToElementGroup(el,FALSE,0,'Z');



//__Data fields to save to our variety of formats
String stManufacturer = psManufacturer;
String stType = "Flat Strap";
String stName = strHWType;
String stArticleNumber = scriptName();
String stResponsibility = bShopInstalled ? "Factory Fit" : "Supply Loose";
String st5 = (String)psFixingNotes ;
String st6 = (String)psFixingQTY ;
String st7 = (String)psFixingNotes + psFixingOther;

//__stored in Map for ElementBom in Layout
if(bShopInstalled)
{ 
	Map mpTslBomBucket, mpTslBom;
	mpTslBom.setString("Type", stType);
	mpTslBom.setString("Name", stName);
	mpTslBom.setString("Manufacturer", stManufacturer);
	mpTslBom.setString("Responsibility", stResponsibility);
	mpTslBomBucket.setMap("TSLBOM", mpTslBom);
	_Map.setMap("TSLBOM[]", mpTslBomBucket);
}
	

//__PropSet which exposes Install
String stPropSetName = "HardwareData";
Map mpPropSet;
mpPropSet.setString("Manufacturer", stManufacturer);
mpPropSet.setString("Name", stName);
mpPropSet.setString("Type", stType);
mpPropSet.setString("Responsibility", stResponsibility);
mpPropSet.setString("Notes", psNotes);
String stExistingPropSetNames[] = _ThisInst.availablePropSetNames();
if(stExistingPropSetNames.find(stPropSetName) < 0)
{ 
	_ThisInst.createPropSetDefinition(stPropSetName, mpPropSet, true);
}
_ThisInst.attachPropSet(stPropSetName);
_ThisInst.setAttachedPropSetFromMap(stPropSetName, mpPropSet);

//__also save to HardwareComp for Excel exporter if needed
/*HardWrComp hwc(stArticleNumber, 1);
hwc.setManufacturer(stManufacturer);
hwc.setName(stName);
hwc.setModel(stType);
hwc.setCategory(stResponsibility);
hwc.setGroup(el.number());
hwc.setNotes(psNotes);

HardWrComp hwcStored[] = _ThisInst.hardWrComps();
HardWrComp hwcNew[0];
hwcNew.append(hwc);

for(int i=0;i<hwcStored.length();i++)
{
	hwc = hwcStored[i];
	if (hwc.articleNumber() == stArticleNumber) continue;
	hwcNew.append(hwc);
}
_ThisInst.setHardWrComps(hwcNew);
*/

//__also save to HardwareComp for Excel exporter if needed
HardWrComp hwc(stArticleNumber, 1);
hwc.setManufacturer(stManufacturer);
hwc.setName(st7);
hwc.setModel(stName);
hwc.setCategory(stType);
hwc.setGroup(stResponsibility);
hwc.setNotes(psNotes2);
hwc.setQuantity(1);
hwc.setDescription(psFixingQTY);

//hwc.setMaterial(pdLength); //use for the straps


HardWrComp hwcStored[] = _ThisInst.hardWrComps();
HardWrComp hwcNew[0];
hwcNew.append(hwc);

for(int i=0;i<hwcStored.length();i++)
{
	hwc = hwcStored[i];
	if (hwc.articleNumber() == stArticleNumber) continue;
	hwcNew.append(hwc);
}
_ThisInst.setHardWrComps(hwcNew);




setCompareKey(stManufacturers + String(pdCoilLength) + psNotes + psShopInstall+st6+st7);


if (psDisplayNotes == stYN[0] & psShopInstall == stShop[0] || strHWType == "")
{
	
		//_PtG.setLength(1);
	
	
	Vector3d vRight = el.vecX();
	Vector3d vUp = el.vecY();
	Vector3d vOut = el.vecZ();
	Plane pnElFace1 (el.ptOrg() + vOut, vOut);
	
	if (psViewDirection == stViewDirections[1])
	{
		vRight *= -1;
		vOut *= -1;
		pnElFace1.transformBy(vOut * (el.dBeamWidth() + U(2, "inch")));
	}
	
	double dWidthText = dp.textLengthForStyle(strHWType, sDimStyle);
	double dHeightText = dp.textHeightForStyle(strHWType, sDimStyle);
	
	if (piTextHeight > 0)
	{
		dWidthText = strHWType.length() * piTextHeight * .8;
		dHeightText = piTextHeight * 1.1;
		dp.textHeight(piTextHeight);
	}
	
	if (_PtG.length() < 2)
	{
		Point3d ptText = _PtG[0] + vRight * dHeightText * 2 - vUp * 2 * dHeightText;
		_PtG.append(ptText);
	}
	//Point3d& ptText = _PtG[1];
	
	_PtG[1] = pnElFace.closestPointTo(_PtG[1]);
	
	Vector3d vTextLocate = _PtG[1] - _PtG[0];
	//Vector3d vTextLocate = ptText - _PtG[0];
	double dTextDist = vTextLocate.dotProduct(vRight);
	int iDirFlag = dTextDist < 0 ? - 1 : 1;
	
	
	Display disp(nColor);
	//disp.draw(strHWType, _PtG[1], _XW, _YW, 1 ,- 2, _kDeviceX);
	disp.draw(strHWType, _PtG[1], vRight, vUp, iDirFlag, 0);
	disp.draw(psNotes2, _PtG[1], vRight, vUp, iDirFlag, -2.1);
	PLine plLeader(_PtG[1], _PtG[0]);
	disp.draw(plLeader);
}

if (psDisplayNotes == stYN[0] & psShopInstall == stShop[1] || strHWType == "")

{
	
	//_PtG.setLength(1);
	
	
	Vector3d vRight = el.vecX();
	Vector3d vUp = el.vecY();
	Vector3d vOut = el.vecZ();
	Plane pnElFace1 (el.ptOrg() + vOut, vOut);
	
	if (psViewDirection == stViewDirections[1])
	{
		vRight *= -1;
		vOut *= -1;
		pnElFace1.transformBy(vOut * (el.dBeamWidth() + U(2, "inch")));
	}
	
	double dWidthText = dp.textLengthForStyle(strHWType, sDimStyle);
	double dHeightText = dp.textHeightForStyle(strHWType, sDimStyle);
	
	if (piTextHeight > 0)
	{
		dWidthText = strHWType.length() * piTextHeight * .8;
		dHeightText = piTextHeight * 1.1;
		dp.textHeight(piTextHeight);
	}
	
	if (_PtG.length() < 2)
	{
		Point3d ptText = _PtG[0] + vRight * dHeightText * 2 - vUp * 2 * dHeightText;
		_PtG.append(ptText);
	}
	//Point3d& ptText = _PtG[1];
	
	//_PtG[1] = pnElFace.closestPointTo(_PtG[1]);
	
	Vector3d vTextLocate = _PtG[1] - _PtG[0];
	//Vector3d vTextLocate = ptText - _PtG[0];
	double dTextDist = vTextLocate.dotProduct(vRight);
	int iDirFlag = dTextDist < 0 ? - 1 : 1;
	
	
	Display disp(nColor);
	disp.draw(strHWType, _PtG[1], _XW, _YW, 1, 0, _kDeviceX);
	disp.draw(psNotes2, _PtG[1], _XW, _YW, 1 ,-2.1, _kDeviceX);
	//disp.draw(strHWType, _PtG[1], vRight, vUp, iDirFlag, 0);
	PLine plLeader(_PtG[1], _PtG[0]);
	disp.draw(plLeader);
}





#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``0"`P,#`@0#`P,$!`0$!0D&!04%
M!0L("`8)#0L-#0T+#`P.$!01#@\3#PP,$A@2$Q46%Q<7#A$9&QD6&A06%Q;_
MVP!#`00$!`4%!0H&!@H6#PP/%A86%A86%A86%A86%A86%A86%A86%A86%A86
M%A86%A86%A86%A86%A86%A86%A86%A;_P``1"`'C`;P#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#[^HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`*NN:I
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
F1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%)110!_]D`










#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Make bodies a bit larger to ensure correct result" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="18" />
      <str nm="DATE" vl="9/6/2021 1:45:33 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add Label Machined when there is a beamcut, make sure no solid operation is done if a beam does not intersect the blocking" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="17" />
      <str nm="DATE" vl="8/24/2021 2:59:31 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add check if new blocking is behind the strap. There was an issue with blockings beneath openings." />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="16" />
      <str nm="DATE" vl="7/26/2021 10:58:51 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Change default values in blocking size properties" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="15" />
      <str nm="DATE" vl="7/12/2021 3:58:28 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="make sure blocking is cutout" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="14" />
      <str nm="DATE" vl="5/31/2021 4:36:55 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End