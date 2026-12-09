#include "llama.h"
#include <atomic>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>
#include <mutex>
#ifdef __ANDROID__
#include <jni.h>
#else
#include <iostream>
#endif

namespace {
std::atomic<bool> stopped{false};
std::mutex gate;
bool cancelled(void *) { return stopped.load(); }
std::string generate(const std::string &file, const std::string &prompt) {
    std::lock_guard<std::mutex> guard(gate);
    stopped = false;
    static std::once_flag boot;
    std::call_once(boot, [] {
        llama_log_set([](ggml_log_level, const char*, void*){}, nullptr);
        llama_backend_init();
    });
    auto mp = llama_model_default_params();
    mp.n_gpu_layers = 0;
    mp.use_mmap = true;
    std::unique_ptr<llama_model,decltype(&llama_model_free)> model(
        llama_model_load_from_file(file.c_str(), mp),llama_model_free);
    if(!model || stopped) throw std::runtime_error("model");
    auto vocab=llama_model_get_vocab(model.get());
    const int n=-llama_tokenize(vocab,prompt.data(),prompt.size(),nullptr,0,true,true);
    if(n<=0 || n>1400) throw std::runtime_error("length");
    std::vector<llama_token> ids(n);
    if(llama_tokenize(vocab,prompt.data(),prompt.size(),ids.data(),n,true,true)!=n)
        throw std::runtime_error("tokens");
    auto cp=llama_context_default_params();
    cp.n_ctx=1536; cp.n_batch=256; cp.n_ubatch=128;
    cp.n_threads=3; cp.n_threads_batch=3;
    cp.abort_callback=cancelled;
    std::unique_ptr<llama_context,decltype(&llama_free)> ctx(
        llama_init_from_model(model.get(),cp),llama_free);
    if(!ctx) throw std::runtime_error("memory");
    for(int i=0;i<n;i+=256) {
        const auto chunk=llama_batch_get_one(ids.data()+i,std::min(256,n-i));
        if(stopped || llama_decode(ctx.get(),chunk)) throw std::runtime_error("prompt");
    }
    auto sp=llama_sampler_chain_default_params();
    std::unique_ptr<llama_sampler,decltype(&llama_sampler_free)> sample(
        llama_sampler_chain_init(sp),llama_sampler_free);
    llama_sampler_chain_add(sample.get(),llama_sampler_init_penalties(36,1.12f,0,0));
    llama_sampler_chain_add(sample.get(),llama_sampler_init_top_k(24));
    llama_sampler_chain_add(sample.get(),llama_sampler_init_top_p(.84f,1));
    llama_sampler_chain_add(sample.get(),llama_sampler_init_temp(.55f));
    llama_sampler_chain_add(sample.get(),llama_sampler_init_dist(121));
    std::string result;
    for(int i=0; i<96 && !stopped; ++i) {
        auto next=llama_sampler_sample(sample.get(),ctx.get(),-1);
        if(llama_vocab_is_eog(vocab,next)) break;
        char piece[384];
        int len=llama_token_to_piece(vocab,next,piece,sizeof(piece),0,false);
        if(len>0) result.append(piece,len);
        if(result.size()>20 && result.back()=='?') break;
        if(i>65 && !result.empty() && (result.back()=='.'||result.back()=='!')) break;
        auto batch=llama_batch_get_one(&next,1);
        if(llama_decode(ctx.get(),batch)) throw std::runtime_error("decode");
    }
    if(stopped) throw std::runtime_error("stopped");
    return result;
}
}
#ifdef __ANDROID__
extern "C" JNIEXPORT jbyteArray JNICALL Java_de_khutwa_studio_LocalTutor_infer(
    JNIEnv *env,jobject,jstring path,jbyteArray input) {
    const char *value=env->GetStringUTFChars(path,nullptr);
    if(!value) return nullptr;
    std::string filename(value);
    env->ReleaseStringUTFChars(path,value);
    std::string prompt(env->GetArrayLength(input),'\0');
    env->GetByteArrayRegion(input,0,prompt.size(),reinterpret_cast<jbyte*>(prompt.data()));
    try {
        auto answer=generate(filename,prompt);
        auto bytes=env->NewByteArray(answer.size());
        if(bytes) env->SetByteArrayRegion(bytes,0,answer.size(),reinterpret_cast<const jbyte*>(answer.data()));
        return bytes;
    } catch (const std::exception &e) {
        env->ThrowNew(env->FindClass("java/lang/IllegalStateException"),e.what());
        return nullptr;
    }
}
extern "C" JNIEXPORT void JNICALL Java_de_khutwa_studio_LocalTutor_stop(JNIEnv*,jobject) { stopped=true; }
#else
int main(int argc, char** argv) {
    if(argc!=2) return 2;
    for (const char* message: {"Ich heiße Lina. Wie heißt du?", "Ich möchte einen Tee. Wie viel kostet er?"}) {
        std::string text=std::string("<|im_start|>system\nDu bist Max. Antworte auf Deutsch in zwei kurzen Sätzen. Stelle eine Frage. /no_think<|im_end|>\n<|im_start|>user\n")+
            message+"<|im_end|>\n<|im_start|>assistant\n<think>\n\n</think>\n\n";
        const auto reply=generate(argv[1],text);
        if(reply.empty()) return 3;
        std::cout<<reply<<std::endl;
    }
}
#endif
