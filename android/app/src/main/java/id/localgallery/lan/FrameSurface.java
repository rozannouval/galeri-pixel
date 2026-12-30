package id.localgallery.lan;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.SurfaceTexture;
import android.opengl.*;
import android.view.Surface;
import java.util.List;
import java.util.concurrent.Semaphore;
import java.util.concurrent.TimeUnit;
import static android.opengl.GLES20.*;

/** Render decoded frames directly into the encoder with transform, color, vignette, and text overlay. */
final class FrameSurface {
  private EGLDisplay display;
  private EGLContext context;
  private EGLSurface surface;
  private Surface output;
  Surface input;
  private SurfaceTexture texture;
  private final Semaphore frames = new Semaphore(0);
  private int transform;
  private int overlayTexId = 0;
  private int extTexId = 0;
  private int vboId = 0;
  private int programId = 0;
  private final float[] uv = new float[16];

  private static int shader(int type, String text) {
    int id = glCreateShader(type);
    glShaderSource(id, text);
    glCompileShader(id);
    int[] ok = new int[1];
    glGetShaderiv(id, GL_COMPILE_STATUS, ok, 0);
    if (ok[0] == 0) throw new IllegalStateException(glGetShaderInfoLog(id));
    return id;
  }

  void init(
      Surface target,
      int width,
      int height,
      List<?> matrix,
      float cropL,
      float cropT,
      float cropR,
      float cropB,
      int totalTurns,
      boolean flipH,
      float straightenDeg,
      float straightenScale,
      float rotAspect,
      float vignette,
      byte[] letteringPng) {
    output = target;
    display = EGL14.eglGetDisplay(EGL14.EGL_DEFAULT_DISPLAY);
    int[] tmp = new int[2];
    EGL14.eglInitialize(display, tmp, 0, tmp, 1);
    int[] attrs = {
      EGL14.EGL_RED_SIZE, 8,
      EGL14.EGL_GREEN_SIZE, 8,
      EGL14.EGL_BLUE_SIZE, 8,
      EGL14.EGL_RENDERABLE_TYPE, EGL14.EGL_OPENGL_ES2_BIT,
      0x3142, 1,
      EGL14.EGL_NONE
    };
    EGLConfig[] configs = new EGLConfig[1];
    if (!EGL14.eglChooseConfig(display, attrs, 0, configs, 0, 1, tmp, 0) || tmp[0] == 0)
      throw new IllegalStateException("EGL tidak tersedia");
    context = EGL14.eglCreateContext(
        display,
        configs[0],
        EGL14.EGL_NO_CONTEXT,
        new int[] {EGL14.EGL_CONTEXT_CLIENT_VERSION, 2, EGL14.EGL_NONE},
        0);
    surface = EGL14.eglCreateWindowSurface(display, configs[0], output, new int[] {EGL14.EGL_NONE}, 0);
    if (!EGL14.eglMakeCurrent(display, surface, surface, context))
      throw new IllegalStateException("Gagal menyiapkan EGL");
    glViewport(0, 0, width, height);

    String vert =
        "attribute vec2 a;"
            + "varying vec2 vOut;"
            + "void main(){"
            + "  gl_Position = vec4(a, 0.0, 1.0);"
            + "  vOut = vec2(a.x * 0.5 + 0.5, 0.5 - a.y * 0.5);"
            + "}";

    String frag =
        "#extension GL_OES_EGL_image_external : require\n"
            + "precision mediump float;"
            + "varying vec2 vOut;"
            + "uniform samplerExternalOES tex;"
            + "uniform sampler2D overlayTex;"
            + "uniform mat4 uv;"
            + "uniform mat3 m;"
            + "uniform vec3 b;"
            + "uniform vec4 uCrop;"
            + "uniform float uTurns;"
            + "uniform float uFlipH;"
            + "uniform float uRad;"
            + "uniform float uInvScale;"
            + "uniform float uAspect;"
            + "uniform float uVignette;"
            + "uniform float uHasOverlay;"
            + "void main(){"
            + "  vec2 p = vec2(mix(uCrop.x, uCrop.z, vOut.x), mix(uCrop.y, uCrop.w, vOut.y));"
            + "  if (abs(uRad) > 0.0001) {"
            + "    vec2 d = p - vec2(0.5);"
            + "    d.x *= uAspect;"
            + "    d *= uInvScale;"
            + "    float c = cos(-uRad);"
            + "    float s = sin(-uRad);"
            + "    d = vec2(d.x * c - d.y * s, d.x * s + d.y * c);"
            + "    d.x /= uAspect;"
            + "    p = d + vec2(0.5);"
            + "  }"
            + "  if (uFlipH > 0.5) p.x = 1.0 - p.x;"
            + "  vec2 s;"
            + "  if (uTurns < 0.5) s = p;"
            + "  else if (uTurns < 1.5) s = vec2(p.y, 1.0 - p.x);"
            + "  else if (uTurns < 2.5) s = vec2(1.0 - p.x, 1.0 - p.y);"
            + "  else s = vec2(1.0 - p.y, p.x);"
            + "  vec2 st = (uv * vec4(s.x, 1.0 - s.y, 0.0, 1.0)).xy;"
            + "  vec3 rgb = clamp(m * texture2D(tex, st).rgb + b, 0.0, 1.0);"
            + "  if (uVignette > 0.001) {"
            + "    float dist = length((vOut - vec2(0.5)) * 2.0);"
            + "    float vig = smoothstep(0.65, 1.45, dist);"
            + "    rgb *= (1.0 - uVignette * 0.78 * vig);"
            + "  }"
            + "  if (uHasOverlay > 0.5) {"
            + "    vec4 ov = texture2D(overlayTex, vOut);"
            + "    rgb = ov.rgb + rgb * (1.0 - ov.a);"
            + "  }"
            + "  gl_FragColor = vec4(clamp(rgb, 0.0, 1.0), 1.0);"
            + "}";

    programId = glCreateProgram();
    glAttachShader(programId, shader(GL_VERTEX_SHADER, vert));
    glAttachShader(programId, shader(GL_FRAGMENT_SHADER, frag));
    glLinkProgram(programId);
    glGetProgramiv(programId, GL_LINK_STATUS, tmp, 0);
    if (tmp[0] == 0) throw new IllegalStateException(glGetProgramInfoLog(programId));
    glUseProgram(programId);

    transform = glGetUniformLocation(programId, "uv");
    float[] colors = new float[9], offset = new float[3];
    if (matrix != null && matrix.size() >= 20) {
      for (int i = 0; i < 3; i++) {
        for (int k = 0; k < 3; k++)
          colors[k * 3 + i] = ((Number) matrix.get(i * 5 + k)).floatValue();
        offset[i] = ((Number) matrix.get(i * 5 + 4)).floatValue() / 255f;
      }
    } else {
      colors[0] = 1f;
      colors[4] = 1f;
      colors[8] = 1f;
    }
    glUniformMatrix3fv(glGetUniformLocation(programId, "m"), 1, false, colors, 0);
    glUniform3fv(glGetUniformLocation(programId, "b"), 1, offset, 0);
    glUniform4f(glGetUniformLocation(programId, "uCrop"), cropL, cropT, cropR, cropB);
    glUniform1f(glGetUniformLocation(programId, "uTurns"), (float) (((totalTurns % 4) + 4) % 4));
    glUniform1f(glGetUniformLocation(programId, "uFlipH"), flipH ? 1f : 0f);
    glUniform1f(glGetUniformLocation(programId, "uRad"), (float) Math.toRadians(straightenDeg));
    glUniform1f(glGetUniformLocation(programId, "uInvScale"), 1f / Math.max(0.1f, straightenScale));
    glUniform1f(glGetUniformLocation(programId, "uAspect"), Math.max(0.01f, rotAspect));
    glUniform1f(glGetUniformLocation(programId, "uVignette"), Math.max(0f, Math.min(1f, vignette)));
    glUniform1i(glGetUniformLocation(programId, "tex"), 0);
    glUniform1i(glGetUniformLocation(programId, "overlayTex"), 1);

    boolean hasOverlay = false;
    if (letteringPng != null && letteringPng.length > 0) {
      Bitmap bm = BitmapFactory.decodeByteArray(letteringPng, 0, letteringPng.length);
      if (bm != null) {
        int[] texIds = new int[1];
        glGenTextures(1, texIds, 0);
        overlayTexId = texIds[0];
        glActiveTexture(GL_TEXTURE1);
        glBindTexture(GL_TEXTURE_2D, overlayTexId);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        GLUtils.texImage2D(GL_TEXTURE_2D, 0, bm, 0);
        bm.recycle();
        hasOverlay = true;
      }
    }
    glUniform1f(glGetUniformLocation(programId, "uHasOverlay"), hasOverlay ? 1f : 0f);

    int position = glGetAttribLocation(programId, "a");
    glGenBuffers(1, tmp, 0);
    vboId = tmp[0];
    glBindBuffer(GL_ARRAY_BUFFER, vboId);
    glBufferData(
        GL_ARRAY_BUFFER,
        32,
        java.nio.ByteBuffer.allocateDirect(32)
            .order(java.nio.ByteOrder.nativeOrder())
            .asFloatBuffer()
            .put(new float[] {-1, -1, 1, -1, -1, 1, 1, 1})
            .rewind(),
        GL_STATIC_DRAW);
    glEnableVertexAttribArray(position);
    glVertexAttribPointer(position, 2, GL_FLOAT, false, 0, 0);

    glActiveTexture(GL_TEXTURE0);
    glGenTextures(1, tmp, 0);
    extTexId = tmp[0];
    int external = GLES11Ext.GL_TEXTURE_EXTERNAL_OES;
    glBindTexture(external, extTexId);
    glTexParameteri(external, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(external, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(external, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(external, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    texture = new SurfaceTexture(extTexId);
    texture.setOnFrameAvailableListener(t -> frames.release());
    input = new Surface(texture);
  }

  void draw(long pts) throws Exception {
    if (!frames.tryAcquire(5, TimeUnit.SECONDS))
      throw new IllegalStateException("Frame video tidak tersedia");
    glActiveTexture(GL_TEXTURE0);
    texture.updateTexImage();
    texture.getTransformMatrix(uv);
    glUniformMatrix4fv(transform, 1, false, uv, 0);
    glDrawArrays(GL_TRIANGLE_STRIP, 0, 4);
    EGLExt.eglPresentationTimeANDROID(display, surface, pts * 1000L);
    if (!EGL14.eglSwapBuffers(display, surface))
      throw new IllegalStateException("Gagal merender video");
  }

  void close() {
    if (input != null) input.release();
    if (texture != null) texture.release();
    if (display != null) {
      EGL14.eglMakeCurrent(display, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_SURFACE, EGL14.EGL_NO_CONTEXT);
      if (overlayTexId != 0) glDeleteTextures(1, new int[] {overlayTexId}, 0);
      if (extTexId != 0) glDeleteTextures(1, new int[] {extTexId}, 0);
      if (vboId != 0) glDeleteBuffers(1, new int[] {vboId}, 0);
      if (programId != 0) glDeleteProgram(programId);
      if (surface != null) EGL14.eglDestroySurface(display, surface);
      if (context != null) EGL14.eglDestroyContext(display, context);
      EGL14.eglReleaseThread();
      EGL14.eglTerminate(display);
    }
    if (output != null) output.release();
  }
}
