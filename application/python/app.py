# app.py
import os
import openai
from flask import Flask, request, jsonify
import newrelic.agent

# Initialize New Relic
newrelic.agent.initialize()

app = Flask(__name__)
# The openai client reads OPENAI_API_KEY and OPENAI_API_BASE from the environment,
# so pointing OPENAI_API_BASE at Ollama's /v1 endpoint is enough to use a local model.
LLM_MODEL = os.getenv('LLM_MODEL', 'gpt-4')

@newrelic.agent.function_trace()
@app.route('/chat', methods=['POST'])
def chat():
    try:
        user_message = request.json.get('message')
        
        # OpenAI API call - automatically instrumented by New Relic
        response = openai.ChatCompletion.create(
            model=LLM_MODEL,
            messages=[
                {"role": "system", "content": "You are a helpful assistant."},
                {"role": "user", "content": user_message}
            ],
            max_tokens=150
        )
        
        return jsonify({
            'response': response.choices[0].message.content,
            'model': response.model,
            'tokens_used': response.usage.total_tokens
        })
    except Exception as e:
        newrelic.agent.record_exception()
        return jsonify({'error': str(e)}), 500

@app.route('/health')
def health():
    return jsonify({'status': 'healthy'})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
