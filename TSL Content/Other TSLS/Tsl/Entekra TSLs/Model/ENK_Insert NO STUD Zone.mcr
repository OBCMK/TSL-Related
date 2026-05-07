#Version 8
#BeginDescription
Creates left and right beams and a NO STUD location between these new beams

Modified by: Mick Kelly [mick.kelly@entekra.com]
Date: 06.08.2020 Version: 1.4
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/*

* REVISION HISTORY
* -------------------------
*date: 22.10.2018 - Mick Kelly (mick.kelly@entekra.com)
*version 1.0: Edge studs will now be assigned as critical studs || blocking wxh is now defaulted to 0 || hatch style is now defined as ANSI31 with scale set to 3" || Material is now defaulted to DF No.2
*
*date: 15.11.2018 - Mick Kelly (mick.kelly@entekra.com)
*version 1.1: SetSequenceNumber has been updated to 150 so this TSL will run after the automatic hsb_checkModularStuds
*
*date: 30.05.2019 - Mick Kelly (mick.kelly@entekra.com)
*version 1.2: Set Default Material to DF No. 2
*
*date: 05.08.2020 - Mick Kelly (mick.kelly@entekra.com)
*version 1.3: Show Hatch on plan view
*
*date: 06.08.2020 - Mick Kelly (mick.kelly@entekra.com)
*version 1.4: Addition of new DisplayRep into TSL
*
*/

_ThisInst.setSequenceNumber(130);

Unit(1,"inch");

double dIconSize=U(.75);
double dBaseLnOff=0.25*dIconSize;
double dWallOffset=U(4);

////////////////////////////////////////////////////
//Blocking choice list
String arName[0];
String arMat[0];
double arDy[0];
double arDz[0];

arName.append("Stud Size");arMat.append("DF No. 2");arDy.append(U(3.5));arDz.append(U(1.5));
arName.append("2x3");arMat.append("DF No. 2");arDy.append(U(2.5));arDz.append(U(1.5));
arName.append("2x4");arMat.append("DF No. 2");arDy.append(U(3.5));arDz.append(U(1.5));
arName.append("2x6");arMat.append("DF No. 2");arDy.append(U(5.5));arDz.append(U(1.5));
arName.append("2x8");arMat.append("DF No. 2");arDy.append(U(7.25));arDz.append(U(1.5));
arName.append("2x10");arMat.append("DF No. 2");arDy.append(U(9.25));arDz.append(U(1.5));
arName.append("2x12");arMat.append("DF No. 2");arDy.append(U(11.25));arDz.append(U(1.5));



///////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////
//Set some Properties
int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};


//Start Properties
//PropString strEmpty0(strProp,"- - - - - - - - - - - - - - - -",T("NO STUD RANGE PROPERTIES"));strProp++;
//strEmpty0.setReadOnly(true);

//Specify heights
PropString psDoEdgeStuds(strProp++, arYN, "Create Edge Stud", 0);
int bCreateEdgeStuds = psDoEdgeStuds == arYN[0];
PropString strEmpty0(strProp,"- - - - - - - - - - - - - - - -",T("NO STUD ZONE PROPERTIES"));strProp++;
strEmpty0.setReadOnly(true);

PropDouble dVentW(dProp,U(14.5), T("     No Stud Zone Width"));dProp++;
PropString strHatch(strProp,_HatchPatterns,T("     Hatch pattern"),_HatchPatterns.find("ANSI31"));strProp++;
PropDouble dHScale(dProp,U(3),T("     Hatch Scale"));dProp++;
PropInt dHAngle(nProp,U(0),T("     Hatch Angle"));nProp++;




if(_bOnInsert){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	//Select an element
	_Entity.append(getElement(T("\nSelect a wall to place no framing area")));
	_Pt0 = getPoint(T("\nSelect the Mid-Point for the no framing area"));
	//Return to drawing. _bOnInsert is set to FALSE
	_PtG.append(getPoint(T("\nSelect Point to inside edge of the wall")));
	
	showDialog();
}

