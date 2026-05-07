#Version 7
#BeginDescription
Version 1.0   14.02.2005   th@hsb-systems.de
   - fügt für die gewählten Elemente 'HuS Rasterstiele Slave' ein
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// props
	U(1,"mm");
	PropString sMat(0,"NH",T("Material"));
	PropString sGrade(1,"203",T("Grade"));
	PropDouble dWidth(0,U(80),T("Width"));
	PropString sDimstyle(2,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,11,T("Color"));


// bOnInsert
	if(_bOnInsert){
		showDialog();
		PrEntity ssE(T("Select elements"),Element());
		Element el[0];
  		if (ssE.go()){
			el = ssE.elementSet();
			for (int i = 0; i < el.length(); i++)
				if (!el[i].bIsKindOf(ERoofPlane())){
					_Element.append(el[i]);
					TslInst tsl;
					String strScriptName = "HuS Rasterstiele Slave"; // name of the script
  					Vector3d vecUcsX(1,0,0);
  					Vector3d vecUcsY(0,1,0);
					Beam lstBeams[0];
					Element lstElements[0];
					Point3d lstPoints[0];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];
					lstElements.append(_Element[i]);
					lstPoints.append(_Element[i].coordSys().ptOrg() - _ZW * U(100));
					lstPropString.append(sMat);
					lstPropString.append(sGrade);
					lstPropString.append(sDimstyle);
					lstPropDouble.append(dWidth);
					lstPropInt.append(nColor);
					tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
      					lstPropInt, lstPropDouble, lstPropString ); // create new instance
				}
				
		}	
		eraseInstance();
		return;
	}	

#End
#BeginThumbnail

#End
