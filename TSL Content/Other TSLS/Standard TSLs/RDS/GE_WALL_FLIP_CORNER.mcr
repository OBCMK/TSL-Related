#Version 8
#BeginDescription
Version 0.2 //used to flip wall corners


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 2
#KeyWords 
#BeginContents
Unit(1,"inch"); // script uses inch

//Flag that controls angulal walls
int nAngleConfig=7;
//0=butt and pass, 1=Miter, 2= open angle, 3=Miter-square bottom,4=Miter-square top,5=Square-miter bottom,6=Square-miter top
//7=Prompt
String strPrompt="\nAngle Type [1 Butt and pass/2 Miter/3 Open angle/4 Miter-square bottom/5 Miter-square top/6 Square-miter bottom/7 Square-miter top] <2>";

//angle tolerance for 90 degree corners
double dTol=4;//in degrees

///////////////////////////////////////////////Properties////////////////////////////////////

int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};


// bOnInsert
if (_bOnInsert)
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}

	PrEntity ssE("\n"+T("Select 2 elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_Element.length()!=2){
	eraseInstance();
	return;
}

//}//End Insert while testing

// check implementation requirements
if (_Element.length()!=2) { return;} 
if (_Element.length()==0) {eraseInstance(); return;}

//name both Elements
Element el1=_Element[0],el2=_Element[1];
ElementWall el1W=(ElementWall)el1;
ElementWall el2W=(ElementWall)el2;

Plane pn1(el1.ptOrg(),el1.vecZ()),pn2(el2.ptOrg(),el2.vecZ());
Line ln1(el1.ptOrg(),el1.vecX()),ln2(el2.ptOrg(),el2.vecX());
Vector3d v1=el1.vecX(),v2=el2.vecX();
Point3d ptCen1,ptCen2;
ptCen1.setToAverage(el1.plOutlineWall().vertexPoints(TRUE));
ptCen2.setToAverage(el2.plOutlineWall().vertexPoints(TRUE));

//see if there is a condition
if(!ln1.hasIntersection(pn2))eraseInstance();

//Create a mees of point to determin all corners
Point3d arPt[0];
arPt.append(ln1.intersect(pn2,U(0)));
arPt.append(ln2.intersect(pn1,U(0)));
ln1.transformBy(-el1.vecZ()*el1.dBeamWidth());
ln2.transformBy(-el2.vecZ()*el2.dBeamWidth());
arPt.append(ln1.intersect(pn2,U(0)));
arPt.append(ln2.intersect(pn1,U(0)));
pn1.transformBy(-el1.vecZ()*el1.dBeamWidth());
pn2.transformBy(-el2.vecZ()*el2.dBeamWidth());
arPt.append(ln1.intersect(pn2,U(0)));
arPt.append(ln2.intersect(pn1,U(0)));
ln1.transformBy(el1.vecZ()*el1.dBeamWidth());
ln2.transformBy(el2.vecZ()*el2.dBeamWidth());
arPt.append(ln1.intersect(pn2,U(0)));
arPt.append(ln2.intersect(pn1,U(0)));

_Pt0.setToAverage(arPt);

//see if vectors must be flipped
if(v1.dotProduct(_Pt0-ptCen1)<U(0))v1=-v1;
if(v2.dotProduct(_Pt0-ptCen2)<U(0))v2=-v2;

Vector3d vMiter(v1+v2);
vMiter.normalize();
Vector3d vMiterNorm=vMiter.crossProduct(el1.vecY());
vMiterNorm.normalize();

arPt=Line(_Pt0,-vMiter).orderPoints(arPt);
Point3d arPt1[]=Line(_Pt0,-v1).orderPoints(arPt);
Point3d arPt2[]=Line(_Pt0,-v2).orderPoints(arPt);

//Calculate distance to extreme most point to get which one goes first
Point3d ptC1=el1.plOutlineWall().closestPointTo(arPt[0]),ptC2=el2.plOutlineWall().closestPointTo(arPt[0]);

if(abs(v1.angleTo(v2)- 90)<=dTol){
	
	if(Vector3d(ptC1-arPt[0]).length()>Vector3d(ptC2-arPt[0]).length()){
		Plane pnCut1(arPt1[0],el2.vecZ()),pnCut2(arPt2[arPt2.length()-1],el1.vecZ());
		el1W.stretchOutlineTo(pnCut1);
		el2W.stretchOutlineTo(pnCut2);
	}
	else{
		Plane pnCut1(arPt1[arPt1.length()-1],el2.vecZ()),pnCut2(arPt2[0],el1.vecZ());
		el1W.stretchOutlineTo(pnCut1);
		el2W.stretchOutlineTo(pnCut2);	
	}
}
else
{
	reportMessage("\nConnection angle of " +  v1.angleTo(v2) + " degrees");
	
	int nConfig=1;
	
	if(nAngleConfig==7){
		int n= getInt(strPrompt);
		if(n>0 && n<8) nConfig=n-1;
		else nConfig=1;
	}
	
	if(nConfig==0){//butt and pass
		if(Vector3d(ptC1-arPt[0]).length()>Vector3d(ptC2-arPt[0]).length()){
			Plane pnCut1(arPt1[0],el2.vecZ()),pnCut2(arPt2[arPt2.length()-1],el1.vecZ());
			el1W.stretchOutlineTo(pnCut1);
			el2W.stretchOutlineTo(pnCut2);
		}
		else{
			Plane pnCut1(arPt1[arPt1.length()-1],el2.vecZ()),pnCut2(arPt2[0],el1.vecZ());
			el1W.stretchOutlineTo(pnCut1);
			el2W.stretchOutlineTo(pnCut2);	
		}
	}
	else if(nConfig==1){//miter
		Plane pnCut(arPt[0],vMiterNorm);
		el1W.stretchOutlineTo(pnCut);
		el2W.stretchOutlineTo(pnCut);
	}	
	else if(nConfig==2){//open
			Plane pnCut1(arPt[arPt.length()-1],v1),pnCut2(arPt[arPt.length()-1],v2);
			el1W.stretchOutlineTo(pnCut1);
			el2W.stretchOutlineTo(pnCut2);
	}	
	else if(nConfig==3){//open
			Plane pnCut(arPt[arPt.length()-1],v1);
			el1W.stretchOutlineTo(pnCut);
			el2W.stretchOutlineTo(pnCut);
	}		
	else if(nConfig==4){//open
			Plane pnCut(arPt[0],v1);
			el1W.stretchOutlineTo(pnCut);
			el2W.stretchOutlineTo(pnCut);
	}
	else if(nConfig==5){//open
			Plane pnCut(arPt[arPt.length()-1],v2);
			el1W.stretchOutlineTo(pnCut);
			el2W.stretchOutlineTo(pnCut);
	}		
	else if(nConfig==6){//open
			Plane pnCut(arPt[0],v2);
			el1W.stretchOutlineTo(pnCut);
			el2W.stretchOutlineTo(pnCut);
	}	
}
				
Group grp1 = el1W.elementGroup();
Group grp2 = el2W.elementGroup();
String strName1 = grp1.name();
String strName2 = grp2.name();
pushCommandOnCommandStack("-Hsb_GenerateConstruction "+strName1);
pushCommandOnCommandStack("-Hsb_GenerateConstruction "+strName2);

eraseInstance();
return;



















#End
#BeginThumbnail






#End
