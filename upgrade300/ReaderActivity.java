package app.khutwa.deutsch.lernen;
import android.app.*;
import android.os.*;
import android.content.*;
import android.graphics.*;
import android.graphics.pdf.PdfRenderer;
import android.graphics.drawable.GradientDrawable;
import android.view.*;
import android.widget.*;
import java.io.*;
import java.util.concurrent.*;

/** Native read-only PDF viewer for the existing bundled books, one bounded bitmap at a time. */
public final class ReaderActivity extends Activity {
 final int navy=0xff15334f,teal=0xff087a72;
 final ExecutorService worker=Executors.newSingleThreadExecutor();
 volatile int generation;volatile boolean closed;
 PdfRenderer renderer;String name;int index,count;float zoom=1f;Bitmap visible;
 ImageView image;TextView pageLabel;Button prev,next;ScrollView scroll;LinearLayout root;
 int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
 TextView label(String s,int size,int color){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);t.setPadding(dp(6),dp(5),dp(6),dp(5));return t;}
 Button button(LinearLayout p,String s,Runnable r){Button b=new Button(this);b.setText(s);b.setAllCaps(false);b.setTextColor(navy);b.setBackgroundTintList(android.content.res.ColorStateList.valueOf(0xffe0edea));b.setMinHeight(dp(48));p.addView(b,new LinearLayout.LayoutParams(0,-2,1));b.setOnClickListener(v->r.run());return b;}
 @Override protected void onCreate(Bundle b){super.onCreate(b);name=getIntent().getStringExtra("book");if(name==null||!name.matches("[A-Za-z0-9-]+\\.pdf")){finish();return;}
 root=new LinearLayout(this);root.setOrientation(1);root.setBackgroundColor(0xffeef1f4);root.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);
 root.setOnApplyWindowInsetsListener((v,in)->{if(Build.VERSION.SDK_INT>=30){android.graphics.Insets x=in.getInsets(WindowInsets.Type.systemBars()|WindowInsets.Type.displayCutout());v.setPadding(x.left,x.top,x.right,x.bottom);}else v.setPadding(in.getSystemWindowInsetLeft(),in.getSystemWindowInsetTop(),in.getSystemWindowInsetRight(),in.getSystemWindowInsetBottom());return in;});
 LinearLayout h=new LinearLayout(this);h.setOrientation(1);h.setBackgroundColor(navy);root.addView(h);
 TextView title=label("قارئ خطوة",22,Color.WHITE);title.setTypeface(Typeface.DEFAULT,Typeface.BOLD);h.addView(title);h.addView(label(name,12,0xffdce9f7));
 LinearLayout controls=new LinearLayout(this);h.addView(controls);button(controls,"إغلاق",()->finish());button(controls,"حفظ نسخة",()->{Intent i=new Intent(Intent.ACTION_CREATE_DOCUMENT).setType("application/pdf").addCategory(Intent.CATEGORY_OPENABLE).putExtra(Intent.EXTRA_TITLE,name);startActivityForResult(i,300);});
 pageLabel=label("جارٍ فتح الكتاب…",14,navy);root.addView(pageLabel);
 scroll=new ScrollView(this);scroll.setFillViewport(true);HorizontalScrollView horizontal=new HorizontalScrollView(this);horizontal.setFillViewport(true);image=new ImageView(this);image.setAdjustViewBounds(true);image.setScaleType(ImageView.ScaleType.FIT_CENTER);image.setContentDescription("صفحة الكتاب");horizontal.addView(image,new HorizontalScrollView.LayoutParams(-2,-2));scroll.addView(horizontal,new ScrollView.LayoutParams(-1,-2));root.addView(scroll,new LinearLayout.LayoutParams(-1,0,1));
 LinearLayout nav=new LinearLayout(this);root.addView(nav);prev=button(nav,"السابق",()->move(-1));next=button(nav,"التالي",()->move(1));button(nav,"تكبير",()->{zoom=zoom>=2f?1f:zoom+.5f;render();});button(nav,"صفحة",()->jump());prev.setEnabled(false);next.setEnabled(false);setContentView(root);root.requestApplyInsets();
 worker.submit(()->{try{File f=new File(getCacheDir(),"reader-"+name);try(InputStream in=getAssets().open("data/pdf/"+name)){java.nio.file.Files.copy(in,f.toPath(),java.nio.file.StandardCopyOption.REPLACE_EXISTING);}if(closed)return;
 android.os.ParcelFileDescriptor fd=android.os.ParcelFileDescriptor.open(f,android.os.ParcelFileDescriptor.MODE_READ_ONLY);try{renderer=new PdfRenderer(fd);}catch(Exception e){fd.close();throw e;}count=renderer.getPageCount();int saved=getSharedPreferences("reader300",0).getInt(name,0);runOnUiThread(()->{if(!closed){index=Math.max(0,Math.min(count-1,saved));render();}});}
 catch(Exception e){runOnUiThread(()->{if(!closed)pageLabel.setText("تعذر فتح الكتاب.");});}});
 }
 void move(int delta){if(count>0){index=Math.max(0,Math.min(count-1,index+delta));render();}}
 void jump(){if(count<=0)return;EditText e=new EditText(this);e.setInputType(2);e.setHint("1 – "+count);new AlertDialog.Builder(this).setTitle("الانتقال إلى صفحة").setView(e).setPositiveButton("فتح",(d,w)->{try{int n=Integer.parseInt(e.getText().toString());if(n>=1&&n<=count){index=n-1;render();}else pageLabel.setText("اختر رقم صفحة صالحًا.");}catch(Exception ignored){}}).setNegativeButton("إلغاء",null).show();}
 void render(){if(count<=0||closed)return;final int g=++generation,at=index;final int width=Math.min(2200,(int)(getResources().getDisplayMetrics().widthPixels*zoom));pageLabel.setText("صفحة "+(at+1)+" من "+count+" · جارٍ التحميل");prev.setEnabled(at>0);next.setEnabled(at+1<count);
 worker.submit(()->{if(closed||g!=generation)return;Bitmap bmp=null;try(PdfRenderer.Page page=renderer.openPage(at)){int w=Math.max(1,width),h=Math.max(1,(int)(w*(double)page.getHeight()/page.getWidth()));if((long)w*h>5_000_000L){double scale=Math.sqrt(5_000_000.0/((long)w*h));w=Math.max(1,(int)(w*scale));h=Math.max(1,(int)(h*scale));}bmp=Bitmap.createBitmap(w,h,Bitmap.Config.ARGB_8888);bmp.eraseColor(Color.WHITE);page.render(bmp,null,null,PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY);
 final Bitmap ready=bmp;runOnUiThread(()->{if(closed||g!=generation){ready.recycle();return;}Bitmap old=visible;visible=ready;image.setImageBitmap(ready);image.getLayoutParams().width=ready.getWidth();image.getLayoutParams().height=ready.getHeight();image.requestLayout();if(old!=null)old.recycle();pageLabel.setText("صفحة "+(at+1)+" من "+count);scroll.scrollTo(0,0);getSharedPreferences("reader300",0).edit().putInt(name,at).apply();android.util.Log.i("KhutwaReader","rendered page "+at);});
 }catch(Exception e){if(bmp!=null)bmp.recycle();runOnUiThread(()->{if(!closed&&g==generation)pageLabel.setText("تعذر عرض هذه الصفحة.");});}});
 }
 @Override protected void onActivityResult(int request,int result,Intent data){super.onActivityResult(request,result,data);if(request!=300||result!=RESULT_OK||data==null||data.getData()==null)return;android.net.Uri target=data.getData();worker.submit(()->{try(InputStream in=getAssets().open("data/pdf/"+name);OutputStream out=getContentResolver().openOutputStream(target)){if(out==null)throw new IOException();byte[] buffer=new byte[32768];int n;while((n=in.read(buffer))!=-1)out.write(buffer,0,n);runOnUiThread(()->{if(!closed)Toast.makeText(this,"تم حفظ نسخة",Toast.LENGTH_SHORT).show();});}catch(Exception e){runOnUiThread(()->{if(!closed)Toast.makeText(this,"تعذر الحفظ",Toast.LENGTH_SHORT).show();});}});}
 @Override protected void onDestroy(){closed=true;generation++;image.setImageDrawable(null);if(visible!=null){visible.recycle();visible=null;}worker.submit(()->{if(renderer!=null){renderer.close();renderer=null;}});worker.shutdown();super.onDestroy();}
}
