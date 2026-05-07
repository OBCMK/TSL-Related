#Version 8
#BeginDescription
Simpson or USP flat straps on Element

Modified by : Mick Kelly [mick.kelly@entekra.com]
Date: 14.06.2019 Version 2.8



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 8
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2011 by
*  hsbSOFT 
*  UNITED STATES OF AMERICA
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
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

U(1,"inch");

//Blocking minimum length. If space is smaller nothing will be created
double dMinBlk=U(1.55);

_Pt0.vis();
String stYN[]={"Shop Install","Ship Loose"};
PropString psShopInstall(0, stYN, "Shop Install");
int bShopInstalled = psShopInstall == stYN[0];

String stManufacturers[] = { "Simpson", "USP"};
PropString psManufacturer(1, stManufacturers, "Manufacturer");

double arDLength[]={U(9),U(12),U(15),U(18),U(21),U(24),U(30),U(36)};

PropDouble pdMSTALength(0,arDLength,T("MSTA Length"),3);
pdMSTALength.setFormat(_kNone);

String sTab="     ";
PropString strEmpty(2," ","Coil Properties");
strEmpty.setReadOnly(1);
String stYN2[]={"Yes","No"};
PropString psUseCoil(3,stYN2,sTab+"Use Coil Stock",1);
PropDouble pdCoilLength(3,U(36),sTab+"Length if"+" CS16");

PropString psNotes(4, "", "Strap Type (CS16 used if blank)");



//String sTab1="Blocking";
PropDouble pdBlockingWidth(5,U(3.5),"Blocking Width");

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
String strHWType="MSTA";
if(psUseCoil==stYN2[0]){
	dStrapLength = pdCoilLength;
	strHWType="CS16-" + " " + dStrapLength + "'' Long";
}

if(psNotes > ""){
	strHWType=psNotes + " " + dStrapLength + "'' Long";
}

Vector3d vStrap = ptEndGrip - _Pt0;
vStrap.normalize();
ptEndGrip = _Pt0 + vStrap * dStrapLength / 2;

Vector3d vCross=vElZ.crossProduct(vStrap);

double dStrapWidth=U(1.25);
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
if(psUseCoil==stYN2[0])
{
	dp.color(1);
}
dp.showInDxa(true);
dp.draw(bdStrap);


//See if it needs blocking in a wall

if(_bOnElementConstructed || _bOnDbCreated )
{
	ElementWallSF elW=(ElementWallSF)el;
	Beam arBmEl[]=el.beam();
	
	if(elW.bIsValid() && arBmEl.length()>0 && vStrap.isParallelTo(el.vecX())){
		
		Body bdBlock(_Pt0 - vStrap*dStrapLength,_Pt0 + vStrap*dStrapLength,U(.5));
		Body bdStrap(_Pt0,el.vecX(),el.vecY(),el.vecZ(),dStrapLength,U(3),U(36),0,0,0);
		
		//remove every beam
		for(int b=0;b<arBmEl.length();b++){
			Beam bm=arBmEl[b];
			Vector3d vy=bm.vecX().crossProduct(el.vecZ());
			vy.normalize();
			Body bdBeam(bm.ptCen(),bm.vecX(),vy,el.vecZ(),bm.solidLength(),bm.dD(vy),U(36),0,0,0);
			bdBlock-=bdBeam;
		}
		//remove wall ends
		Point3d arPtEl[]=el.plOutlineWall().vertexPoints(TRUE);
		arPtEl=Line(el.ptOrg(),el.vecX()).orderPoints(arPtEl);
		Body bdElL(arPtEl[0],arPtEl[0]-U(100)*el.vecX(),U(1000)),bdElR(arPtEl[arPtEl.length()-1],arPtEl[arPtEl.length()-1]+U(100)*el.vecX(),U(1000));
		bdBlock-=bdElL;
		bdBlock-=bdElR;		
		
		
		Body arBdBlocks[]=bdBlock.decomposeIntoLumps();
		
		Point3d arPtCreate[0];
		double arDlBlk[0];
		
		for(int c=0;c<arBdBlocks.length();c++){
			Body bd1Blk=arBdBlocks[c];
			double pdMSTALength=bd1Blk.lengthInDirection(el.vecX());
			//bd1Blk.vis();
			if(bd1Blk.hasIntersection(bdStrap) && pdMSTALength>dMinBlk){
				arPtCreate.append(bd1Blk.ptCen());
				arDlBlk.append(pdMSTALength);
			}
		}
			
		//here we create blocking pieces
		Plane pnBlk(el.ptOrg()-el.vecZ()*el.dBeamWidth()/2,el.vecZ());
		for(int i=0;i<arPtCreate.length();i++){
			Point3d pt=arPtCreate[i].projectPoint(pnBlk,U(0));
			
			Beam bm;
			bm.dbCreate(pt,el.vecX(),el.vecY(),el.vecZ(),arDlBlk[i],pdBlockingWidth,el.dBeamWidth(),0,0,0);
			bm.setColor(171);
			bm.setHsbId("12");	
			bm.setType(_kCantileverBlock);
			bm.setBeamCode("BLOCKING;;;;;;;;No;");
			bm.setName("Blocking");	
			bm.setMaterial("DF No. 2");
			bm.setSubLabel2("Strapping Blocking");
			bm.setGrade("");
			bm.assignToElementGroup(el,true,0,'Z');		
			
		}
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
String stResponsibility = bShopInstalled ? "Shop Install" : "Ship Loose";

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
HardWrComp hwc(stArticleNumber, 1);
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

setCompareKey(stManufacturers + String(pdCoilLength) + psNotes + psShopInstall);
#End
#BeginThumbnail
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
MU^]TBX3S+B>ZLQP\4SF1E_VE<Y;/L21]*]&M)XKJUCN('#Q2J'5AT(->2S'Y
MJ]$\&_\`(FZ1[VJ']*`-RBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`I",TM%`";14-Q9VUW$8[B".5",%9%##'XU/10!REQ\/=$WM-IANM'G.#YF
MG3&,<>L9RA_[YJNFF^+M)7]S=V&M1`=)T-M,?^!+E#_WR*[.D*@]J`.$N_$C
M6Q*ZMI%_I_.-[1^9&?<,F1C\JSCJ=CJ*;[*[AG!'\#@X^HZUZ85!&",@UAZI
MX.\/ZP=U[I<#2=I4'EN/HRX-`'ET5S>/?W$5S;*D2Y:.12<$9(`.>^,'CCG'
M:O4O!ISX,TC_`*]4_E61:?#K2K>[:2:ZU"[MR=RVMS.&C7\<;F'LQ(KL(HTB
MC$<:*B*,!5&`!0`^BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`,4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
$`'__V44`
`











#End