//Check if there are elements selected. If not erase instance and return to drawing.
if(_Entity.length()==0){eraseInstance(); return;}
Entity entWall=_Entity[0];
ElementWall el=(ElementWall)entWall;
Wall w=(Wall)entWall;
if( !w.bIsValid() ){eraseInstance(); return;}

//autoprops
Map mpAutoProps=entWall.getAutoPropertyMap();


//Create Context menu
String strCreateBlocks=T("ReInsert Component");

addRecalcTrigger( _kContext,strCreateBlocks);



CoordSys csEl = w.coordSys();
double dElW=w.instanceWidth();
double dElH=w.baseHeight();

if(el.bIsValid()){
	csEl=el.coordSys();
	dElW=el.dBeamWidth();
}
else if(mpAutoProps.hasDouble("Width"))dElW=mpAutoProps.getDouble("Width");

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();


Plane plEl(csEl.ptOrg()-dElW/2*vz,vz);

Point3d pt0New=_Pt0.projectPoint(plEl,0);
_Pt0=pt0New.projectPoint(Plane(csEl.ptOrg(),vy),0);







String strNewBlkId="412";
Point3d ptBlockRef = _Pt0-dElW/2*csEl.vecZ();

Point3d ptSide1=_Pt0-(dElW/2+U(1))*csEl.vecZ(),ptSide2=_Pt0+(dElW/2+U(1))*csEl.vecZ();
Plane pn1(ptSide1,csEl.vecZ()),pn2(ptSide2,csEl.vecZ());

if(abs(csEl.vecZ().dotProduct(_PtG[0]-ptSide1)) < abs(csEl.vecZ().dotProduct(_PtG[0]-ptSide2))){
	_PtG[0]=_PtG[0].projectPoint(pn1,U(0));
}
else{
	_PtG[0]=_PtG[0].projectPoint(pn2,U(0));
	vz= -csEl.vecZ();
	ptBlockRef =_Pt0+dElW/2*csEl.vecZ();
	strNewBlkId="413";
}	
_PtG[0]=_PtG[0].projectPoint(Plane(_Pt0,vx),U(0));


Point3d ptS1,ptS2,ptE1,ptE2;
ptS1=_Pt0-vx*0.5*(dVentW+U(3));
ptS2=_Pt0-vx*((0.5*dVentW)+U(0.75));
ptE1=_Pt0+vx*0.5*(dVentW+U(3));
ptE2=_Pt0+vx*(0.5*(dVentW)+U(0.75));


if(_bOnDebug){
	ptS1.vis(7);
	ptS2.vis(2);
	ptE1.vis(3);
	ptE2.vis(4);
}





//Display
Display dp(-1);
dp.addViewDirection(_ZW);
PLine pl;pl.createRectangle(LineSeg((ptS1-dElW/2*vz+vx*U(1.5)),(ptE1+dElW/2*vz-vx*U(1.5))),vx,vz);
dp.draw(pl);
PlaneProfile ppH(pl);

Hatch h(strHatch,dHScale);
h.setAngle(dHAngle);
dp.draw(ppH,h);
dp.showInDispRep("No Stud Zone");


assignToLayer(w.layerName());


////////////////////////////////////////////////////////////////////////
//If not a valid element STOP HERE
if(!el.bIsValid())return;

assignToElementGroup(el,TRUE,0,'E');
//No stud range
el.setRangeNoDistributionStud(ptS2,ptE2);
//set Proper stud width
arDy[0]=el.dBeamWidth();

//Get the list of blocks
Point3d arPtLine[0];
String arBlkNames[0];
String arBlkMat[0];
String arHsbId[0];
double arBlkY[0];
double arBlkZ[0];




