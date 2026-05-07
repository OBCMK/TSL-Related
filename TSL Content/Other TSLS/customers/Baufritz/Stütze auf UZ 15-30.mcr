#Version 6
#BeginDescription
Baufritz-Stützen auf Unterzug 15-30
Automatisch erzeugt durch Michael Leinsle 14.11.2002
Eigenschaften:
---

Version: 1.0
Datum: 14.11.02
Autor: Michael Leinsle
#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#BeginContents
_X0.vis(_Pt0,1);//zeigt Vektor X von Stab 0 an
U(1,"mm");//lege mm als Standardeinheit fest
Point3d p1=_Pt0-_X0*U(90);//definiere Punkt p1 relativ von _Pt0- 90mm
//die nächste Zeile war der Originalcode:
//Cut endcut (_Pt0, _Z1);
//die nächste Zeile ersetzt den Punkt _Pt0 durch p1 und schiebt dadurch den Schnitt vom UZ weg
Cut endcut (p1, _Z1);


// The automatic generated contents;
//die nächste Zeile war der Originalcode:
//Cut endcut (_Pt0, _Z1);
_Beam0.addTool(endcut,1);
View vxy(_Pt0, _X0, _Y0, 0,0, U(200), U(200), 1);
View vyz(_Pt0, _Y0, _Z0, U(400),U(400), U(200), U(200), 1);
View vxz(_Pt0, _X0, _Z0, U(800),U(800), U(200), U(200), 1);


