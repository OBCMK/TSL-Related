#Version 8
#BeginDescription
Version 0.1 Will create Beams and attach to current group. Has right click menu to recreate or delete beams












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"inch");


///////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////
//Set some Properties

int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};


//Start Properties
PropString strEmpty0(strProp,"- - - - - - - - - - - - - - - -",T("PLACEMENT PROPERTIES"));strProp++;
strEmpty0.setReadOnly(true);

String arJustify[]={"Left","Center","Right"};
double arEnds1Off[]={U(0),U(-0.5),U(1)};
double arEnds2Off[]={U(-1),U(0.5),U(0)};
int arNFlag[]={1,0,-1};

PropString strJustify(strProp,arJustify,T("  Justification"),1);strProp++;

PropDouble dElev(dProp,U(-14.75),T("  Elevation"));dProp++;

PropString strClose(strProp,arYN,T("  Closed"),1);strProp++;

PropString strEmpty1(strProp,"- - - - - - - - - - - - - - - -",T("BEAM PROPERTIES"));strProp++;
strEmpty1.setReadOnly(true);

String arBmTypes[]={"2x6","2x8"};
double arDWidths[]={U(5.5),U(7.25)};

PropString strBmType(strProp,arBmTypes,T("  Type"),0);strProp++;

PropString strPT(strProp,arYN,T("  Pressure Treated"),1);strProp++;

PropString strMat(strProp,"",T("  Material"),0);strProp++;

//PropString strGrade(strProp,"",T("  Species"),0);strProp++;


///////////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////////
//Insert rootine

// bOnInsert
if (_bOnInsert){
	
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	showDialog();
	
	Group gr=_kCurrentGroup;
	String strName=gr.name();
	if(strName.length()<2){
		reportWarning("\nThe proper group must be set current");
		eraseInstance();
		return;
	}
	else{
		reportMessage("\nWill be assigned to group: " + strName);
		_Map.setString("GROUP",strName);
		gr.setBIsDeliverableContainer(TRUE);
	}	

	
	
	Point3d arPtInsert[0];	
	
	_PtG.append(getPoint(T("\nSelect a start Point")));
	
	Point3d ptLast=_PtG[0];
	//arPtInsert.append(_Pt0);
	int bIsClose=0;
	PLine pl;
	pl.addVertex(ptLast);

	
	while(1){
		PrPoint ssE(T("\nSelect next Point"),ptLast);
		if (ssE.go()== _kOk)
		{
			ptLast=ssE.value();
			_PtG.append(ptLast);
			pl.addVertex(ptLast);
		}
		else{
			String str=getString("\nEnter [C] to Close");
			str.makeUpper();
			if(str.find("C",0)>-1){
				pl.addVertex(ptLast);
				bIsClose=1;
				strClose.set(arYN[0]);
			}
			break;
		}
	}

}//END if (_bOnInsert)



if(_PtG.length()<2){
	eraseInstance();
	return;
}
Group gr;
if(_Map.hasString("GROUP")){
	gr=Group(_Map.getString("GROUP"));
}
else{
	reportWarning(scriptName()+" TSL was not applied a group at insertion");
	eraseInstance();
	return;
}

//assign the TSL to this group
gr.addEntity( _ThisInst ,TRUE);


//set recalc trigger
String strCreate="Create/Recreate Beams";
String strDelete="Delete Beams";

addRecalcTrigger(_kContext,strCreate);
addRecalcTrigger(_kContext,strDelete);
//Project to proper elevation
Plane pnW(_PtW+dElev*_ZW,_ZW);
Display dp(7);


// draw the path
PLine plPath;

for(int i=0;i<_PtG.length(); i++){
	_PtG[i]=_PtG[i].projectPoint(pnW,U(0));
	plPath.addVertex(_PtG[i]);
}


//add point to the list to create beam latter
Point3d arPtLine[0];
arPtLine.append(_PtG);

//Start index
int nStart=0;