if(_bOnElementConstructed || _bOnInsert || _kExecuteKey==strCreateBlocks || _bOnDbCreated ){

	Body bd1(ptS2,(ptS2+el.vecY()*3*dElH),U(0.75));
	Body bd2(ptE2,(ptE2+el.vecY()*3*dElH),U(0.75));
	Body bdCen(_Pt0,_Pt0+el.vecY()*3*dElH,dVentW/2+U(0.75));	
	
	Beam arBm[]=el.beam();
	Beam arBmV[]=el.vecY().filterBeamsParallel(arBm);
	if(arBm.length()==0)return;

	//Count the amount of panhands
	int nPanHandCount=0;
	for(int i=0; i<arBm.length(); i++) {
		Entity ent=arBm[i].panhand();
		if(ent.bIsValid())nPanHandCount++;
	}
	if(arBm.length()-nPanHandCount<1)return;

	//Start stud cleanup
	for(int i=0;i<arBmV.length();i++){
		Body bdStud=arBmV[i].envelopeBody();
		Point3d arPtLR[]=bdStud.extremeVertices(el.vecX());
		
		if(bdStud.hasIntersection(bdCen)){
			arBmV[i].dbErase();
			reportMessage("\n"+scriptName() +" deleted a stud on wall " + el.number() );
			continue;
		}
		else if(bdStud.hasIntersection(bd1)){
			double dMove=abs(el.vecX().dotProduct(ptS1-arPtLR[1]));
			arBmV[i].transformBy(-el.vecX()*dMove);
			reportMessage("\n"+scriptName() +" moved a stud left by " + dMove + " on wall " + el.number() );
			continue;
		}
		else if(bdStud.hasIntersection(bd2)){
			double dMove=abs(el.vecX().dotProduct(ptE1-arPtLR[0]));
			arBmV[i].transformBy(el.vecX()*dMove);
			reportMessage("\n"+scriptName() +" moved a stud right by " + dMove + " on wall " + el.number() );
			continue;
		}
	}
			
	
	//Create new beams
	if(bCreateEdgeStuds)
	{ 
		Beam arBmNew[2];
		arBmNew[0].dbCreate(ptS2,el.vecY(),el.vecX(),el.vecZ(),U(16),U(1.5),dElW,1,0,0);
		arBmNew[0].setHsbId("114");
		arBmNew[0].setName("Critical Stud");
		arBmNew[0].setBeamCode("Critical");
		arBmNew[0].setType(_kPost);
		arBmNew[0].setMaterial("DF No. 2");
		arBmNew[0].setColor(6);
		arBmNew[0].assignToElementGroup(el,TRUE,0,'Z');
		
		arBmNew[1].dbCreate(ptE2,el.vecY(),el.vecX(),el.vecZ(),U(16),U(1.5),dElW,1,0,0);
		arBmNew[1].setHsbId("114");
		arBmNew[1].setName("Critical Stud");
		arBmNew[1].setBeamCode("Critical");
		arBmNew[1].setMaterial("DF No. 2");
		arBmNew[1].setType(_kPost);
		arBmNew[1].setColor(6);
		arBmNew[1].assignToElementGroup(el,TRUE,0,'Z');
		
		//remove None vertical beams
		for(int r=arBm.length()-1;r>-1;r--)	if(arBm[r].vecX().isParallelTo(el.vecY()))arBm.removeAt(r);
	
		for (int b=0; b<arBmNew.length(); b++) {
			for (int nSide=0; nSide<2; nSide++) { // loop for positive and negative side
				
				Beam bm = arBmNew[b];
				Point3d ptBm = bm.ptCen();
				Vector3d vecBm = bm.vecX();
				if (nSide==1) vecBm = -vecBm;
				Beam arBeamHit[] = bm.filterBeamsHalfLineIntersectSort(arBm, ptBm ,vecBm );
				// loop over the hit beams, and find the first top or bottom plate
				for (int h=0; h<arBeamHit.length(); h++) {
					Beam bmHit=arBeamHit[h];
					int nBeamType=arBeamHit[h].type();
					if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate || nBeamType== _kSFAngledTPLeft || nBeamType== _kSFAngledTPRight) {
						bm.stretchDynamicTo(bmHit);
						break; // out of inner for loop, only stretch to one
					}
				}
			}
		}
	}
			
	
}















#End
#BeginThumbnail





#End