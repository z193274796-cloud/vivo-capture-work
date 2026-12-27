Java.perform(function(){
  var Build = Java.use('android.os.Build');
  console.log('BUILD br=' + Build.BRAND.value + ' model=' + Build.MODEL.value);
  try {
    var FtBuild = Java.registerClass({
      name: 'android.os.FtBuild',
      fields: { BRAND:'java.lang.String', MODEL:'java.lang.String', DEVICE:'java.lang.String', PRODUCT:'java.lang.String', DISPLAY:'java.lang.String' },
      methods: { getBrand:function(){return 'vivo';}, getModel:function(){return 'V2049A';}, isVivo:function(){return true;} }
    });
    FtBuild.BRAND.value='vivo'; FtBuild.MODEL.value='V2049A'; FtBuild.DEVICE.value='PD2049'; FtBuild.PRODUCT.value='PD2049';
    console.log('FtBuild injected');
  } catch(e) { console.log('FtBuild err: '+e); }
  var Cls = Java.use('java.lang.Class');
  var ofn = Cls.forName.overload('java.lang.String');
  ofn.implementation = function(n){ if(n && n.indexOf('FtBuild')>=0){ return Java.use('android.os.FtBuild').class; } return ofn.call(this,n); };
  Build.BRAND.value='vivo'; Build.MANUFACTURER.value='vivo'; Build.MODEL.value='V2049A'; Build.DEVICE.value='PD2049'; Build.PRODUCT.value='PD2049';
  console.log('Build spoofed');
});