//Tweak some items if the line is closed
if(strClose==arYN[0]){
	plPath.close();	
	arPtLine.insertAt(0,_PtG[_PtG.length()-1]);
	arPtLine.append(_PtG[0]);
	arPtLine.append(_PtG[1]);
	nStart=1;
}

dp.draw(plPath);
_Pt0.setToAverage(_PtG);


//Display at Pt0
PLine plLine,plArrow;
plLine.addVertex(_Pt0);
plLine.addVertex(_Pt0+_XW*U(3));
plArrow.addVertex(_Pt0+_XW*U(2)+_YW*U(0.5));
plArrow.addVertex(_Pt0+_XW*U(3));
plArrow.addVertex(_Pt0+_XW*U(2)-_YW*U(0.5));

CoordSys csRotate;
csRotate.setToRotation(90,_ZW,_Pt0);
for(int i=0;i<4; i++){
	dp.draw(plLine);
	dp.draw(plArrow);
	plLine.transformBy(csRotate);
	plArrow.transformBy(csRotate);
}


//Clear beams from map
if(_kExecuteKey == strCreate || _kExecuteKey ==strDelete ){
	int nCount=0;
	
	//Clear map
	while(1){
		if(_Map.hasEntity("bm"+nCount)){
			Entity ent=_Map.getEntity("bm"+nCount);
			ent.dbErase();
			_Map.removeAt("bm"+nCount,FALSE);
			nCount++;
		}
		else{
			break;
		}
	}
}


//create Beams
if(_kExecuteKey == strCreate || _bOnInsert){
//if(1){
	//get variables
	double dW=arDWidths[arBmTypes.find(strBmType)];
	int nFlag=arNFlag[arJustify.find(strJustify)];
	int nColor=32;
	String strGrade="SPF";
	if(strPT==arYN[0]){
		nColor=3;
		strGrade="PT";
	}
	int nCount=0;
	
	for(int i=nStart;i<arPtLine.length()-(1+nStart); i++){
		double dEnd1Off=arEnds1Off[arJustify.find(strJustify)];
		double dEnd2Off=arEnds2Off[arJustify.find(strJustify)];
		Vector3d vMain(arPtLine[i+1]-arPtLine[i]);
		LineSeg lnSeg(arPtLine[i+1],arPtLine[i]);
		vMain.normalize();
		Vector3d vy=vMain.crossProduct(_ZW);
		Vector3d v1=-vMain,v2=vMain;
		//adjust v1
		if(i>0){
			Vector3d vBefore(arPtLine[i-1]-arPtLine[i]);
			vBefore.normalize();
			v1=vBefore.crossProduct(_ZW);
			if(v1.dotProduct(vMain)>0){
				v1=-v1;
				dEnd1Off=dEnd1Off*-1;
			}
		}
		else{
			dEnd1Off=U(0);
		}
		if(i<arPtLine.length()-2){
			Vector3d vAfter(arPtLine[i+1]-arPtLine[i+2]);
			vAfter.normalize();
			v2=vAfter.crossProduct(_ZW);
			if(v2.dotProduct(vMain)<0){
				v2=-v2;
				dEnd2Off=dEnd2Off*-1;
			}
		}
		else{
			dEnd2Off=U(0);
		}
		
		vy.vis(arPtLine[i],4);
		vMain.vis(arPtLine[i],1);
		v1.vis(arPtLine[i],5);
		v2.vis(arPtLine[i+1]);
		
		//Assign cuts
		Cut ct1(arPtLine[i]+v1*dEnd1Off*dW,v1);
		Cut ct2(arPtLine[i+1]+v2*dEnd2Off*dW,v2);
		
		Beam bm;
		bm.dbCreate(lnSeg.ptMid(),vMain,vy,_ZW,U(1),dW,U(1.5),0,nFlag,-1);
		bm.setColor(nColor);
		bm.setGrade(strGrade);
		bm.setMaterial(strMat);
		gr.addEntity(bm,TRUE);
		_Map.appendEntity("bm"+nCount,bm);
		bm.addToolStatic(ct1,TRUE);
		bm.addToolStatic(ct2,TRUE);
		nCount++;
	}
}







#End
#BeginThumbnail















#End
