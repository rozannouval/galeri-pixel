package id.localgallery.lan;

import android.graphics.SurfaceTexture;
import android.opengl.*;
import android.view.Surface;
import java.util.List;
import java.util.concurrent.Semaphore;
import java.util.concurrent.TimeUnit;
import static android.opengl.GLES20.*;

/** Render decoded frames directly into the encoder using the preview's RGB matrix. */
final class FrameSurface {
  private EGLDisplay display;
  private EGLContext context;
  private EGLSurface surface;
  private Surface output;
  Surface input;
  private SurfaceTexture texture;
  private final Semaphore frames=new Semaphore(0);
  private int transform;
  private final float[] uv=new float[16];

  private static int shader(int type,String text) {
    int id=glCreateShader(type);
    glShaderSource(id,text);
    glCompileShader(id);
    int[] ok=new int[1];
    glGetShaderiv(id,GL_COMPILE_STATUS,ok,0);
    if(ok[0]==0)throw new IllegalStateException(glGetShaderInfoLog(id));
    return id;
  }

  void init(Surface target,int width,int height,List<?> matrix) {
    output=target;
    display=EGL14.eglGetDisplay(EGL14.EGL_DEFAULT_DISPLAY);
    int[] tmp=new int[2];
    EGL14.eglInitialize(display,tmp,0,tmp,1);
    int[] attrs={EGL14.EGL_RED_SIZE,8,EGL14.EGL_GREEN_SIZE,8,EGL14.EGL_BLUE_SIZE,8,
      EGL14.EGL_RENDERABLE_TYPE,EGL14.EGL_OPENGL_ES2_BIT,0x3142,1,EGL14.EGL_NONE};
    EGLConfig[] configs=new EGLConfig[1];
    if(!EGL14.eglChooseConfig(display,attrs,0,configs,0,1,tmp,0)||tmp[0]==0)
      throw new IllegalStateException("EGL tidak tersedia");
    context=EGL14.eglCreateContext(display,configs[0],EGL14.EGL_NO_CONTEXT,
        new int[]{EGL14.EGL_CONTEXT_CLIENT_VERSION,2,EGL14.EGL_NONE},0);
    surface=EGL14.eglCreateWindowSurface(display,configs[0],output,new int[]{EGL14.EGL_NONE},0);
    if(!EGL14.eglMakeCurrent(display,surface,surface,context))throw new IllegalStateException("Gagal menyiapkan EGL");
    glViewport(0,0,width,height);
    int program=glCreateProgram();
    glAttachShader(program,shader(GL_VERTEX_SHADER,
        "attribute vec2 a; uniform mat4 uv; varying vec2 v; void main(){gl_Position=vec4(a,0.,1.);v=(uv*vec4(a*.5+.5,0.,1.)).xy;}"));
    glAttachShader(program,shader(GL_FRAGMENT_SHADER,
        "#extension GL_OES_EGL_image_external : require\nprecision mediump float; varying vec2 v; uniform samplerExternalOES tex; uniform mat3 m; uniform vec3 b; void main(){gl_FragColor=vec4(m*texture2D(tex,v).rgb+b,1.);}"));
    glLinkProgram(program);
    glGetProgramiv(program,GL_LINK_STATUS,tmp,0);
    if(tmp[0]==0)throw new IllegalStateException(glGetProgramInfoLog(program));
    glUseProgram(program);
    transform=glGetUniformLocation(program,"uv");
    float[] colors=new float[9],offset=new float[3];
    for(int i=0;i<3;i++){
      for(int k=0;k<3;k++)colors[k*3+i]=((Number)matrix.get(i*5+k)).floatValue();
      offset[i]=((Number)matrix.get(i*5+4)).floatValue()/255f;
    }
    glUniformMatrix3fv(glGetUniformLocation(program,"m"),1,false,colors,0);
    glUniform3fv(glGetUniformLocation(program,"b"),1,offset,0);
    int position=glGetAttribLocation(program,"a");
    glGenBuffers(1,tmp,0);
    glBindBuffer(GL_ARRAY_BUFFER,tmp[0]);
    glBufferData(GL_ARRAY_BUFFER,32,java.nio.ByteBuffer.allocateDirect(32).order(java.nio.ByteOrder.nativeOrder())
        .asFloatBuffer().put(new float[]{-1,-1,1,-1,-1,1,1,1}).rewind(),GL_STATIC_DRAW);
    glEnableVertexAttribArray(position);
    glVertexAttribPointer(position,2,GL_FLOAT,false,0,0);
    glGenTextures(1,tmp,0);
    int external=GLES11Ext.GL_TEXTURE_EXTERNAL_OES;
    glBindTexture(external,tmp[0]);
    glTexParameteri(external,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
    glTexParameteri(external,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
    glTexParameteri(external,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
    glTexParameteri(external,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
    texture=new SurfaceTexture(tmp[0]);
    texture.setOnFrameAvailableListener(t->frames.release());
    input=new Surface(texture);
  }

  void draw(long pts) throws Exception {
    if(!frames.tryAcquire(5,TimeUnit.SECONDS))throw new IllegalStateException("Frame video tidak tersedia");
    texture.updateTexImage();
    texture.getTransformMatrix(uv);
    glUniformMatrix4fv(transform,1,false,uv,0);
    glDrawArrays(GL_TRIANGLE_STRIP,0,4);
    EGLExt.eglPresentationTimeANDROID(display,surface,pts*1000L);
    if(!EGL14.eglSwapBuffers(display,surface))throw new IllegalStateException("Gagal merender video");
  }

  void close() {
    if(input!=null)input.release();
    if(texture!=null)texture.release();
    if(display!=null){
      EGL14.eglMakeCurrent(display,EGL14.EGL_NO_SURFACE,EGL14.EGL_NO_SURFACE,EGL14.EGL_NO_CONTEXT);
      if(surface!=null)EGL14.eglDestroySurface(display,surface);
      if(context!=null)EGL14.eglDestroyContext(display,context);
      EGL14.eglReleaseThread();
      EGL14.eglTerminate(display);
    }
    if(output!=null)output.release();
  }
}