// Automatic recorded
Vector3d Rohr_PL_VEC = -_X0;
PLine Rohr_PL( Rohr_PL_VEC);
Point3d Rohr_PL_PT = _Pt0 + 12.5*_X0 + 8.7448378*_Y0 -19.641227*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT);
Point3d Rohr_PL_PT0 = Rohr_PL_PT -2.1009724*_Y0 -0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT0, 0);
Point3d Rohr_PL_PT1 = Rohr_PL_PT0 -2.173764*_Y0 -0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT1, 0);
Point3d Rohr_PL_PT2 = Rohr_PL_PT1 -2.2227394*_Y0 -0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT2, 0);
Point3d Rohr_PL_PT3 = Rohr_PL_PT2 -2.247362*_Y0 -0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT3, 0);
Point3d Rohr_PL_PT4 = Rohr_PL_PT3 -2.247362*_Y0 + 0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT4, 0);
Point3d Rohr_PL_PT5 = Rohr_PL_PT4 -2.2227394*_Y0 + 0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT5, 0);
Point3d Rohr_PL_PT6 = Rohr_PL_PT5 -2.173764*_Y0 + 0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT6, 0);
Point3d Rohr_PL_PT7 = Rohr_PL_PT6 -2.1009724*_Y0 + 0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT7, 0);
Point3d Rohr_PL_PT8 = Rohr_PL_PT7 -2.0051622*_Y0 + 1.0216812*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT8, 0);
Point3d Rohr_PL_PT9 = Rohr_PL_PT8 -1.8873829*_Y0 + 1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT9, 0);
Point3d Rohr_PL_PT10 = Rohr_PL_PT9 -1.7489251*_Y0 + 1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT10, 0);
Point3d Rohr_PL_PT11 = Rohr_PL_PT10 -1.5913057*_Y0 + 1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT11, 0);
Point3d Rohr_PL_PT12 = Rohr_PL_PT11 -1.4162516*_Y0 + 1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT12, 0);
Point3d Rohr_PL_PT13 = Rohr_PL_PT12 -1.2256808*_Y0 + 1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT13, 0);
Point3d Rohr_PL_PT14 = Rohr_PL_PT13 -1.0216812*_Y0 + 2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT14, 0);
Point3d Rohr_PL_PT15 = Rohr_PL_PT14 -0.80648776*_Y0 + 2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT15, 0);
Point3d Rohr_PL_PT16 = Rohr_PL_PT15 -0.58245832*_Y0 + 2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT16, 0);
Point3d Rohr_PL_PT17 = Rohr_PL_PT16 -0.35204733*_Y0 + 2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT17, 0);
Point3d Rohr_PL_PT18 = Rohr_PL_PT17 -0.11777925*_Y0 + 2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT18, 0);
Point3d Rohr_PL_PT19 = Rohr_PL_PT18 + 0.11777925*_Y0 + 2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT19, 0);
Point3d Rohr_PL_PT20 = Rohr_PL_PT19 + 0.35204733*_Y0 + 2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT20, 0);
Point3d Rohr_PL_PT21 = Rohr_PL_PT20 + 0.58245832*_Y0 + 2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT21, 0);
Point3d Rohr_PL_PT22 = Rohr_PL_PT21 + 0.80648776*_Y0 + 2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT22, 0);
Point3d Rohr_PL_PT23 = Rohr_PL_PT22 + 1.0216812*_Y0 + 2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT23, 0);
Point3d Rohr_PL_PT24 = Rohr_PL_PT23 + 1.2256808*_Y0 + 1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT24, 0);
Point3d Rohr_PL_PT25 = Rohr_PL_PT24 + 1.4162516*_Y0 + 1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT25, 0);
Point3d Rohr_PL_PT26 = Rohr_PL_PT25 + 1.5913057*_Y0 + 1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT26, 0);
Point3d Rohr_PL_PT27 = Rohr_PL_PT26 + 1.7489251*_Y0 + 1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT27, 0);
Point3d Rohr_PL_PT28 = Rohr_PL_PT27 + 1.8873829*_Y0 + 1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT28, 0);
Point3d Rohr_PL_PT29 = Rohr_PL_PT28 + 2.0051622*_Y0 + 1.0216812*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT29, 0);
Point3d Rohr_PL_PT30 = Rohr_PL_PT29 + 2.1009724*_Y0 + 0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT30, 0);
Point3d Rohr_PL_PT31 = Rohr_PL_PT30 + 2.173764*_Y0 + 0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT31, 0);
Point3d Rohr_PL_PT32 = Rohr_PL_PT31 + 2.2227394*_Y0 + 0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT32, 0);
Point3d Rohr_PL_PT33 = Rohr_PL_PT32 + 2.247362*_Y0 + 0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT33, 0);
Point3d Rohr_PL_PT34 = Rohr_PL_PT33 + 2.247362*_Y0 -0.11777925*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT34, 0);
Point3d Rohr_PL_PT35 = Rohr_PL_PT34 + 2.2227394*_Y0 -0.35204733*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT35, 0);
Point3d Rohr_PL_PT36 = Rohr_PL_PT35 + 2.173764*_Y0 -0.58245832*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT36, 0);
Point3d Rohr_PL_PT37 = Rohr_PL_PT36 + 2.1009724*_Y0 -0.80648776*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT37, 0);
Point3d Rohr_PL_PT38 = Rohr_PL_PT37 + 2.0051622*_Y0 -1.0216812*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT38, 0);
Point3d Rohr_PL_PT39 = Rohr_PL_PT38 + 1.8873829*_Y0 -1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT39, 0);
Point3d Rohr_PL_PT40 = Rohr_PL_PT39 + 1.7489251*_Y0 -1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT40, 0);
Point3d Rohr_PL_PT41 = Rohr_PL_PT40 + 1.5913057*_Y0 -1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT41, 0);
Point3d Rohr_PL_PT42 = Rohr_PL_PT41 + 1.4162516*_Y0 -1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT42, 0);
Point3d Rohr_PL_PT43 = Rohr_PL_PT42 + 1.2256808*_Y0 -1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT43, 0);
Point3d Rohr_PL_PT44 = Rohr_PL_PT43 + 1.0216812*_Y0 -2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT44, 0);
Point3d Rohr_PL_PT45 = Rohr_PL_PT44 + 0.80648776*_Y0 -2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT45, 0);
Point3d Rohr_PL_PT46 = Rohr_PL_PT45 + 0.58245832*_Y0 -2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT46, 0);
Point3d Rohr_PL_PT47 = Rohr_PL_PT46 + 0.35204733*_Y0 -2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT47, 0);
Point3d Rohr_PL_PT48 = Rohr_PL_PT47 + 0.11777925*_Y0 -2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT48, 0);
Point3d Rohr_PL_PT49 = Rohr_PL_PT48 -0.11777925*_Y0 -2.247362*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT49, 0);
Point3d Rohr_PL_PT50 = Rohr_PL_PT49 -0.35204733*_Y0 -2.2227394*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT50, 0);
Point3d Rohr_PL_PT51 = Rohr_PL_PT50 -0.58245832*_Y0 -2.173764*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT51, 0);
Point3d Rohr_PL_PT52 = Rohr_PL_PT51 -0.80648776*_Y0 -2.1009724*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT52, 0);
Point3d Rohr_PL_PT53 = Rohr_PL_PT52 -1.0216812*_Y0 -2.0051622*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT53, 0);
Point3d Rohr_PL_PT54 = Rohr_PL_PT53 -1.2256808*_Y0 -1.8873829*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT54, 0);
Point3d Rohr_PL_PT55 = Rohr_PL_PT54 -1.4162516*_Y0 -1.7489251*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT55, 0);
Point3d Rohr_PL_PT56 = Rohr_PL_PT55 -1.5913057*_Y0 -1.5913057*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT56, 0);
Point3d Rohr_PL_PT57 = Rohr_PL_PT56 -1.7489251*_Y0 -1.4162516*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT57, 0);
Point3d Rohr_PL_PT58 = Rohr_PL_PT57 -1.8873829*_Y0 -1.2256808*_Z0;
Rohr_PL.addVertex( Rohr_PL_PT58, 0);
Rohr_PL.addVertex( 0);
Vector3d Rohr_VEC = -205*_X0;
MetalPart Rohr( Rohr_PL, Rohr_VEC, 0);
Vector3d Kopfplatte_PL_VEC = -_X0;
PLine Kopfplatte_PL( Kopfplatte_PL_VEC);
Point3d Kopfplatte_PL_PT = _Pt0 -90*_X0 + 20.760035*_Y0 -46.627803*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT);
Point3d Kopfplatte_PL_PT0 = Kopfplatte_PL_PT -4.9876582*_Y0 -1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT0, 0);
Point3d Kopfplatte_PL_PT1 = Kopfplatte_PL_PT0 -5.1604636*_Y0 -1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT1, 0);
Point3d Kopfplatte_PL_PT2 = Kopfplatte_PL_PT1 -5.27673*_Y0 -0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT2, 0);
Point3d Kopfplatte_PL_PT3 = Kopfplatte_PL_PT2 -5.3351834*_Y0 -0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT3, 0);
Point3d Kopfplatte_PL_PT4 = Kopfplatte_PL_PT3 -5.3351834*_Y0 + 0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT4, 0);
Point3d Kopfplatte_PL_PT5 = Kopfplatte_PL_PT4 -5.27673*_Y0 + 0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT5, 0);
Point3d Kopfplatte_PL_PT6 = Kopfplatte_PL_PT5 -5.1604636*_Y0 + 1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT6, 0);
Point3d Kopfplatte_PL_PT7 = Kopfplatte_PL_PT6 -4.9876582*_Y0 + 1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT7, 0);
Point3d Kopfplatte_PL_PT8 = Kopfplatte_PL_PT7 -4.7602069*_Y0 + 2.4254466*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT8, 0);
Point3d Kopfplatte_PL_PT9 = Kopfplatte_PL_PT8 -4.4806018*_Y0 + 2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT9, 0);
Point3d Kopfplatte_PL_PT10 = Kopfplatte_PL_PT9 -4.1519063*_Y0 + 3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT10, 0);
Point3d Kopfplatte_PL_PT11 = Kopfplatte_PL_PT10 -3.7777216*_Y0 + 3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT11, 0);
Point3d Kopfplatte_PL_PT12 = Kopfplatte_PL_PT11 -3.3621474*_Y0 + 4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT12, 0);
Point3d Kopfplatte_PL_PT13 = Kopfplatte_PL_PT12 -2.9097368*_Y0 + 4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT13, 0);
Point3d Kopfplatte_PL_PT14 = Kopfplatte_PL_PT13 -2.4254466*_Y0 + 4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT14, 0);
Point3d Kopfplatte_PL_PT15 = Kopfplatte_PL_PT14 -1.9145826*_Y0 + 4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT15, 0);
Point3d Kopfplatte_PL_PT16 = Kopfplatte_PL_PT15 -1.3827421*_Y0 + 5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT16, 0);
Point3d Kopfplatte_PL_PT17 = Kopfplatte_PL_PT16 -0.83575193*_Y0 + 5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT17, 0);
Point3d Kopfplatte_PL_PT18 = Kopfplatte_PL_PT17 -0.27960511*_Y0 + 5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT18, 0);
Point3d Kopfplatte_PL_PT19 = Kopfplatte_PL_PT18 + 0.27960511*_Y0 + 5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT19, 0);
Point3d Kopfplatte_PL_PT20 = Kopfplatte_PL_PT19 + 0.83575193*_Y0 + 5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT20, 0);
Point3d Kopfplatte_PL_PT21 = Kopfplatte_PL_PT20 + 1.3827421*_Y0 + 5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT21, 0);
Point3d Kopfplatte_PL_PT22 = Kopfplatte_PL_PT21 + 1.9145826*_Y0 + 4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT22, 0);
Point3d Kopfplatte_PL_PT23 = Kopfplatte_PL_PT22 + 2.4254466*_Y0 + 4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT23, 0);
Point3d Kopfplatte_PL_PT24 = Kopfplatte_PL_PT23 + 2.9097368*_Y0 + 4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT24, 0);
Point3d Kopfplatte_PL_PT25 = Kopfplatte_PL_PT24 + 3.3621474*_Y0 + 4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT25, 0);
Point3d Kopfplatte_PL_PT26 = Kopfplatte_PL_PT25 + 3.7777216*_Y0 + 3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT26, 0);
Point3d Kopfplatte_PL_PT27 = Kopfplatte_PL_PT26 + 4.1519063*_Y0 + 3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT27, 0);
Point3d Kopfplatte_PL_PT28 = Kopfplatte_PL_PT27 + 4.4806018*_Y0 + 2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT28, 0);
Point3d Kopfplatte_PL_PT29 = Kopfplatte_PL_PT28 + 4.7602069*_Y0 + 2.4254466*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT29, 0);
Point3d Kopfplatte_PL_PT30 = Kopfplatte_PL_PT29 + 4.9876582*_Y0 + 1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT30, 0);
Point3d Kopfplatte_PL_PT31 = Kopfplatte_PL_PT30 + 5.1604636*_Y0 + 1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT31, 0);
Point3d Kopfplatte_PL_PT32 = Kopfplatte_PL_PT31 + 5.27673*_Y0 + 0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT32, 0);
Point3d Kopfplatte_PL_PT33 = Kopfplatte_PL_PT32 + 5.3351834*_Y0 + 0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT33, 0);
Point3d Kopfplatte_PL_PT34 = Kopfplatte_PL_PT33 + 5.3351834*_Y0 -0.27960511*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT34, 0);
Point3d Kopfplatte_PL_PT35 = Kopfplatte_PL_PT34 + 5.27673*_Y0 -0.83575193*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT35, 0);
Point3d Kopfplatte_PL_PT36 = Kopfplatte_PL_PT35 + 5.1604636*_Y0 -1.3827421*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT36, 0);
Point3d Kopfplatte_PL_PT37 = Kopfplatte_PL_PT36 + 4.9876582*_Y0 -1.9145826*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT37, 0);
Point3d Kopfplatte_PL_PT38 = Kopfplatte_PL_PT37 + 4.7602069*_Y0 -2.4254466*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT38, 0);
Point3d Kopfplatte_PL_PT39 = Kopfplatte_PL_PT38 + 4.4806018*_Y0 -2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT39, 0);
Point3d Kopfplatte_PL_PT40 = Kopfplatte_PL_PT39 + 4.1519063*_Y0 -3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT40, 0);
Point3d Kopfplatte_PL_PT41 = Kopfplatte_PL_PT40 + 3.7777216*_Y0 -3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT41, 0);
Point3d Kopfplatte_PL_PT42 = Kopfplatte_PL_PT41 + 3.3621474*_Y0 -4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT42, 0);
Point3d Kopfplatte_PL_PT43 = Kopfplatte_PL_PT42 + 2.9097368*_Y0 -4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT43, 0);
Point3d Kopfplatte_PL_PT44 = Kopfplatte_PL_PT43 + 2.4254466*_Y0 -4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT44, 0);
Point3d Kopfplatte_PL_PT45 = Kopfplatte_PL_PT44 + 1.9145826*_Y0 -4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT45, 0);
Point3d Kopfplatte_PL_PT46 = Kopfplatte_PL_PT45 + 1.3827421*_Y0 -5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT46, 0);
Point3d Kopfplatte_PL_PT47 = Kopfplatte_PL_PT46 + 0.83575193*_Y0 -5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT47, 0);
Point3d Kopfplatte_PL_PT48 = Kopfplatte_PL_PT47 + 0.27960511*_Y0 -5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT48, 0);
Point3d Kopfplatte_PL_PT49 = Kopfplatte_PL_PT48 -0.27960511*_Y0 -5.3351834*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT49, 0);
Point3d Kopfplatte_PL_PT50 = Kopfplatte_PL_PT49 -0.83575193*_Y0 -5.27673*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT50, 0);
Point3d Kopfplatte_PL_PT51 = Kopfplatte_PL_PT50 -1.3827421*_Y0 -5.1604636*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT51, 0);
Point3d Kopfplatte_PL_PT52 = Kopfplatte_PL_PT51 -1.9145826*_Y0 -4.9876582*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT52, 0);
Point3d Kopfplatte_PL_PT53 = Kopfplatte_PL_PT52 -2.4254466*_Y0 -4.7602069*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT53, 0);
Point3d Kopfplatte_PL_PT54 = Kopfplatte_PL_PT53 -2.9097368*_Y0 -4.4806018*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT54, 0);
Point3d Kopfplatte_PL_PT55 = Kopfplatte_PL_PT54 -3.3621474*_Y0 -4.1519063*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT55, 0);
Point3d Kopfplatte_PL_PT56 = Kopfplatte_PL_PT55 -3.7777216*_Y0 -3.7777216*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT56, 0);
Point3d Kopfplatte_PL_PT57 = Kopfplatte_PL_PT56 -4.1519063*_Y0 -3.3621474*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT57, 0);
Point3d Kopfplatte_PL_PT58 = Kopfplatte_PL_PT57 -4.4806018*_Y0 -2.9097368*_Z0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT58, 0);
Kopfplatte_PL.addVertex( 0);
Vector3d Kopfplatte_VEC = -8*_X0;
MetalPart Kopfplatte( Kopfplatte_PL, Kopfplatte_VEC, 1);
Point3d A_DR_PT = _Pt0 -90*_X0;
Vector3d A_DR_PT0 = -8*_X0;
Drill A_DR( A_DR_PT, A_DR_PT + A_DR_PT0, 51);
_Beam0.addTool( A_DR);
Point3d A_DR0_PT = _Pt0;
Vector3d A_DR0_PT0 = 120*_Z1;
Drill A_DR0( A_DR0_PT, A_DR0_PT + A_DR0_PT0, 21.5);
_Beam1.addTool( A_DR0);
Point3d A_DR1_PT = _Pt0 + 60*_Y1 + 100*_Z1;
Vector3d A_DR1_PT0 = -130*_Y1;
Drill A_DR1( A_DR1_PT, A_DR1_PT + A_DR1_PT0, 6);
_Beam1.addTool( A_DR1);
Point3d A_DR2_PT = _Pt0 + 60*_Y1 + 40*_Z1;
Vector3d A_DR2_PT0 = -130*_Y1;
Drill A_DR2( A_DR2_PT, A_DR2_PT + A_DR2_PT0, 6);
_Beam1.addTool( A_DR2);
Hardware( "Stabduebel", "Stabduebel lang", "Stabduebel lang", U("120"), U("12"), 2, "Stahl", "Baustelle");
Hardware( "Schrauben", "Häko Schrauben", "Häko Schrauben", U("140"), U("10"), 4, "Stahl", "Werk");
Hardware( "Stütze auf UZ", "Stützen-UZverb.-fuss", "Stützen-UZverb.-fuss", U("205"), U("42"), 1, "Stahl", "Werk");
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`^/[WX4F:4]Q]2:A0`4`%`!0`4`%`!0`4#%H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`(6^\?K5HYI;L2@04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`/CZFDS2GN/J34*`"@`H`*`"@`H`*`"@8M`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0!">IJSF>XE`@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`?'WJ6:T^H^D:!0`4`%`!0`4`%`!0`4#%H`*`"@`H`*`"@`H`*`"@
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
M#%`!B@`Q0`8H`,4`&*`%Q1<88HN`8HN`8HN`8HN`8HN`8HN`8H`,4`&*`#%`
M!B@`Q0`8H`,"@`P*0!@4`&!0`8%`!@4`&!0`8H`7%`!B@`Q0`8H`,4`&*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`:70'!90?<T[,0>8G]]?SHY7V`/,3^^OYT<
MK[`'F)_?7\Z.5]@#S$_OK^='*^P!YB?WU_.CE?8"+[4GHWY5?LV%P^U)Z-^5
M'LV%P^U)Z-^5'LV%P^U)Z-^5'LV%QIN^>$_6G[/S"X?:_P#8_7_ZU'L_,+A]
MK_V/U_\`K4>S\PN'VO\`V/U_^M1[/S"X?:_]C]?_`*U'L_,+A]K_`-C]?_K4
M>S\PN'VO_8_7_P"M1[/S"XTW;YX5:?LT%Q/M3^B_E1[-!</M3^B_E1[-!</M
M3^B_E1[-!</M3^B_E1[-!</M3^B_E1[-!</M3^B_E1[-!<:;B7/WL?A3Y(BN
M'VB7^]^@I\D0#[1+_>_04<D0#[1+_>_04<D0#[1+_>_04<D0#[1+_>_04<D0
M#[1+_>_04<D0&F60G.]OSI\J[`'F/_?;\Z.5=@#S'_OM^='*NP!YC_WV_.CE
M78`\Q_[[?G1RKL`>8_\`?;\Z.5=@#S'_`+[?G1RKL`TDDY))/O3`2@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
="@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``_]D"
`

#End
