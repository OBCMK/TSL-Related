#Version 8
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 2
#KeyWords 
#BeginContents
//TSL DESCRIPTION
//Unit(1,"inch");

//////////////////////////////////////////////////////////////////////////////////////////////////// SET SOME PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////

int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};

PropString strEmpty0(strProp,"- - - - - - - - - - - - - - - -",T("PLACEMENT PROPERTIES"));strProp++;
strEmpty0.setReadOnly(true);

PropDouble dStartOffset(dProp,U(600, 24),T("  Start Offset"));dProp++;

PropDouble dEndOffset(dProp,U(0, 0),T("  End Offset"));dProp++;

PropDouble dSpacing(dProp,U(600, 24),T("  Spacing"));dProp++;

PropDouble dBlockingLength(dProp,U(200, 8),T("  Blocking Length"));dProp++;

PropString strEmpty1(strProp,"- - - - - - - - - - - - - - - -",T("MATERIAL PROPERTIES"));strProp++;
strEmpty1.setReadOnly(true);

PropString strMat(strProp,"SPF",T("  Material"));strProp++;

PropString strGrade(strProp,"#2",T("  Grade"));strProp++;

//OTHER SETTINGS
int nColor=2;

double dBlkSizeInElVecY=dBlockingLength;
double dBlkSizeInElVecX=U(38, 1.5);



//Insert donde in script.
if(_bOnInsert){
	//Select an element
	_Element.append(getElement(T("Select an element")));
	_Pt0 = getPoint(T("Select an insertion point"));
	showDialogOnce();
	return;
}

if(_Element.length()==0){
	eraseInstance(); 
	return;
}
if(_bOnElementDeleted)eraseInstance();
	
//Assign selected element to el.
Element el = _Element0;
ElementWallSF elW=(ElementWallSF)el;
if(!elW.bIsValid())eraseInstance();
CoordSys csEl = el.coordSys();
Point3d ptOrg=csEl.ptOrg();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();


Wall w=(Wall)el;
if(!w.bIsValid()){
	eraseInstance();
	return;
}

//Load the properties for the arguments
String sStartOffset;
if (_Map.hasString("StartOffset"))
{
	sStartOffset= _Map.getString("StartOffset");
	double dAux=sStartOffset.atof();
	dAux=dAux/25.4;
	dStartOffset.set(dAux);
}

String sEndOffset;
if (_Map.hasString("EndOffset"))
{
	sEndOffset= _Map.getString("EndOffset");
	double dAux=sEndOffset.atof();
	dAux=dAux/25.4;
	dEndOffset.set(dAux);
}

String sSpacing;
if (_Map.hasString("Spacing"))
{
	sSpacing= _Map.getString("Spacing");
	double dAux=sSpacing.atof();
	dAux=dAux/25.4;
	dSpacing.set(dAux);
}

String sLength;
if (_Map.hasString("Length"))
{
	sLength= _Map.getString("Length");
	double dAux=sLength.atof();
	dAux=dAux/25.4;
	dBlockingLength.set(dAux);
}

//set Module name
String sModuleName="VERTICAL_EDGE" + int(el.dBeamWidth()+U(25, 1)) + "_" + _ThisInst.handle() ;


assignToElementGroup(el,TRUE,0,'Z');

Beam arBmAll[]=el.beam();
Beam arBmVertical[]=vx.filterBeamsPerpendicularSort(arBmAll);
Beam arBmHorizontal[]=vy.filterBeamsPerpendicularSort(arBmAll);

//Relocate _Pt0
_Pt0=_Pt0.projectPoint(Plane(el.ptOrg(),el.vecY()),0);


if(el.vecZ().dotProduct(_Pt0 - (el.ptOrg()-el.vecZ()*el.dBeamWidth()/2)) >= U(0, 0)) {
	_Pt0=_Pt0.projectPoint(Plane(el.ptOrg(),el.vecZ()),0);
	vz = -vz;
}
else {
	_Pt0 = _Pt0.projectPoint(Plane(el.ptOrg()-el.dBeamWidth()*el.vecZ(),el.vecZ()),0);
}
//vzC is always going in the walls


//Getting closer studs to insertion point
Beam bmLeft, bmRight;
double dDistL, dDistR;
dDistL=dDistR=U(10000, 10000);
int nOneOnZero=0;
for(int b=0;b<arBmVertical.length();b++){
	Beam bm=arBmVertical[b];
	double dDistPointToBeam=vx.dotProduct(bm.ptCen()-_Pt0);
	if(abs(dDistPointToBeam)<U(2, 0.1))nOneOnZero=1;
	if(dDistPointToBeam<0){// Beam is at left
		if(dDistL>abs(dDistPointToBeam)){
			bmLeft=bm;
			dDistL=abs(dDistPointToBeam);
		}	
	}
	else{// Beam is at right
		if(dDistR>dDistPointToBeam){
			bmRight=bm;
			dDistR=dDistPointToBeam;
		}
	}
}

if(!bmLeft.bIsValid() || !bmRight.bIsValid()){
	reportMessage("\nTSL" + scriptName() + " cannot find a connecting stud on element " +el.number());
	eraseInstance();
	return;
} 

//Check blocking pieces in the way
//bHasBlocking will be true is blocking belongs to a module
Body bdBlk(_Pt0,el.vecX(),el.vecY(),el.vecZ(),(dDistL+dDistR)/2,U(10000, 600),U(1200, 50),0,1,0);
for(int b=0;b<arBmHorizontal.length();b++){
	Beam bm=arBmHorizontal[b];
	if((bm.type()== _kBlocking || bm.type()==_kSFBlocking) && bm.realBody().hasIntersection(bdBlk) )bm.dbErase();
}


Point3d ptRightOnLeftBm=bmLeft.ptCen()+vx*bmLeft.dD(vx)*.5;
Point3d ptLeftOnRightBm=bmRight.ptCen()-vx*bmRight.dD(vx)*.5;

if(dDistL<dDistR)_Pt0 = _Pt0.projectPoint(Plane(ptRightOnLeftBm+vx*dBlkSizeInElVecX/2,vx),0);
else _Pt0 = _Pt0.projectPoint(Plane(ptLeftOnRightBm-vx*dBlkSizeInElVecX/2,vx),0);


//Check spacing between
double dDistSpace=vx.dotProduct(ptLeftOnRightBm-ptRightOnLeftBm);
if(abs(dBlkSizeInElVecX-dDistSpace)>U(3, 0.125)){
	if(dDistSpace<dBlkSizeInElVecX){
		reportMessage("\nCannot position " + scriptName() + " on element " + el.number() + " because the space is too small");
		eraseInstance();
		return;
	}
	else if(dDistSpace>dBlkSizeInElVecX && dDistSpace<(dBlkSizeInElVecX+el.dBeamHeight())){
		reportMessage("\nCannot position " + scriptName() + " on element " + el.number() + " because the space is too large");
		eraseInstance();
		return;
	}
	else if(dDistSpace>dBlkSizeInElVecX && dDistSpace>(dBlkSizeInElVecX+el.dBeamHeight())){
		if(dDistR>abs(dDistL)){
			Beam bmNew=bmLeft.dbCopy();
			bmNew.transformBy(vx*(dBlkSizeInElVecX+el.dBeamHeight()));
			bmRight=bmNew;
		}
		else{
			Beam bmNew=bmRight.dbCopy();
			bmNew.transformBy(-vx*(dBlkSizeInElVecX+el.dBeamHeight()));
			bmLeft=bmNew;
		}
	}
}

//Get shape points to calculate offset values
Point3d arPtBmSide[0];

arPtBmSide.append(bmLeft.realBody().allVertices());
arPtBmSide.append(bmRight.realBody().allVertices());

arPtBmSide=Line(ptOrg,vy).orderPoints(arPtBmSide);

double dMaxHeight=vy.dotProduct(arPtBmSide[arPtBmSide.length()-1]-ptOrg);
double dBottomPlateThick=vy.dotProduct(arPtBmSide[0]-ptOrg);

Point3d arPtBlock[0];

//do something special for end offset
double dOffsetDown=U(0, 0);//if >0, it needs blocking at tope forced in
if(dEndOffset == U(0, 0))dMaxHeight -= dBlkSizeInElVecY/2;
else if(dEndOffset <= (dBlkSizeInElVecY/2 + U(75, 3))){
	dMaxHeight -= dBlkSizeInElVecY*1.5;
	dOffsetDown=dBlkSizeInElVecY/2;
}
else {
	dMaxHeight -= (dEndOffset+dBlkSizeInElVecY*0.5);
	dOffsetDown=dEndOffset;
}
//define some points for blocks

	
double dGrow=dStartOffset;

//see if we force one at the bottom
if(dGrow == U(0, 0)){
	dGrow = dBlkSizeInElVecY/2+dBottomPlateThick;
}
Point3d ptBlock=_Pt0+dGrow*vy;
	
while(dGrow < dMaxHeight){//get all points possible
	arPtBlock.append(ptBlock);
	
	ptBlock.transformBy((dSpacing+dBlockingLength)*vy);					
	dGrow+=dSpacing+dBlockingLength;
}
if(dOffsetDown>U(0, 0)){//force at the top
	dMaxHeight=vy.dotProduct(arPtBmSide[arPtBmSide.length()-1]-ptOrg);
	arPtBlock.append(_Pt0+(dMaxHeight-dOffsetDown)*vy);
}
		
		
arPtBlock=Line(el.ptOrg(),el.vecY()).orderPoints(arPtBlock);
	
for(int i=0;i<arPtBlock.length();i++){
			
	Beam bm1;		
		
	bm1.dbCreate(arPtBlock[i], vy, vx, vz, dBlockingLength, U(10, 1.5), el.dBeamWidth(), 0, 0, 1);
	bm1.setType(_kBlocking);
	bm1.setColor(nColor);
	bm1.setModule(sModuleName);
	bm1.setHsbId("12");
	bm1.setMaterial(strMat);
	bm1.setGrade(strGrade);
	bm1.assignToElementGroup(el,TRUE,0,'Z');
}

bmLeft.setColor(nColor);
bmRight.setColor(nColor);
bmLeft.setModule(sModuleName);
bmRight.setModule(sModuleName);


eraseInstance();
return;

























#End
#BeginThumbnail


#End
